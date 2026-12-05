class RotinasController < ApplicationController
  before_action :carregar_rotinas

  def index
  end

  def show
    @modulo = @rotinas.modulo(params[:slug])
    # Só os aparelhos com guia publicada ganham link
    @equipamentos = Equipamento.where(visivel: true, slug: @modulo.exercicios.filter_map(&:equipamento))
    .index_by(&:slug)
  end

  private

  def carregar_rotinas
    @rotinas = Rotinas.carregar
    raise ActiveRecord::RecordNotFound unless @rotinas.visivel_para?(current_user)
  end
end
