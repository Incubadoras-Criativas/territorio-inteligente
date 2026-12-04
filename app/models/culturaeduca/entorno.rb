require "net/http"

module Culturaeduca
  # Busca, no Geoserver do CulturaEduca, os equipamentos públicos
  # em volta de um ponto, guardando a resposta no cache.
  class Entorno
    ARQUIVO = Rails.root.join("config/camadas_culturaeduca.yml")
    ENDERECO = URI("https://geoserver.culturaeduca.cc/geoserver/wfs")
    TEMPO_LIMITE = 3 # segundos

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

    # Qualquer mudança na camada (campo do nome, rótulo...) ou no raio gera uma chave nova.
    def chave(camada)
      [ "culturaeduca", Digest::MD5.hexdigest(camada.to_json), raio_km, @lat.round(4), @lng.round(4) ]
    end

    def raio_km
      @config.fetch("raio_km")
    end

    # O retângulo em volta do ponto. Na versão 1.0.0 do WFS:
    # longitude mínima, latitude mínima, longitude máxima, latitude máxima.
    def bbox
      graus_lat = raio_km / 111.0
      graus_lng = raio_km / (111.0 * Math.cos(@lat * Math::PI / 180))
      [ @lng - graus_lng, @lat - graus_lat, @lng + graus_lng, @lat + graus_lat ].map { it.round(6) }.join(",")
    end

    def buscar(camada)
      uri = ENDERECO.dup
      uri.query = URI.encode_www_form(
        SERVICE: "WFS", VERSION: "1.0.0", REQUEST: "GetFeature",
        TYPENAME: camada.fetch("typename"), BBOX: bbox,
        MAXFEATURES: @config.fetch("maximo_por_camada"),
        OUTPUTFORMAT: "application/json"
      )

      resposta = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
                                 open_timeout: TEMPO_LIMITE, read_timeout: TEMPO_LIMITE) do |http|
        http.get(uri.request_uri)
      end
      return nil unless resposta.is_a?(Net::HTTPSuccess)

      JSON.parse(resposta.body).fetch("features", []).filter_map { converter(it, camada) }
    rescue StandardError => erro
      # Servidor fora do ar, lento ou resposta estranha: a ficha abre sem esses pontos.
      # Devolver nil faz o cache NÃO guardar a falha; na próxima visita, tenta de novo.
      Rails.logger.warn("[CulturaEduca] #{camada['typename']}: #{erro.class}: #{erro.message}")
      nil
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
        tipo: "entorno",
        url: link_seguro(camada, propriedades)
      }.compact
    end

    def link_seguro(camada, propriedades)
      link = camada["campo_link"] && propriedades[camada["campo_link"]]
      link if link.to_s.match?(%r{\Ahttps?://})
    end
  end
end
