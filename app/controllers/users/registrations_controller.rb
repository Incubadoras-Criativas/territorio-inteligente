# A exclusão da própria conta, com duas travas a mais que a do Devise
class Users::RegistrationsController < Devise::RegistrationsController
  before_action :conferir_exclusao, only: :destroy

  private

  def conferir_exclusao
    if resource.admin?
      redirect_to edit_perfil_path, alert: "A conta de administrador não pode ser excluída."
    elsif params[:confirmacao] != "EXCLUIR"
      redirect_to edit_perfil_path, alert: "Para excluir a conta, digite EXCLUIR."
    end
  end
end
