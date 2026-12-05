require "net/http"

module Culturaeduca
  # Busca, no Geoserver do CulturaEduca, os equipamentos públicos
  # em volta de um ponto, guardando a resposta no cache.
  class Entorno
    ARQUIVO = Rails.root.join("config/camadas_culturaeduca.yml")
    ENDERECO = URI("https://geoserver.culturaeduca.cc/geoserver/wfs")
    TEMPO_LIMITE = 3 # segundos
    FOLGA = 4 # pede 4 vezes mais pontos do que mostra, para poder escolher os mais próximos
    VERSAO_DO_CACHE = 2 # mude sempre que mudar o formato do que é guardado
    KM_POR_GRAU = 111.0
    COR = /\A#\h{6}\z/

    # Lido a cada uso, como as guias: mudou o arquivo, vale na hora.
    def self.configuracao
      YAML.safe_load_file(ARQUIVO)
    end

    def initialize(lat:, lng:)
      @lat = lat.to_f
      @lng = lng.to_f
      @config = self.class.configuracao
    end

    def pontos
      @config.fetch("camadas").flat_map { |camada| pontos_da(camada) }
    end

    private

    def pontos_da(camada)
      Rails.cache.fetch(chave(camada), expires_in: @config.fetch("validade_dias").days, skip_nil: true) do
        buscar(camada)
      end || []
    end

    # Qualquer mudança na camada, no raio, no máximo ou no formato guardado gera uma chave nova.
    def chave(camada)
      [ "culturaeduca", VERSAO_DO_CACHE, Digest::MD5.hexdigest(camada.to_json),
      raio_km, maximo, @lat.round(4), @lng.round(4) ]
    end

    def raio_km
      @config.fetch("raio_km")
    end

    def maximo
      @config.fetch("maximo_por_camada")
    end

    # O retângulo em volta do ponto. Na versão 1.0.0 do WFS:
    # longitude mínima, latitude mínima, longitude máxima, latitude máxima.
    def bbox
      graus_lat = raio_km / KM_POR_GRAU
      graus_lng = raio_km / (KM_POR_GRAU * Math.cos(@lat * Math::PI / 180))
      [ @lng - graus_lng, @lat - graus_lat, @lng + graus_lng, @lat + graus_lat ].map { it.round(6) }.join(",")
    end

    # Dentro do raio, dos mais próximos para os mais distantes, até o máximo.
    def buscar(camada)
      features = pedir(camada)
      return nil if features.nil?

      features.filter_map { converter(it, camada) }
      .select { it[:distancia_m] <= raio_km * 1000 }
      .sort_by { it[:distancia_m] }
      .first(maximo)
    rescue StandardError => erro
      # Servidor fora do ar, lento ou resposta estranha: a ficha abre sem esses pontos.
      # Devolver nil faz o cache NÃO guardar a falha; na próxima visita, tenta de novo.
      Rails.logger.warn("[CulturaEduca] #{camada['typename']}: #{erro.class}: #{erro.message}")
      nil
    end

    def pedir(camada)
      uri = ENDERECO.dup
      uri.query = URI.encode_www_form(
        SERVICE: "WFS", VERSION: "1.0.0", REQUEST: "GetFeature",
        TYPENAME: camada.fetch("typename"), BBOX: bbox,
        MAXFEATURES: maximo * FOLGA,
        OUTPUTFORMAT: "application/json"
      )

      resposta = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
      open_timeout: TEMPO_LIMITE, read_timeout: TEMPO_LIMITE) do |http|
        http.get(uri.request_uri)
      end
      return nil unless resposta.is_a?(Net::HTTPSuccess)

      JSON.parse(resposta.body).fetch("features", [])
    end

    def converter(feature, camada)
      lng, lat = feature.dig("geometry", "coordinates") # GeoJSON: [longitude, latitude]!
      return if lat.nil? || lng.nil?

      propriedades = feature.fetch("properties", {})
      {
        lat: lat,
        lng: lng,
        titulo: propriedades[camada.fetch("campo_nome")].presence || camada.fetch("rotulo"),
        rotulo: camada.fetch("rotulo"),
        area: camada["area"],
        cor: cor_segura(camada),
        tipo: "entorno",
        distancia_m: distancia_m(lat, lng),
        url: link_seguro(camada, propriedades)
      }.compact
    end

    # Distância aproximada, em metros. Para poucos quilômetros, tratar a Terra
    # como plana erra menos que a largura de uma rua.
    def distancia_m(lat, lng)
      norte_sul = (lat - @lat) * KM_POR_GRAU
      leste_oeste = (lng - @lng) * KM_POR_GRAU * Math.cos(@lat * Math::PI / 180)
      (Math.hypot(norte_sul, leste_oeste) * 1000).round
    end

    def link_seguro(camada, propriedades)
      link = camada["campo_link"] && propriedades[camada["campo_link"]]
      link if link.to_s.match?(%r{\Ahttps?://})
    end

    # A cor vai parar num style no navegador: só passa o formato #rrggbb
    def cor_segura(camada)
      camada["cor"] if camada["cor"].to_s.match?(COR)
    end
  end
end
