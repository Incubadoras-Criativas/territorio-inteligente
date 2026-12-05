require "test_helper"

class Culturaeduca::EntornoTest < ActiveSupport::TestCase
  test "só camadas de equipamentos públicos podem ser configuradas" do
    Culturaeduca::Entorno.configuracao.fetch("camadas").each do |camada|
      assert_match(/\Aculturaeduca:eq_/, camada["typename"],
                   "Camada não permitida: #{camada['typename']}")
    end
  end

  test "toda camada tem typename, rótulo e campo do nome" do
    Culturaeduca::Entorno.configuracao.fetch("camadas").each do |camada|
      %w[typename rotulo campo_nome].each do |campo|
        assert camada[campo].present?, "Falta #{campo} em #{camada.inspect}"
      end
    end
  end

  def configuracao_de_teste(camada = {})
    {
      "raio_km" => 1, "validade_dias" => 90, "maximo_por_camada" => 50,
      "camadas" => [ { "typename" => "culturaeduca:eq_teste", "rotulo" => "Teste", "campo_nome" => "nome" }.merge(camada) ]
    }
  end

  # Um ponto deslocado da academia em (-15.8, -48.1). 0,001 grau é cerca de 110 metros.
  def ponto(nome, norte: 0, leste: 0)
    { "geometry" => { "coordinates" => [ -48.1 + leste, -15.8 + norte ] }, "properties" => { "nome" => nome } }
  end

  test "mostra só os pontos dentro do raio, dos mais próximos para os mais distantes" do
    pontos = [
      ponto("Longe", norte: 0.005),                   # uns 550 m
      ponto("No canto", norte: 0.008, leste: 0.008),  # dentro do retângulo, fora do raio (uns 1,2 km)
      ponto("Perto", leste: 0.001)                    # uns 110 m
      ]

    Culturaeduca::Entorno.stub(:configuracao, configuracao_de_teste) do
      entorno = Culturaeduca::Entorno.new(lat: -15.8, lng: -48.1)
      entorno.stub(:pedir, pontos) do
        assert_equal [ "Perto", "Longe" ], entorno.pontos.map { it[:titulo] }
      end
    end
  end

  test "toda camada tem uma área e uma cor no formato #rrggbb" do
    Culturaeduca::Entorno.configuracao.fetch("camadas").each do |camada|
      assert camada["area"].present?, "Falta a área em #{camada['typename']}"
      assert_match(/\A#\h{6}\z/, camada["cor"].to_s, "Cor inválida em #{camada['typename']}")
    end
  end

  test "uma cor fora do formato não chega ao navegador" do
    config = configuracao_de_teste("cor" => "red; background: url(https://exemplo.com)")

    Culturaeduca::Entorno.stub(:configuracao, config) do
      entorno = Culturaeduca::Entorno.new(lat: -15.8, lng: -48.1)
      entorno.stub(:pedir, [ ponto("Perto", leste: 0.001) ]) do
        assert_nil entorno.pontos.first[:cor]
      end
    end
  end
end
