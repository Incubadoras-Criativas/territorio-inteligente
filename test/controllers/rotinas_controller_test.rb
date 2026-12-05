require "test_helper"
require "minitest/mock"

class RotinasControllerTest < ActionDispatch::IntegrationTest
  def rotinas(publicado:)
    dados = YAML.safe_load_file(Rotinas::ARQUIVO).merge("publicado" => publicado)
    Rotinas.new(dados)
  end

  test "antes da autorização, o visitante não vê as rotinas" do
    Rotinas.stub(:carregar, rotinas(publicado: false)) do
      get rotina_path("calistenia")
    end
    assert_response :not_found
  end

  test "antes da autorização, o admin já vê, para revisar" do
    sign_in users(:admin)
    Rotinas.stub(:carregar, rotinas(publicado: false)) do
      get rotina_path("calistenia")
    end
    assert_response :success
    assert_select "h1", "Calistenia"
  end

  test "depois da autorização, todo mundo vê" do
    Rotinas.stub(:carregar, rotinas(publicado: true)) do
      get rotina_path("academia-ao-ar-livre")
    end
    assert_response :success
  end
end
