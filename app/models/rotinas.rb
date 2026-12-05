# As rotinas de exercícios do Andrei Ribeiro, lidas do conteudo/rotinas.yml.
# Como as guias e as camadas: mudou o arquivo, vale na hora.
class Rotinas
  ARQUIVO = Rails.root.join("conteudo/rotinas.yml")

  Etapa = Data.define(:etapa, :tempo, :descricao)
  Exercicio = Data.define(:slug, :nome, :equipamento, :series, :descanso, :execucao, :cuidados, :adaptacao, :foto)
  Modulo = Data.define(:slug, :categoria, :titulo, :publico, :apresentacao, :sessao, :semana, :exercicios) do
    def to_param = slug
  end

  def self.carregar
    new(YAML.safe_load_file(ARQUIVO))
  end

  def initialize(dados)
    @dados = dados
  end

  # Até o autor autorizar, só o admin vê
  def visivel_para?(user)
    @dados.fetch("publicado", false) || user&.admin? || false
  end

  %w[autoria aviso observacao].each { |campo| define_method(campo) { @dados.fetch(campo) } }
  %w[criterios seguranca progressao].each { |campo| define_method(campo) { @dados.fetch(campo) } }

  # O item de segurança que precisa estar sempre à vista
  def quando_parar
    seguranca.find { it.start_with?("Interromper") }
  end

  def modulos
    @modulos ||= @dados.fetch("modulos").map do |m|
      Modulo.new(
        slug: m["slug"], categoria: m["categoria"], titulo: m["titulo"], publico: m["publico"],
        apresentacao: m["apresentacao"], semana: m["semana"],
        sessao: m["sessao"].map { Etapa.new(**it.transform_keys(&:to_sym)) },
        exercicios: m["exercicios"].map { Exercicio.new(**{ equipamento: nil }.merge(it.transform_keys(&:to_sym))) }
      )
    end
  end

  def modulo(slug)
    modulos.find { it.slug == slug } or raise ActiveRecord::RecordNotFound
  end

  def do_equipamento(slug)
    modulos.flat_map(&:exercicios).select { it.equipamento == slug }
  end

  def das_categorias(slugs)
    modulos.select { slugs.include?(it.categoria) }
  end
end
