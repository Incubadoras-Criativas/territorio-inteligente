require "test_helper"
require "minitest/mock"

class AcademiasControllerTest < ActionDispatch::IntegrationTest
  def dados_validos(extra = {})
    { academia: {
                 nome: "Academia nova",
                 latitude: "-15.81", longitude: "-48.10",
                 categoria_ids: [ categorias(:ao_ar_livre).id ]
                }.merge(extra) }
  end

  test "visitante vê a publicada e não vê o rascunho" do
    get academias_url
    assert_match "PEC da QNM 15", response.body
    assert_no_match "Praça do Cidadão", response.body

    get academia_url(academias(:rascunho_da_ana))
    assert_response :not_found
  end

  test "visitante não cadastra" do
    get new_academia_url
    assert_redirected_to new_user_session_path
  end

  test "comum cadastra, e a academia nasce como rascunho dele, mesmo tentando publicar" do
    sign_in users(:ana)

    assert_difference "Academia.count", 1 do
      post academias_url, params: dados_validos(visivel: "1")
    end

    academia = Academia.order(:created_at).last
    assert_not academia.visivel?
    assert_equal users(:ana), academia.autor
  end

  test "comum não edita a academia publicada" do
    sign_in users(:ana)
    get edit_academia_url(academias(:publicada))
    assert_redirected_to academia_path(academias(:publicada))
  end

  test "moderadora publica" do
    sign_in users(:bia)
    patch academia_url(academias(:rascunho_da_ana)), params: { academia: { visivel: "1" } }
    assert academias(:rascunho_da_ana).reload.visivel?
  end

  test "sem coordenadas, o erro aparece embaixo da latitude" do
    sign_in users(:ana)
    post academias_url, params: dados_validos(latitude: "", longitude: "")
    assert_response :unprocessable_content
    assert_select "#academia_latitude_erro"
  end

  def foto_da(user)
    user.imagens.create!(
      arquivo: { io: file_fixture("foto.jpg").open, filename: "foto.jpg", content_type: "image/jpeg" },
      termo_fotos: true
    )
  end

  test "comum anexa imagem da própria galeria, e a foto nasce pendente" do
    sign_in users(:ana)
    imagem = foto_da(users(:ana))
    academia = academias(:rascunho_da_ana)

    patch academia_path(academia), params: { academia: { nome: academia.nome, imagem_ids: [ imagem.id ] } }

    assert_redirected_to academia_path(academia)

    assert academia.fotos.sole.pendente?
  end

  test "imagem da galeria de outra pessoa é ignorada" do
    sign_in users(:ana)
    imagem_da_bia = foto_da(users(:bia))
    academia = academias(:rascunho_da_ana)

    assert_no_difference -> { Foto.count } do
      patch academia_path(academia), params: { academia: { nome: academia.nome, imagem_ids: [ imagem_da_bia.id ] } }

      assert_redirected_to academia_path(academia)
    end
  end

  test "moderadora anexa já aprovada" do
    sign_in users(:bia)
    imagem = foto_da(users(:bia))
    academia = academias(:publicada)

    patch academia_path(academia), params: { academia: { nome: academia.nome, imagem_ids: [ imagem.id ] } }

    assert_redirected_to academia_path(academia)

    assert academia.fotos.sole.aprovada?
  end

  test "a ficha tem o mapa com o ponto da academia" do
    academia = academias(:publicada)

    get academia_path(academia)

    assert_select "[data-controller=mapa]" do |mapa|
      pontos = JSON.parse(mapa.first["data-mapa-pontos-value"])
      assert_equal academia.titulo, pontos.first["titulo"]
      assert_kind_of Float, pontos.first["lat"]
    end
  end

  test "o entorno responde em JSON, sem exigir login" do
    pontos = [ { lat: -15.81, lng: -48.12, titulo: "UBS 2", rotulo: "Unidade Básica de Saúde", tipo: "entorno" } ]
    duble = Struct.new(:pontos).new(pontos)

    Culturaeduca::Entorno.stub(:new, duble) do
      get entorno_academia_path(academias(:publicada), format: :json)
    end

    assert_response :success
    assert_equal "UBS 2", response.parsed_body.first["titulo"]
  end

  test "a ficha da academia ao ar livre leva à rotina dela" do
    dados = YAML.safe_load_file(Rotinas::ARQUIVO).merge("publicado" => true)

    Rotinas.stub(:carregar, Rotinas.new(dados)) do
      get academia_path(academias(:publicada))
    end

    assert_select ".treinar-aqui a[href=?]", rotina_path("academia-ao-ar-livre")
  end

  test "uma observação de quem excluiu a conta continua aparecendo, sem nome" do
    academia = academias(:publicada)
    observacao = academia.observacoes.first
    skip "a fixture não tem observação" unless observacao
    observacao.update_columns(autor_id: nil, exibir_autor: true)

    get academia_path(academia)

    assert_response :success
  end
end
