# 0360 — As rotinas de exercícios

> **Neste capítulo:** o Território Inteligente passa a dizer **o que fazer** em cada lugar. As rotinas de exercícios escritas por um profissional de educação física, Andrei Ribeiro, entram no sistema: uma para **calistenia** e outra para a **academia ao ar livre**, com 40 fichas ilustradas. O conteúdo fica num arquivo, ligado às academias pela **categoria** e às guias pelos **aparelhos**, e só aparece ao público **depois que o autor autoriza**. De quebra, nasce uma categoria nova: a **Estação de calistenia**.

**Tag deste capítulo:** `cap-0360`

---

## Para ter o código deste capítulo na sua máquina

```bash
cd ~/projetos/territorio-inteligente
git switch main
git pull
bundle install
bin/rails db:migrate
bin/rails test
```

Este capítulo não tem migrations nem gems novas: o `bundle install` e o `db:migrate` não vão fazer nada. A categoria nova (Parte 2) chega pelo `db:seed`:

```bash
bin/rails db:seed
```

O seed pode rodar quantas vezes for preciso: ele só cria o que ainda não existe.

> 🕰️ **Opcional: estudar o projeto exatamente como neste capítulo.**
> Se você está atrasado ou quer rever, crie uma branch de estudo a partir da tag do capítulo. Antes, **desligue o servidor** (Ctrl+C) e **desconecte o pgAdmin** (botão direito no servidor → *Disconnect Server*), porque o banco vai ser recriado.
>
> **1. Guarde uma cópia do seu banco** (um *dump*), para recuperar os seus dados na volta:
>
> ```bash
> pg_dump -Fc -f ~/banco-antes-do-estudo.dump territorio_inteligente_development
> ```
>
> - `pg_dump` copia o banco inteiro, estrutura e dados, para um arquivo.
> - `-Fc` usa o formato próprio do PostgreSQL, que o `pg_restore` sabe ler.
> - `-f ~/banco-antes-do-estudo.dump` é o arquivo da cópia, na sua pasta pessoal.
>
> **2. Viaje até o capítulo:**
>
> ```bash
> git switch -c estudo-0360 cap-0360
> bin/rails db:reset
> ```
>
> O `db:reset` **apaga** o banco de desenvolvimento e o recria exatamente como neste capítulo.
>
> **3. Para voltar ao presente** (de novo com o servidor desligado e o pgAdmin desconectado):
>
> ```bash
> git switch main
> bin/rails db:drop db:create
> pg_restore --no-owner -d territorio_inteligente_development ~/banco-antes-do-estudo.dump
> bin/rails db:migrate
> git branch -D estudo-0360
> ```
>
> - `db:drop db:create` apaga o banco do capítulo antigo e cria um vazio.
> - `pg_restore` devolve para ele a cópia do passo 1, com os seus cadastros. O `--no-owner` evita erro de permissão.
> - `db:migrate` aplica as migrations que tenham chegado depois da cópia. Se não houver nenhuma, ele não faz nada.
>
> Sem a cópia do passo 1, troque as linhas do `db:drop` e do `pg_restore` por `bin/rails db:migrate` e `bin/rails db:seed`: o banco volta ao presente, mas só com o admin, os usuários de exemplo, os equipamentos, o território e as categorias.
>
> Lembre: **a `main` é para trabalhar, as tags são para consultar.**

> 📖 **Como ler este capítulo.** Os comandos de construção mostrados nas partes seguintes (`bin/rails generate`, `bundle add`, a criação e a edição de arquivos) **já estão no código** que você baixou com o `git pull`. Os blocos com esses comandos começam com a linha `# 📖 JÁ ESTÁ NO PROJETO`. **Não execute esses comandos de novo**: eles estão aqui para você entender como cada parte foi feita e saber repetir num projeto seu. Rodar um `generate` ou um `install` de novo, por exemplo, criaria migrations repetidas, e o `db:migrate` daria erro.
>
> Execute só os comandos desta seção ("Para ter o código deste capítulo") e os das partes de **testes**, de **exercícios** e de **teste no navegador**.

---

## Parte 1 — Um profissional entra no projeto

As academias ao ar livre estão no mapa, com fotos, observações, guias dos aparelhos e os equipamentos públicos em volta. Faltava responder à pergunta de quem chega numa delas: **o que eu faço aqui, e quanto?**

Para isso, o projeto contratou **Andrei Ribeiro**, personal trainer (CREF 021297-G/DF). Ele escreveu um documento técnico com duas rotinas:

- **Calistenia**, para jovens iniciantes e intermediários: 20 exercícios com o peso do corpo, barras e paralelas;
- **Exercícios na academia ao ar livre**, para pessoas idosas e iniciantes: 20 exercícios, a maioria nos próprios aparelhos.

Cada exercício tem a mesma ficha: **séries, descanso, execução, cuidados e adaptação**, com uma ilustração. O documento traz também a estrutura de uma sessão, o modelo semanal, a progressão e as orientações de segurança.

As decisões deste capítulo:

| Decisão | Como fica no código |
| --- | --- |
| O conteúdo fica num **arquivo**, como as guias e as camadas | `conteudo/rotinas.yml` |
| As ilustrações ficam **dentro da aplicação** | `app/assets/images/exercicios/` |
| Nada aparece ao público **antes de o autor autorizar** | A chave `publicado` no YAML |
| A rotina aparece **na ficha da academia**, pela categoria | O campo `categoria` de cada módulo |
| A ficha do exercício aparece **na guia do aparelho** | O campo `equipamento` de cada exercício |
| O que é de segurança fica **sempre à vista** | Uma caixa no topo de cada página |
| O autor é **creditado** em todo lugar onde o conteúdo aparece | O campo `autoria` |

> 💡 **Respeitar o autor.** O conteúdo do Território Inteligente é publicado sob a licença **CC BY-SA**: qualquer pessoa pode copiar e adaptar, inclusive para uso comercial, desde que dê o crédito e mantenha a mesma licença. Por isso, antes de publicar, o autor precisa concordar **por escrito**, e o crédito acompanha o conteúdo em todas as páginas. As ilustrações também precisam ter origem conhecida: uma imagem tirada da internet não pode entrar, por melhor que seja.

---

## Parte 2 — Uma categoria nova

Até aqui, toda academia era uma **"Academia ao ar livre"**. Mas a turma da pesquisa de campo começou a cadastrar outro tipo de lugar: as **estações de calistenia**, com barras e paralelas, e sem os aparelhos coloridos.

No `db/seeds.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
Categoria.find_or_create_by!(nome: "Academia ao ar livre")
Categoria.find_or_create_by!(nome: "Estação de calistenia")
```

O slug nasce do nome, sozinho: `estacao-de-calistenia`. O `parameterize` do Rails tira o acento e o cedilha.

**Por que "Estação", e não "Equipamentos de calistenia"?** A categoria descreve **o lugar**, e não os aparelhos dele. E "Equipamentos" já é outra coisa no sistema: o menu das guias, o model `Equipamento`. Um nome que se confunde com outro conceito do sistema confunde quem usa e quem programa.

**Em produção**, o `db:seed` inteiro não foi executado. Foi criada só a categoria nova, com uma linha:

```bash
# 📖 JÁ ESTÁ NO PROJETO
RAILS_ENV=production bin/rails runner 'Categoria.find_or_create_by!(nome: "Estação de calistenia")'
```

> Rodar o seed inteiro num banco com dados reais só é seguro se **todas** as linhas dele puderem rodar duas vezes sem estragar nada. Na dúvida, roda-se só o necessário.

---

## Parte 3 — O conteúdo num arquivo

### 3.1 O `conteudo/rotinas.yml`

O documento do Andrei virou um arquivo, na mesma pasta das guias dos equipamentos. A estrutura, resumida:

```yaml
# 📖 JÁ ESTÁ NO PROJETO
# Rotinas de exercícios das academias ao ar livre e das estações de calistenia.
#
# Conteúdo: "Atividade física em espaços públicos", de Andrei Ribeiro,
# personal trainer, CREF 021297-G/DF. Licença CC BY-SA 4.0.
# Adaptação: "PEC" (nome usado no DF) foi trocado por "academia ao ar livre".

publicado: false

autoria: 'Fichas técnicas: Andrei Ribeiro, personal trainer, CREF 021297-G/DF'
aviso: A aplicação deve ser conduzida por profissional de Educação Física habilitado. ...
observacao: Os tempos são referências iniciais ...
criterios:
- A seleção deve respeitar a condição física, a experiência ...
seguranca:
- Antes da participação, realizar entrevista breve ...
- Interromper imediatamente a atividade diante de dor no peito, tontura, ...
progressao:
- 'Semanas 1–2: aprender os movimentos ...'

modulos:
- slug: calistenia
  categoria: estacao-de-calistenia
  titulo: Calistenia
  publico: Jovens iniciantes e intermediários
  apresentacao: O módulo reúne 20 exercícios básicos ...
  sessao:
  - etapa: Aquecimento
    tempo: 5–10 min
    descricao: Mobilidade dinâmica e preparação de punhos, ombros, quadris e tornozelos.
  semana: 'Exemplo: segunda-feira (empurrar, puxar e core); ...'
  exercicios:
  - slug: flexao-de-bracos-no-solo
    nome: Flexão de braços no solo
    series: 3 × 6–12
    descanso: 60–90 s
    execucao: Em posição de prancha alta, ...
    cuidados: Manter cabeça, tronco e quadril alinhados; ...
    adaptacao: 'Facilitar: apoiar os joelhos ou elevar as mãos em uma barra firme.'
    foto: exercicios/flexao-de-bracos-no-solo.jpg

- slug: academia-ao-ar-livre
  categoria: academia-ao-ar-livre
  titulo: Exercícios na academia ao ar livre
  publico: Pessoas idosas e iniciantes
  # ...
  exercicios:
  - slug: esqui
    nome: Esqui (Simulador de Esqui)
    equipamento: esqui
    series: 2 × 1–2 min
    # ...
```

O arquivo foi gerado **a partir do documento Word** do autor, por um programa, e não digitado à mão: são 40 exercícios, com cinco campos cada. Digitar tudo levaria várias aulas e traria erros de cópia.

### 3.2 Por que "academia ao ar livre", e não "PEC"

No DF, esses espaços se chamam **PEC** (Ponto de Encontro Comunitário). Mas o Território Inteligente quer servir a outras cidades, onde ninguém conhece esse nome. Por isso, o texto do autor foi adaptado: "PEC" virou "academia ao ar livre", com o gênero acertado ("da academia", "nem toda academia"). A adaptação está registrada no cabeçalho do arquivo, e foi comunicada ao autor.

> Um sistema que pretende crescer fala a língua de quem vai chegar, e não só a de quem já está.

### 3.3 As duas ligações

Dois campos ligam o conteúdo ao resto do sistema:

- **`categoria`**, em cada módulo: o slug de uma `Categoria`. É por ele que a ficha da academia sabe qual rotina mostrar (Parte 6).
- **`equipamento`**, em cada exercício de aparelho: o slug de um `Equipamento`. É por ele que a guia do esqui sabe que existe uma ficha de esqui (Parte 7).

São ligações **por slug**, e não por `id`. O `id` muda de um banco para outro: o esqui pode ser o número 3 na sua máquina e o 7 em produção. O slug é o mesmo em todo lugar. É o mesmo motivo pelo qual as guias dos equipamentos são arquivos com o nome do slug.

### 3.4 As ilustrações

As 40 imagens foram extraídas do documento e salvas em `app/assets/images/exercicios/`, cada uma com o nome do slug do exercício: `esqui.jpg`, `flexao-de-bracos-no-solo.jpg`...

**Por que dentro da aplicação, e não pelo Active Storage?** O Active Storage é para o que os **usuários enviam**: fotos da galeria, que passam pela moderação. As ilustrações são **conteúdo fixo**, como os avatares: entram pelo PR, junto com o código, e o Propshaft cuida do cache, com a impressão digital no nome.

---

## Parte 4 — A trava do autor

```yaml
# 📖 JÁ ESTÁ NO PROJETO
publicado: false
```

O deploy do projeto é um `git pull` do `main`: mesclou, publicou. Mas o conteúdo do Andrei só pode aparecer **depois que ele autorizar**. A chave `publicado` separa as duas coisas:

| `publicado` | Admin | Todos os outros |
| --- | --- | --- |
| `false` | Vê tudo, para revisar em produção | Não vê nada: as páginas respondem 404 |
| `true` | Vê tudo | Vê tudo |

Quando a autorização chegar, publicar é trocar **uma palavra** no arquivo, e o link para as rotinas entra no menu.

> Pense numa vitrine com a cortina fechada: a loja já está montada, e o dono pode entrar para arrumar. Abrir a cortina é um gesto só.

**Por que 404, e não "acesso negado"?** Para o público, a página ainda **não existe**. Um "acesso negado" diria que existe algo escondido ali.

---

## Parte 5 — A leitura: a classe `Rotinas`

Em `app/models/rotinas.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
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

  def das_categorias(slugs)
    modulos.select { slugs.include?(it.categoria) }
  end

  def do_equipamento(slug)
    modulos.flat_map(&:exercicios).select { it.equipamento == slug }
  end
end
```

### 5.1 O `Data.define`

```ruby
Exercicio = Data.define(:slug, :nome, :equipamento, :series, ...)
```

O **`Data`**, do Ruby 3.2 em diante, cria uma classe pequena, **só de leitura**, com campos nomeados. Depois disso, `exercicio.nome` e `exercicio.series` funcionam como os atributos de um model, sem banco de dados por trás.

> É como uma ficha de papel já preenchida: dá para ler cada campo pelo nome, mas não dá para rasurar. Um `Hash` seria uma folha em branco onde qualquer um escreve qualquer coisa: `exercicio["nmoe"]` devolve `nil` em silêncio, enquanto `exercicio.nmoe` dá erro na hora.

Duas consequências:

- **O `Data` exige todos os campos.** O `equipamento` é o único opcional (os exercícios de peso do corpo não têm aparelho), e por isso ganha um valor padrão: `{ equipamento: nil }.merge(...)`. Se o YAML trouxer o campo, ele vence; se não trouxer, fica `nil`.
- **`transform_keys(&:to_sym)`**: o YAML devolve as chaves como texto (`"nome"`), e o `Data` espera símbolos (`nome:`). O `**` espalha o hash como argumentos nomeados.

### 5.2 O `to_param`

```ruby
  Modulo = Data.define(...) do
    def to_param = slug
  end
```

É o mesmo método que o Active Record usa para montar URLs. Com ele, `rotina_path(modulo)` vira `/rotinas/calistenia`, e não `/rotinas/#<data Modulo ...>`.

### 5.3 Ler o arquivo uma vez por pedido

O `carregar` lê o YAML **uma vez**, e o controller guarda o objeto. Dentro dele, o `@modulos ||=` monta os módulos só na primeira vez que alguém pede. O arquivo é lido a cada **pedido**, e não a cada **método**: como nas guias, uma correção no YAML vale na hora, sem reiniciar.

### 5.4 Os métodos gerados

```ruby
  %w[autoria aviso observacao].each { |campo| define_method(campo) { @dados.fetch(campo) } }
```

O `define_method` **cria métodos em tempo de execução**: essa linha equivale a escrever três métodos, `autoria`, `aviso` e `observacao`, cada um devolvendo o seu campo. É a mesma ideia que o Rails usa para criar os métodos de cada coluna de um model.

O **`fetch`**, e não o `[]`: se um campo obrigatório faltar no arquivo, o erro aparece **na hora**, com o nome do campo, em vez de virar um buraco em branco na página.

### 5.5 O 404

```ruby
  def modulo(slug)
    modulos.find { it.slug == slug } or raise ActiveRecord::RecordNotFound
  end
```

Um módulo que não existe levanta o **`ActiveRecord::RecordNotFound`**, a mesma exceção de um `find` que não encontra o registro. O Rails já sabe transformá-la numa resposta **404**.

---

## Parte 6 — As páginas das rotinas

### 6.1 Rota e controller

No `config/routes.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  resources :rotinas, only: [ :index, :show ], param: :slug
```

Em `app/controllers/rotinas_controller.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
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
```

- A **trava** da Parte 4 fica no `before_action`: vale para as duas páginas.
- **`index_by(&:slug)`** transforma a lista de equipamentos num hash, com o slug como chave: `{ "esqui" => #<Equipamento>, ... }`. Na view, achar o aparelho de cada exercício é uma consulta ao hash, e não uma ida ao banco por exercício.
- **Só os aparelhos visíveis** entram. Um aparelho cadastrado mas ainda sem guia não ganha link: o exercício aparece, só sem o "Guia do aparelho".

### 6.2 A página de um módulo

Em `app/views/rotinas/show.html.erb`, a página segue a ordem em que alguém usaria o conteúdo:

1. o título, o público e o **crédito**;
2. a **caixa de segurança**;
3. a apresentação;
4. **como organizar o treino**: a tabela das etapas da sessão e o modelo semanal;
5. os **exercícios**;
6. **como progredir** e os critérios para escolher os exercícios.

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<h2>Exercícios</h2>
<%= render partial: "rotinas/exercicio", collection: @modulo.exercicios, locals: { equipamentos: @equipamentos } %>
```

O **`render partial: ..., collection:`** desenha o partial uma vez para cada exercício. Dentro dele, cada um chega como a variável `exercicio`, o nome do partial no singular. É o mesmo mecanismo do `render @observacoes`, na ficha da academia.

### 6.3 A caixa de segurança

Em `app/views/rotinas/_seguranca.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<aside class="aviso-seguranca" role="note" aria-label="Segurança">
  <p><strong><%= rotinas.quando_parar %></strong></p>
  <p><%= rotinas.aviso %></p>
  <details>
    <summary>Todas as orientações de segurança</summary>
    <ul><% rotinas.seguranca.each do |item| %><li><%= item %></li><% end %></ul>
  </details>
</aside>
```

Isto é conteúdo de **saúde**. Duas informações ficam sempre à vista, no topo:

- **quando parar**: dor no peito, tontura, falta de ar...;
- o aviso de que as fichas **não substituem** a avaliação de um profissional.

As outras orientações abrem num toque. Esconder tudo no fim da página seria mais bonito, e muito menos responsável.

A caixa é um **partial com variável local** (`rotinas:`), e não com a variável de instância `@rotinas`. Assim, ela funciona em qualquer página que a chame, como a guia do aparelho (Parte 7).

### 6.4 O exercício

Em `app/views/rotinas/_exercicio.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<% equipamentos = local_assigns.fetch(:equipamentos, {}) %>
<details class="exercicio" id="<%= exercicio.slug %>">
  <summary>
    <%= image_tag exercicio.foto, alt: "", loading: "lazy", width: 72, height: 48, class: "exercicio-miniatura" %>
    <span>
      <strong><%= exercicio.nome %></strong><br>
      <small><%= exercicio.series %> · descanso de <%= exercicio.descanso %></small>
    </span>
  </summary>

  <%= image_tag exercicio.foto, alt: "Ilustração: #{exercicio.nome}", loading: "lazy", class: "exercicio-foto" %>

  <dl class="exercicio-ficha">
    <dt>Como fazer</dt><dd><%= exercicio.execucao %></dd>
    <dt>Cuidados</dt><dd><%= exercicio.cuidados %></dd>
    <dt>Para facilitar ou progredir</dt><dd><%= exercicio.adaptacao %></dd>
  </dl>

  <% if (equipamento = equipamentos[exercicio.equipamento]) %>
    <p><%= link_to "Guia do aparelho: #{equipamento.nome}", equipamento %></p>
  <% end %>
</details>
```

- **`<details>` e `<summary>`**: o HTML já tem, sem JavaScript, um bloco que abre e fecha no toque. Fechado, cada exercício mostra só a miniatura, o nome e a dose, e os 20 cabem numa tela de celular. Aberto, mostra a ficha inteira.
- **Dois textos alternativos diferentes.** A miniatura tem `alt=""`, porque o nome já está escrito ao lado: o leitor de tela não precisa ler "Flexão de braços" duas vezes. A ilustração grande tem a descrição.
- **`loading: "lazy"`**: o navegador só baixa a imagem quando ela está para aparecer na tela. Uma página com 40 imagens abre rápido, mesmo em dados móveis.
- **`<dl>`, `<dt>` e `<dd>`**: a lista de definições do HTML, feita para pares de "nome e valor". É mais correta, para quem usa leitor de tela, do que uma série de parágrafos com negrito.
- **`local_assigns.fetch(:equipamentos, {})`**: na página da rotina, o partial recebe os equipamentos; na guia do aparelho, não precisa deles. O `local_assigns` deixa a variável ser **opcional**, com um hash vazio como padrão.
- **`id="<%= exercicio.slug %>"`**: cada exercício tem um endereço próprio. `/rotinas/calistenia#remada-australiana` leva direto a ele.

### 6.5 O CSS

Em `app/assets/stylesheets/55-rotinas.css`, as regras da caixa de segurança, dos exercícios e da tabela da sessão. Destaque para a caixa:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
/* A caixa de segurança: sempre à vista */
.aviso-seguranca {
  padding: var(--espaco-1);
  border-left: 4px solid var(--cor-roxo);
  background: rgb(255 255 255 / 0.6);
  border-radius: var(--raio);
}
```

Ela usa as variáveis do `01-tokens.css`, as mesmas do resto do site.

---

## Parte 7 — A rotina na academia e a ficha na guia

O mesmo conteúdo tem **duas portas de entrada**, cada uma para uma pergunta diferente.

### 7.1 Na ficha da academia: "o que eu faço aqui?"

No `AcademiasController#show`, ao fim da action:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    rotinas = Rotinas.carregar
    @modulos = rotinas.visivel_para?(current_user) ? rotinas.das_categorias(@academia.categorias.map(&:slug)) : []
```

E no `academias/show.html.erb`, logo depois da lista de equipamentos:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<% if @modulos.any? %>
  <section class="treinar-aqui">
    <h2>Treinar aqui</h2>
    <ul role="list">
      <% @modulos.each do |modulo| %>
        <li>
          <%= link_to modulo.titulo, rotina_path(modulo) %>
          <small>· <%= modulo.publico %></small>
        </li>
      <% end %>
    </ul>
  </section>
<% end %>
```

A **categoria** da academia escolhe a rotina: uma academia ao ar livre leva aos exercícios da academia ao ar livre; uma estação de calistenia, à calistenia. É uma **lista** porque um lugar pode ter as duas categorias, e então aparecem as duas rotinas.

Ligar pela categoria tem uma vantagem: a calistenia funciona **sem depender** do cadastro de nenhum aparelho. Basta a categoria da academia estar certa.

### 7.2 Na guia do aparelho: "como eu treino neste aparelho?"

No `EquipamentosController#show`, ao fim da action:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    rotinas = Rotinas.carregar
    @rotinas = rotinas if rotinas.visivel_para?(current_user)
    @exercicios = @rotinas ? @rotinas.do_equipamento(@equipamento.slug) : []
```

E no `equipamentos/show.html.erb`, depois do conteúdo da guia:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<% if @exercicios.any? %>
  <section>
    <h2>Como treinar neste aparelho</h2>
    <p class="dica"><%= @rotinas.autoria %></p>
    <%= render "rotinas/seguranca", rotinas: @rotinas %>
    <%= render partial: "rotinas/exercicio", collection: @exercicios %>
    <p><%= link_to "Ver a rotina completa", rotina_path("academia-ao-ar-livre") %></p>
  </section>
<% end %>
```

A guia escrita pela turma explica **o aparelho**; a ficha do Andrei diz **quanto e como** treinar nele. As duas se completam, na mesma página. E a caixa de segurança e o crédito vêm junto: onde o conteúdo do autor aparece, aparecem também o nome dele e as orientações de segurança.

Os dois partials, `_seguranca` e `_exercicio`, são **os mesmos** da página da rotina. Corrigir a ficha num lugar corrige nos dois.

---

## Parte 8 — Os testes

### 8.1 O conteúdo

Em `test/models/rotinas_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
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
```

O primeiro teste confere **o arquivo de verdade**, os 40 exercícios: todos os campos preenchidos, e a ilustração de cada um no lugar. Uma foto renomeada por engano deixa o CI vermelho, com o nome do arquivo.

O **`public_send(campo)`** chama o método cujo nome está na variável: `exercicio.public_send(:series)` é o mesmo que `exercicio.series`. Assim, uma única linha confere os seis campos.

### 8.2 A trava

Em `test/controllers/rotinas_controller_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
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
```

Os testes usam **o arquivo de verdade**, trocando só a chave `publicado`. Assim, eles conferem a trava nos dois sentidos **e**, de quebra, que as páginas inteiras renderizam sem erro com o conteúdo real. Quando o `publicado` virar `true` no arquivo, os testes continuam valendo.

### 8.3 A rotina na academia

No `test/controllers/academias_controller_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "a ficha da academia ao ar livre leva à rotina dela" do
    dados = YAML.safe_load_file(Rotinas::ARQUIVO).merge("publicado" => true)

    Rotinas.stub(:carregar, Rotinas.new(dados)) do
      get academia_path(academias(:publicada))
    end

    assert_select ".treinar-aqui a[href=?]", rotina_path("academia-ao-ar-livre")
  end
```

O **`a[href=?]`** é um seletor com um "buraco": o `assert_select` põe o segundo argumento no lugar do `?`. Ele confere que existe, dentro da seção, um link para exatamente aquele endereço.

### 8.4 Rodando

```bash
bin/rails test
bin/rails test:system
bin/rubocop
bin/brakeman --no-pager
```

---

## Parte 9 — Testando no navegador

**Logado como admin:**

1. Abra `/rotinas`: os dois módulos, com o crédito ao autor.
2. Abra `/rotinas/calistenia`: a caixa de segurança no topo, a tabela da sessão e os 20 exercícios, fechados. Toque num exercício: a ficha abre.
3. Abra a ficha de uma **academia ao ar livre**: a seção "Treinar aqui" leva aos exercícios da academia ao ar livre.
4. Abra a ficha de uma **estação de calistenia**: a seção leva à calistenia.
5. Abra a guia do **Esqui**: no fim, "Como treinar neste aparelho", com a ficha do Andrei e a caixa de segurança.

**Numa janela anônima**, as páginas de rotinas respondem 404, e nem a ficha da academia nem a guia do Esqui mostram as seções novas.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Renomear uma ilustração em `app/assets/images/exercicios/` e rodar `bin/rails test` | O teste do conteúdo falha, com o nome da foto |
| Apagar a `adaptacao` de um exercício no YAML e rodar `bin/rails test` | O teste falha: "Falta adaptacao em ..." |
| Abrir `/rotinas/nao-existe` logado como admin | 404 |
| Trocar a categoria de uma academia para as duas e abrir a ficha | "Treinar aqui" mostra as duas rotinas |
| Mudar `publicado` para `true` no seu computador e abrir numa janela anônima | As páginas aparecem. **Desfaça depois** com `git restore conteudo/rotinas.yml` |

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **CC BY-SA** | Licença que permite copiar e adaptar, inclusive comercialmente, com crédito ao autor e mantendo a mesma licença. |
| **`Data.define`** | Cria uma classe pequena, só de leitura, com campos nomeados. |
| **`define_method`** | Cria um método em tempo de execução. |
| **`public_send`** | Chama o método cujo nome está numa variável. |
| **`index_by`** | Transforma uma lista num hash, com a chave escolhida. |
| **`local_assigns`** | As variáveis locais que um partial recebeu; permite variáveis opcionais. |
| **`<details>` e `<summary>`** | Um bloco do HTML que abre e fecha no toque, sem JavaScript. |
| **`<dl>`, `<dt>`, `<dd>`** | A lista de definições do HTML: pares de nome e valor. |
| **`loading="lazy"`** | Só baixa a imagem quando ela está para aparecer na tela. |
| **Âncora** (`#slug`) | A parte do endereço depois do `#`, que leva a um ponto da página. |

---

## O que aprendemos

- Um profissional de fora traz um conteúdo que a turma não poderia escrever, e esse conteúdo tem dono: autorização por escrito e crédito em todo lugar.
- Converter um documento com um programa é mais rápido e mais confiável do que digitar.
- Ligações entre conteúdo e banco usam o slug, que é o mesmo em todo lugar, e não o `id`.
- O que vai ao ar e o que é publicado podem ser separados por uma chave.
- Conteúdo de saúde põe a segurança à vista, e não no rodapé.
- O mesmo conteúdo pode ter duas portas de entrada, com os mesmos partials por trás.
- O HTML já resolve muita coisa sem JavaScript: `<details>`, `<dl>`, `loading="lazy"`.
- Um teste que confere o arquivo de verdade protege o conteúdo tanto quanto o código.

**Próximo capítulo:** [0370 — Excluir a conta](0370-excluir-conta.md)

---

## Fontes

- [Creative Commons — Atribuição-CompartilhaIgual 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.pt-br)
- [Ruby — `Data`](https://docs.ruby-lang.org/en/master/Data.html)
- [Ruby — `Module#define_method`](https://docs.ruby-lang.org/en/master/Module.html#method-i-define_method)
- [Rails — `Enumerable#index_by`](https://api.rubyonrails.org/classes/Enumerable.html#method-i-index_by)
- [Guia do Rails — Layouts and Rendering: Rendering Collections](https://guides.rubyonrails.org/layouts_and_rendering.html#rendering-collections)
- [Guia do Rails — Rails Routing: Overriding the Named Route Parameters](https://guides.rubyonrails.org/routing.html#overriding-named-route-parameters)
- [MDN — `<details>`](https://developer.mozilla.org/pt-BR/docs/Web/HTML/Element/details)
- [MDN — `<dl>`](https://developer.mozilla.org/pt-BR/docs/Web/HTML/Element/dl)
- [MDN — Carregamento preguiçoso (`loading="lazy"`)](https://developer.mozilla.org/pt-BR/docs/Web/Performance/Lazy_loading)
- [W3C — Imagens decorativas e o `alt` vazio](https://www.w3.org/WAI/tutorials/images/decorative/)
