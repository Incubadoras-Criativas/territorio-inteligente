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
end
