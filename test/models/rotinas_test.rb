require "test_helper"

class RotinasTest < ActiveSupport::TestCase
  test "todo exercício tem os campos da ficha e a foto existe" do
    Rotinas.carregar.modulos.flat_map(&:exercicios).each do |exercicio|
      %i[nome series descanso execucao cuidados adaptacao].each do |campo|
        assert exercicio.public_send(campo).present?, "Falta #{campo} em #{exercicio.slug}"
      end
      assert File.exist?(Rails.root.join("app/assets/images", exercicio.foto)), "Foto não encontrada: #{exercicio.foto}"
    end
  end

  test "um módulo que não existe dá 404" do
    assert_raises(ActiveRecord::RecordNotFound) { Rotinas.carregar.modulo("nao-existe") }
  end
end
