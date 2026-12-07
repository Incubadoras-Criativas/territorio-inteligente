require "test_helper"

class Users::RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "sem digitar EXCLUIR, a conta continua" do
    sign_in users(:ana)
    assert_no_difference -> { User.count } do
      delete user_registration_path, params: { confirmacao: "excluir" }
    end
  end

  test "digitando EXCLUIR, a conta é apagada" do
    sign_in users(:ana)
    assert_difference -> { User.count }, -1 do
      delete user_registration_path, params: { confirmacao: "EXCLUIR" }
    end
  end

  test "o admin não exclui a própria conta" do
    sign_in users(:admin)
    assert_no_difference -> { User.count } do
      delete user_registration_path, params: { confirmacao: "EXCLUIR" }
    end
  end
end
