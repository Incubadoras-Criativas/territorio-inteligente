# 0330 — Os equipamentos do entorno

> **Neste capítulo:** o mapa da ficha de cada academia passa a mostrar os **equipamentos públicos que existem em volta**: unidades de saúde, escolas, bibliotecas, CRAS... Os dados vêm do **Geoserver do CulturaEduca**, pelo serviço **WFS** que investigamos nos tutoriais 040 e 041. Quais camadas buscar fica num **arquivo de configuração** que a turma escolheu, e as respostas ficam guardadas num **cache de 90 dias**, para não sobrecarregar o servidor dos outros. A página abre na hora, e o mapa pede os pontos do entorno **depois**, sem fazer ninguém esperar.

**Tag deste capítulo:** `cap-0330`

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

Este capítulo não tem migrations: o `db:migrate` não vai fazer nada. O `bundle install` traz a gem `minitest-mock`, usada num teste novo, e as atualizações de segurança da Parte 9.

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
> git switch -c estudo-0330 cap-0330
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
> git branch -D estudo-0330
> ```
>
> - `db:drop db:create` apaga o banco do capítulo antigo e cria um vazio.
> - `pg_restore` devolve para ele a cópia do passo 1, com os seus cadastros. O `--no-owner` evita erro de permissão.
> - `db:migrate` aplica as migrations que tenham chegado depois da cópia. Se não houver nenhuma, ele não faz nada.
>
> Sem a cópia do passo 1, troque as linhas do `db:drop` e do `pg_restore` por `bin/rails db:migrate` e `bin/rails db:seed`: o banco volta ao presente, mas só com o admin, os usuários de exemplo, os equipamentos, o território e a categoria.
>
> Lembre: **a `main` é para trabalhar, as tags são para consultar.**

> 📖 **Como ler este capítulo.** Os comandos de construção mostrados nas partes seguintes (`bin/rails generate`, `bundle add`, a criação e a edição de arquivos) **já estão no código** que você baixou com o `git pull`. Os blocos com esses comandos começam com a linha `# 📖 JÁ ESTÁ NO PROJETO`. **Não execute esses comandos de novo**: eles estão aqui para você entender como cada parte foi feita e saber repetir num projeto seu. Rodar um `generate` ou um `install` de novo, por exemplo, criaria migrations repetidas, e o `db:migrate` daria erro.
>
> Execute só os comandos desta seção ("Para ter o código deste capítulo") e os das partes de **testes**, de **exercícios** e de **teste no navegador**.

---

## Parte 1 — O que existe em volta

Uma academia ao ar livre não fica sozinha no bairro. Perto dela pode haver uma UBS, uma escola, uma biblioteca, um CRAS. Para quem usa a academia, e para quem pesquisa o território, saber o que existe em volta muda a leitura do lugar.

O Território Inteligente não precisa cadastrar esses equipamentos: o **CulturaEduca** já tem todos eles, vindos de bases públicas (CNES, Censo Escolar, Censo SUAS...). Nos tutoriais 040 e 041, investigamos como o mapa do CulturaEduca os busca e descobrimos o caminho: o serviço **WFS** do Geoserver devolve, em GeoJSON, os pontos de uma camada dentro de um retângulo.

As decisões da turma:

| Decisão | Como fica no código |
| --- | --- |
| Buscar os pontos **camada por camada**, pelo `TYPENAME` | Um pedido `GetFeature` por camada |
| As camadas ficam num **arquivo**, e não no código | `config/camadas_culturaeduca.yml` |
| Guardar as respostas por **90 dias** | `Rails.cache`, com `expires_in` |
| Buscar num raio de **1 km**, ajustável | `raio_km` no arquivo de configuração |
| A página **não espera** pelo CulturaEduca | Uma rota própria, pedida pelo mapa depois que a página abre |
| Só **equipamentos públicos**, nunca pessoas | Só camadas `culturaeduca:eq_`, garantido por um teste |

---

## Parte 2 — As camadas num arquivo

Em `config/camadas_culturaeduca.yml`:

```yaml
# 📖 JÁ ESTÁ NO PROJETO
# Equipamentos públicos do CulturaEduca exibidos em volta de cada academia.
#
# Para cada camada:
#   typename:   o nome da camada no Geoserver (tutorial 040, seção 6.1)
#   rotulo:     como o tipo aparece no mapa
#   campo_nome: o campo que traz o nome (tutorial 040, seção 6.4)
#   campo_link: (opcional) um campo com link para mais informações
#
# Só camadas de equipamentos públicos, que começam com "culturaeduca:eq_".
# Um teste garante essa regra.

raio_km: 1
validade_dias: 90
maximo_por_camada: 50

camadas:
  - typename: culturaeduca:eq_bibliotecas_2023
    rotulo: Biblioteca
    campo_nome: nome

  - typename: culturaeduca:eq_saude_2025_unidade_basica_view
    rotulo: Unidade Básica de Saúde
    campo_nome: no_fantasia
    campo_link: url_cnes
```

O arquivo do projeto tem também as camadas que a turma escolheu na aula do tutorial 041. Aqui aparecem só as duas primeiras, que servem de modelo.

Por que um arquivo, e não o código?

> Pense no cardápio de um restaurante. A cozinha (o código) sabe preparar qualquer prato; o cardápio (o arquivo) diz quais pratos são servidos hoje. Para trocar um prato, ninguém precisa reformar a cozinha.

- **Quem escolhe as camadas não precisa saber Ruby.** Basta saber ler o Geoserver, como no tutorial 041.
- **Toda mudança continua passando pelo PR.** O arquivo está no repositório, então cada camada nova é revisada, testada pelo CI e fica no histórico. Isso protege contra a camada de pessoas entrar por engano.
- **Cada camada diz onde está o nome.** As bases são diferentes: nas bibliotecas o nome está em `nome`, na saúde em `no_fantasia`, nas escolas em `no_entidade`, no CRAS em `q01`. Sem o `campo_nome`, o código não saberia onde procurar.

---

## Parte 3 — A busca: `Culturaeduca::Entorno`

Em `app/models/culturaeduca/entorno.rb`. É um PORO, como o `Moderacao::Pendencias` do capítulo 0300: uma classe Ruby comum, sem banco de dados.

```ruby
# 📖 JÁ ESTÁ NO PROJETO
require "net/http"

module Culturaeduca
  # Busca, no Geoserver do CulturaEduca, os equipamentos públicos
  # em volta de um ponto, guardando a resposta no cache.
  class Entorno
    ARQUIVO = Rails.root.join("config/camadas_culturaeduca.yml")
    ENDERECO = URI("https://geoserver.culturaeduca.cc/geoserver/wfs")
    TEMPO_LIMITE = 3 # segundos

    # Lido a cada uso, como as guias: mudou o arquivo, vale na hora.
    def self.configuracao
      YAML.safe_load_file(ARQUIVO)
    end

    def initialize(lat:, lng:)
      @lat = lat.to_f
      @lng = lng.to_f
      @config = self.class.configuracao
    end

    def pontos
      @config.fetch("camadas").flat_map { |camada| pontos_da(camada) }
    end

    private

    def pontos_da(camada)
      Rails.cache.fetch(chave(camada), expires_in: @config.fetch("validade_dias").days, skip_nil: true) do
        buscar(camada)
      end || []
    end

    # Qualquer mudança na camada (campo do nome, rótulo...) ou no raio gera uma chave nova.
    def chave(camada)
      [ "culturaeduca", Digest::MD5.hexdigest(camada.to_json), raio_km, @lat.round(4), @lng.round(4) ]
    end

    def raio_km
      @config.fetch("raio_km")
    end

    # O retângulo em volta do ponto. Na versão 1.0.0 do WFS:
    # longitude mínima, latitude mínima, longitude máxima, latitude máxima.
    def bbox
      graus_lat = raio_km / 111.0
      graus_lng = raio_km / (111.0 * Math.cos(@lat * Math::PI / 180))
      [ @lng - graus_lng, @lat - graus_lat, @lng + graus_lng, @lat + graus_lat ].map { it.round(6) }.join(",")
    end

    def buscar(camada)
      uri = ENDERECO.dup
      uri.query = URI.encode_www_form(
        SERVICE: "WFS", VERSION: "1.0.0", REQUEST: "GetFeature",
        TYPENAME: camada.fetch("typename"), BBOX: bbox,
        MAXFEATURES: @config.fetch("maximo_por_camada"),
        OUTPUTFORMAT: "application/json"
      )

      resposta = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
                                 open_timeout: TEMPO_LIMITE, read_timeout: TEMPO_LIMITE) do |http|
        http.get(uri.request_uri)
      end
      return nil unless resposta.is_a?(Net::HTTPSuccess)

      JSON.parse(resposta.body).fetch("features", []).filter_map { converter(it, camada) }
    rescue StandardError => erro
      # Servidor fora do ar, lento ou resposta estranha: a ficha abre sem esses pontos.
      # Devolver nil faz o cache NÃO guardar a falha; na próxima visita, tenta de novo.
      Rails.logger.warn("[CulturaEduca] #{camada['typename']}: #{erro.class}: #{erro.message}")
      nil
    end

    def converter(feature, camada)
      lng, lat = feature.dig("geometry", "coordinates") # GeoJSON: [longitude, latitude]!
      return if lat.nil? || lng.nil?

      propriedades = feature.fetch("properties", {})
      {
        lat: lat,
        lng: lng,
        titulo: propriedades[camada.fetch("campo_nome")].presence || camada.fetch("rotulo"),
        rotulo: camada.fetch("rotulo"),
        tipo: "entorno",
        url: link_seguro(camada, propriedades)
      }.compact
    end

    def link_seguro(camada, propriedades)
      link = camada["campo_link"] && propriedades[camada["campo_link"]]
      link if link.to_s.match?(%r{\Ahttps?://})
    end
  end
end
```

Vamos por partes.

### 3.1 O pedido

O `buscar` monta exatamente o pedido que fizemos com o `curl` no tutorial 040, seção 6.2: `SERVICE=WFS`, `REQUEST=GetFeature`, o `TYPENAME` da camada, o `BBOX` e o `MAXFEATURES`. O `URI.encode_www_form` faz o papel do `-d` do `curl`: junta os parâmetros depois do `?`, separados por `&`, e codifica os caracteres especiais.

O **`Net::HTTP`** já vem com o Ruby: não foi preciso nenhuma gem nova.

### 3.2 O retângulo

O `BBOX` é escrito em **graus**, e o raio está em **quilômetros**. A conversão:

- **Latitude:** a volta da Terra passando pelos polos tem cerca de 40.000 km, e uma volta tem 360 graus. 40.000 ÷ 360 ≈ **111 km por grau**. Então 1 km para o norte ou para o sul é 1 ÷ 111 ≈ 0,009 grau.
- **Longitude:** pense nos **gomos de uma laranja**. Os meridianos são as linhas entre os gomos: no equador, os gomos são largos; nos polos, se encontram num ponto. Um grau de longitude mede 111 km no equador e vai encolhendo até zero no polo. Quanto encolhe é o **cosseno da latitude**: em Ceilândia, cos(15,8°) ≈ 0,96, e um grau de longitude mede cerca de 106,8 km.

Dois detalhes de Ruby na conta:

- **`Math::PI / 180`**: o `Math.cos` trabalha em **radianos**, não em graus. Multiplicar por π/180 converte.
- **`111.0`, com ponto**: se o `raio_km` fosse o inteiro `1`, a conta `1 / 111` seria uma divisão inteira, e daria **zero**. Com `111.0`, o Ruby faz a conta com decimais.

### 3.3 A ordem invertida

```ruby
lng, lat = feature.dig("geometry", "coordinates") # GeoJSON: [longitude, latitude]!
```

O GeoJSON escreve as coordenadas como **[longitude, latitude]**, ao contrário do Leaflet e do nosso mapa (tutorial 040, seção 5.5). Essa linha resolve a troca **num único lugar**, com um comentário para quem vier depois. Daqui em diante, todo o sistema trabalha com `lat` e `lng` pelo nome, sem depender de ordem.

### 3.4 O cache

```ruby
Rails.cache.fetch(chave(camada), expires_in: @config.fetch("validade_dias").days, skip_nil: true) do
  buscar(camada)
end || []
```

É o **bilhete na geladeira** do tutorial 040, Parte 4. O `Rails.cache.fetch` funciona assim:

1. procura a **chave** no cache;
2. se encontrar, e ainda estiver na validade, devolve o que estava guardado, **sem executar o bloco**;
3. se não encontrar, executa o bloco (`buscar`), guarda o resultado com a validade pedida e o devolve.

Três escolhas importantes:

- **`skip_nil: true`**: quando o Geoserver falha, o `buscar` devolve `nil`, e o `skip_nil` faz o cache **não guardar** a falha. Sem ele, uma queda de 5 minutos do servidor deixaria a academia sem pontos por 90 dias. Com ele, a próxima visita tenta de novo.
- **A chave leva um resumo da camada**, o `Digest::MD5.hexdigest(camada.to_json)`. O MD5 transforma o texto da camada numa "impressão digital" curta. Se alguém corrigir o `campo_nome` de uma camada no arquivo, a impressão digital muda, a chave muda, e os pontos são buscados de novo, já com o nome certo. Ninguém precisa limpar o cache à mão.
- **As coordenadas entram arredondadas** (`round(4)`, cerca de 11 metros). Duas consultas para o mesmo lugar usam o mesmo bilhete.

> Em produção, o cache mora no **Solid Cache**, que guarda as respostas no banco de dados (`config.cache_store = :solid_cache_store`). Em desenvolvimento, o cache vem **desligado**, e cada visita consulta o Geoserver. Para ligá-lo, rode `bin/rails dev:cache`. O mesmo comando o desliga de novo.

### 3.5 Quando o servidor dos outros falha

O `rescue StandardError` pega qualquer problema do pedido: o servidor fora do ar, a demora maior que o `TEMPO_LIMITE` de 3 segundos, um JSON quebrado. Em todos os casos, a ficha da academia continua funcionando, só sem os pontos daquela camada, e o problema fica registrado no log com a etiqueta `[CulturaEduca]`.

> Depender da API de outro sistema é como combinar uma carona: se o motorista não aparecer, você ainda precisa chegar. A página **nunca** pode ficar refém de um servidor que não é nosso.

### 3.6 O link seguro

```ruby
def link_seguro(camada, propriedades)
  link = camada["campo_link"] && propriedades[camada["campo_link"]]
  link if link.to_s.match?(%r{\Ahttps?://})
end
```

O link vem de um servidor que não é nosso. Um link que começasse com `javascript:` executaria código no navegador de quem clicasse. O `link_seguro` só aceita endereços que começam com `http://` ou `https://`. Qualquer outra coisa é descartada, e o ponto aparece sem link.

### 3.7 O nome que falta

```ruby
titulo: propriedades[camada.fetch("campo_nome")].presence || camada.fetch("rotulo"),
```

Se o campo do nome vier vazio, ou se o `campo_nome` estiver errado no arquivo, o ponto aparece com o **rótulo** da camada ("Biblioteca", "CRAS"...). Isso evita pinos sem nome, e serve de pista: um balão que mostra só o rótulo indica um `campo_nome` errado.

---

## Parte 4 — A rota do entorno

### 4.1 A rota

Em `config/routes.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  resources :academias, only: [ :index, :show, :new, :create, :edit, :update ] do
    get :entorno, on: :member
    resources :observacoes, only: [ :new, :create, :edit, :update ]
  end
```

O **`on: :member`** cria uma rota para **uma** academia: `/academias/2/entorno`, com o helper `entorno_academia_path`. Com `on: :collection`, seria uma rota para a lista inteira (`/academias/entorno`).

### 4.2 O controller

Em `app/controllers/academias_controller.rb`, duas linhas mudam e uma action entra:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  before_action :authenticate_user!, except: [ :index, :show, :entorno ]
  before_action :carregar_academia, only: [ :show, :edit, :update, :entorno ]
```

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  # Os equipamentos públicos em volta, pedidos pelo mapa depois que a página abre
  def entorno
    pontos = Culturaeduca::Entorno.new(lat: @academia.latitude, lng: @academia.longitude).pontos
    render json: pontos
  end
```

- **O `except` do login**: a ficha da academia é pública. Sem o `:entorno` nessa lista, um visitante veria a ficha, mas o pedido dos pontos seria desviado para a tela de login.
- **O `carregar_academia`**: é o mesmo `before_action` da ficha, que usa o `Academia.permitidas_para(current_user)`. Só se pede o entorno de uma academia que a pessoa pode ver. Um rascunho continua protegido.
- **`render json:`**: o Rails transforma a lista de pontos em JSON. A resposta tem o mesmo formato que o mapa já conhece: `lat`, `lng`, `titulo`, `tipo`, `url`, mais o `rotulo`.

### 4.3 Por que uma rota separada

A primeira visita a uma academia, com o cache vazio, faz uma consulta ao Geoserver **para cada camada**. Se a ficha esperasse por todas, ela poderia demorar vários segundos para abrir. Com a rota separada:

1. a ficha abre **na hora**, com o mapa e o pino da academia;
2. o mapa pede o `/academias/2/entorno.json`;
3. quando a resposta chega, os pinos do entorno aparecem.

> É como pedir a comida e a bebida num restaurante: a bebida chega primeiro, e você não fica com sede esperando o prato.

---

## Parte 5 — O mapa busca o entorno

### 5.1 A view

Em `app/views/academias/show.html.erb`, o `div` do mapa ganha uma linha:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<div class="mapa-ficha" data-controller="mapa"
     data-mapa-pontos-value="<%= pontos_do_mapa(@academia).to_json %>"
     data-mapa-entorno-url-value="<%= entorno_academia_path(@academia, format: :json) %>"
     role="region" aria-label="Mapa com a localização de <%= @academia.titulo %>"></div>
```

O endereço do entorno vem do servidor, pelo helper de rota. O JavaScript não precisa saber montar URLs.

### 5.2 O controller `mapa`

Em `app/javascript/controllers/mapa_controller.js`, o controller ganha um valor novo, opcional, como no capítulo 0320:

```js
// 📖 JÁ ESTÁ NO PROJETO
  static values = {
    pontos: Array,
    entornoUrl: String,
    // Marco Zero do DF, para quando não há nenhum ponto
    centro: { type: Array, default: [ -15.7942, -47.8825 ] }
  }
```

No `connect`, os marcadores passam a ser **guardados no controller** (`this.marcadores`), porque o entorno vai precisar deles depois. E, no fim, o pedido do entorno:

```js
// 📖 JÁ ESTÁ NO PROJETO
    this.marcadores = this.pontosValue.map((ponto) => this.marcador(ponto).addTo(this.mapa))
    this.enquadrar(this.marcadores)

    // Tocou ou clicou no mapa: a pessoa quer mexer nele
    this.mapa.once("click", () => this.liberar())

    // Os equipamentos do entorno chegam depois: a página não espera por eles
    if (this.hasEntornoUrlValue) this.carregarEntorno()
```

A capa, que não tem `entornoUrl`, continua igual: o `hasEntornoUrlValue` é falso, e nada é pedido.

O pedido em si:

```js
// 📖 JÁ ESTÁ NO PROJETO
  async carregarEntorno() {
    try {
      const resposta = await fetch(this.entornoUrlValue, { headers: { Accept: "application/json" } })
      if (!resposta.ok || !this.mapa) return

      const pontos = await resposta.json()
      if (!this.mapa) return // a pessoa saiu da página enquanto esperava

      const novos = pontos.map((ponto) => this.marcador(ponto).addTo(this.mapa))
      // Reenquadra para mostrar tudo, a menos que a pessoa já esteja mexendo no mapa
      if (!this.liberado) this.enquadrar([ ...this.marcadores, ...novos ])
    } catch (erro) {
      // Sem o entorno, o mapa continua mostrando a academia
      console.error("[entorno]", erro)
    }
  }
```

- **`async` e `await`**: o `fetch` faz o pedido sem travar a página. O `await` diz "espere a resposta aqui, mas deixe o resto da página funcionando enquanto isso".
- **`if (!this.mapa) return`**: a resposta pode chegar depois que a pessoa já saiu da página. Nesse caso, o `disconnect` já removeu o mapa, e não há onde desenhar. Para isso funcionar, o `disconnect` passou a esquecer o mapa:

  ```js
  // 📖 JÁ ESTÁ NO PROJETO
    disconnect() {
      this.mapa?.remove()
      this.mapa = null
    }
  ```

- **Reenquadrar**: com os pontos novos, o mapa se afasta para mostrar a academia **e** o entorno. Mas, se a pessoa já estiver mexendo no mapa, ele fica onde ela deixou. O `liberar` passou a registrar isso:

  ```js
  // 📖 JÁ ESTÁ NO PROJETO
    liberar() {
      this.liberado = true
      this.mapa.dragging.enable()
      this.mapa.scrollWheelZoom.enable()
    }
  ```

- **`console.error`**: se algo der errado, o mapa continua com a academia, e o visitante não vê erro nenhum. Mas o problema fica registrado no Console do navegador, para quem for investigar. Um `catch` vazio esconderia o erro de todo mundo, inclusive de quem precisa consertá-lo.

### 5.3 O balão

O `marcador` passou a mostrar também o **tipo** do ponto, e a abrir links externos em outra aba:

```js
// 📖 JÁ ESTÁ NO PROJETO
  marcador({ lat, lng, titulo, tipo, url, rotulo }) {
    // O nome é digitado por qualquer pessoa: entra como texto, e nunca é interpretado como HTML
    const balao = document.createElement("div")
    const nome = document.createElement(url ? "a" : "span")
    nome.textContent = titulo

    if (url) {
      nome.href = url
      if (new URL(url, location.href).origin !== location.origin) {
        nome.target = "_blank"
        nome.rel = "noopener"
      }
    }
    balao.append(nome)

    if (rotulo) {
      const tipoDoPonto = document.createElement("small")
      tipoDoPonto.textContent = rotulo
      balao.append(document.createElement("br"), tipoDoPonto)
    }

    return L.marker([ lat, lng ], {
      icon: pino(tipo),
      title: titulo,
      keyboard: true,
      zIndexOffset: tipo === "academia" ? 1000 : 0
    }).bindPopup(balao)
  }
```

- **O nome e o rótulo entram por `textContent`**, como antes: protegidos contra XSS, mesmo vindo de um servidor que não é nosso.
- **`origin`**: a "origem" de um endereço é o protocolo mais o servidor (`https://territoriointeligente...`). O link da ficha de uma academia tem a nossa origem, e abre na mesma aba. O link para a ficha do CNES tem outra origem, e abre em outra aba, com `rel="noopener"`, para a página aberta não ter acesso à nossa.
- **`zIndexOffset`**: o Leaflet empilha os pinos pela latitude, e uma UBS colada à academia poderia escondê-la. A academia é o assunto da página, então fica sempre por cima.

---

## Parte 6 — O pino do entorno

O `mapas.js` do capítulo 0270 já estava preparado: o `pino(tipo)` gera a classe `pino-${tipo}`, e o comentário dizia *"para cada tipo ter a sua cor no futuro"*. O futuro chegou, e o JavaScript não precisou mudar.

No `01-tokens.css`, uma cor nova:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
  --cor-entorno: #1f6f8b;
```

No `15-formularios.css`:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
/* O pino: uma gota com borda roxa; laranja para academias, azul-petróleo para o entorno */
.pino {
  background: var(--cor-laranja);
  border: 3px solid var(--cor-roxo);
  border-radius: 50% 50% 50% 0;
  transform: rotate(-45deg);
}

.pino-entorno {
  background: var(--cor-entorno);
}
```

O pino do entorno tem as duas classes, `pino pino-entorno`. Ele herda a forma da regra `.pino` e só troca o fundo.

O **azul-petróleo** é quase o complementar do laranja: academia e entorno se distinguem de longe. E é escuro o bastante para aparecer bem sobre o fundo claro do mapa.

---

## Parte 7 — Os testes

### 7.1 A regra de privacidade vira teste

Em `test/models/culturaeduca/entorno_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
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
```

O primeiro teste é a regra da Parte 4 do tutorial 040, *"nunca a localização de pessoas"*, transformada em algo que o **CI garante**. Se alguém acrescentar ao arquivo a camada de agentes individuais, o PR fica vermelho, e não pode ser mesclado.

> Uma regra combinada depende da memória de todo mundo. Uma regra testada não depende da memória de ninguém.

### 7.2 O entorno sem o servidor dos outros

No `test/controllers/academias_controller_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
require "minitest/mock"

  test "o entorno responde em JSON, sem exigir login" do
    pontos = [ { lat: -15.81, lng: -48.12, titulo: "UBS 2", rotulo: "Unidade Básica de Saúde", tipo: "entorno" } ]
    duble = Struct.new(:pontos).new(pontos)

    Culturaeduca::Entorno.stub(:new, duble) do
      get entorno_academia_path(academias(:publicada), format: :json)
    end

    assert_response :success
    assert_equal "UBS 2", response.parsed_body.first["titulo"]
  end
```

Um teste **não pode** depender do Geoserver: o CI não pode ficar vermelho porque um servidor que não é nosso caiu, ou porque uma UBS mudou de nome. Por isso, o teste troca o `Culturaeduca::Entorno` por um **dublê**.

> No cinema, o dublê entra na cena perigosa no lugar do ator. Aqui, o `stub` faz o `Culturaeduca::Entorno.new` devolver o dublê, durante o bloco, em vez de criar o objeto de verdade. O dublê é um `Struct` que só sabe responder `pontos`, com uma lista feita à mão.

O teste confere o que é **nosso**: a rota existe, não exige login, e devolve JSON no formato certo.

O `stub` vem da biblioteca `minitest/mock`. Nas versões novas do Minitest, ela é uma gem separada, a `minitest-mock`, no grupo de testes do `Gemfile`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
group :test do
  # ...
  gem "minitest-mock"
end
```

### 7.3 Rodando

```bash
bin/rails test
bin/rails test:system
bin/rubocop
bin/brakeman --no-pager
```

---

## Parte 8 — Testando no navegador

1. **Abra a ficha de uma academia** perto de uma UBS ou de uma biblioteca. A página abre na hora, com o pino laranja da academia.
2. **Um instante depois**, os pinos azuis do entorno aparecem, e o mapa se afasta para mostrar todos.
3. **Clique num pino azul**: o balão mostra o nome e o tipo ("Unidade Básica de Saúde"). Nos pinos de saúde, o nome é um link para a ficha oficial do CNES, que abre em outra aba.
4. **Abra o DevTools**, aba **Rede**, filtro **Fetch/XHR**, e recarregue: aparece o pedido `entorno.json`. Clique nele e veja a resposta em **Visualização**.
5. **A capa** continua igual: sem entorno, só as academias.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Trocar, no YAML, o `campo_nome` de uma camada por um campo que não existe | Os pinos daquela camada mostram só o rótulo |
| Mudar o `raio_km` para `0.3` e recarregar a ficha | Menos pontos; o cache não atrapalha, porque o raio faz parte da chave |
| Desligar a internet e abrir a ficha de uma academia nova | A ficha abre normalmente, só com o pino da academia. No terminal do `bin/dev`, aparece o aviso `[CulturaEduca]` |
| Acrescentar ao YAML a camada `culturaeduca:view_rede_agentes_individuais` e rodar `bin/rails test` | O teste de privacidade falha e diz qual camada não é permitida. **Desfaça a mudança depois** |
| Escrever o `raio_km` com vírgula (`0,5`) | O mapa fica sem o entorno, e o terminal mostra `[CulturaEduca] ... NoMethodError`. No YAML, decimal é com ponto |

---

## Parte 9 — Manutenção: segurança e o `ruby-vips`

Durante este capítulo, o CI acusou alertas novos de segurança em quatro gems: **websocket-driver**, **oauth2** (do login com Google), **rack** e **image_processing** (que gera as miniaturas das imagens). Três delas se resolveram com o roteiro de sempre, do capítulo 0320:

```bash
# 📖 JÁ ESTÁ NO PROJETO
bundle update websocket-driver oauth2 rack --conservative
bin/bundler-audit check --update
```

Repare no **`check --update`**: ele baixa a lista de vulnerabilidades mais recente antes de conferir. Sem o `--update`, o `bundler-audit` usa a cópia guardada da última vez, que pode não conhecer os alertas de hoje, e responder "No vulnerabilities found" sem ser verdade.

### 9.1 Uma versão maior

O `image_processing` pedia a **versão 2**, e o `Gemfile` vinha travado na 1:

```ruby
gem "image_processing", "~> 1.2"
```

O **`~>`** quer dizer "esta versão ou mais nova, sem mudar o primeiro número". `~> 1.2` aceita 1.3, 1.14, mas nunca 2.0. Para passar à versão 2, é preciso mudar o `Gemfile`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
gem "image_processing", "~> 2.0"
gem "ruby-vips", "~> 2.3", require: false
```

Uma mudança no primeiro número da versão avisa: **algo pode ter mudado de jeito incompatível**. Aqui, o que mudou foi que o `image_processing` 2 deixou de trazer junto o `ruby-vips`, a gem que conversa com a biblioteca de imagens **libvips**. Cada projeto agora declara a que usa, e por isso ela entrou no `Gemfile`.

### 9.2 O `require: false`

A gem `ruby-vips` é só uma **ponte** do Ruby até a libvips, que é um programa do sistema operacional. Por padrão, o Rails carrega todas as gems do `Gemfile` ao iniciar. Numa máquina **sem a libvips**, como as do CI do GitHub, a ponte não encontra o outro lado, e a aplicação inteira nem sobe.

O **`require: false`** diz ao Bundler: "instale, mas não carregue ao iniciar". Quem carrega a gem é o próprio `image_processing`, na hora de gerar uma miniatura. Assim:

- no servidor e nas máquinas com a libvips, as miniaturas funcionam normalmente;
- no CI e nas máquinas sem a libvips, a aplicação sobe, e os testes rodam.

> Pense num adaptador de tomada que só é tirado da gaveta quando se vai ligar o aparelho. Se ele fosse obrigatório para abrir a porta de casa, uma casa sem aquele tipo de tomada nunca abriria.

No servidor, depois do deploy, confira que as miniaturas continuam sendo geradas: envie uma foto nova para a galeria e veja se ela aparece.

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **WFS** | O serviço de mapas que devolve os **dados** dos pontos, e não uma imagem. |
| **`TYPENAME`** | O nome da camada que se pede ao WFS. |
| **BBOX** | O retângulo da busca: longitude mínima, latitude mínima, longitude máxima, latitude máxima. |
| **Cache** | Guardar uma resposta para reaproveitar, sem pedir de novo. |
| **`Rails.cache.fetch`** | Devolve o que está guardado; se não houver, executa o bloco e guarda o resultado. |
| **Chave do cache** | O "nome do bilhete": tudo o que, se mudar, exige uma resposta nova. |
| **MD5** | Uma "impressão digital" curta de um texto: muda se o texto mudar. |
| **Radiano** | Outra unidade de ângulo: uma volta tem 2π radianos, em vez de 360 graus. |
| **Rota de membro** (`on: :member`) | Uma rota para um único registro: `/academias/2/entorno`. |
| **`async`/`await`** | O jeito do JavaScript de esperar uma resposta sem travar a página. |
| **Origem** | O protocolo mais o servidor de um endereço. Links de outra origem abrem em outra aba. |
| **Dublê** (*stub*) | Um objeto falso que entra no lugar do verdadeiro durante um teste. |
| **`require: false`** | Instala a gem, mas não a carrega ao iniciar a aplicação. |

---

## O que aprendemos

- Um sistema pode usar os dados de outro pela API, sem copiá-los nem cadastrá-los de novo.
- O que muda com frequência e não exige programação vai para um arquivo de configuração, que continua passando pelo PR.
- O cache protege o servidor dos outros, e a chave do cache decide quando a resposta guardada deixa de valer.
- Falhas não vão para o cache, e a página nunca fica refém de um servidor que não é nosso.
- O que vem de fora é tratado como desconhecido: texto sempre como texto, e links só `http` ou `https`.
- A página abre na hora, e o que é lento chega depois.
- Uma regra de privacidade testada não depende da memória de ninguém.
- Um teste não depende de servidores que não são nossos: um dublê ocupa o lugar deles.
- Uma mudança no primeiro número da versão de uma gem pede atenção: algo pode ter mudado de jeito incompatível.

**Próximo capítulo:** [0340 — O mapa em tela cheia](0340-mapa-tela-cheia.md)

---

## Fontes

- [Geoserver — Referência do WFS](https://docs.geoserver.org/stable/en/user/services/wfs/reference.html)
- [RFC 7946 — O formato GeoJSON](https://datatracker.ietf.org/doc/html/rfc7946)
- [Ruby — `Net::HTTP`](https://docs.ruby-lang.org/en/master/Net/HTTP.html)
- [Guia do Rails — Caching with Rails: Low-Level Caching](https://guides.rubyonrails.org/caching_with_rails.html#low-level-caching)
- [Solid Cache](https://github.com/rails/solid_cache)
- [Guia do Rails — Rails Routing: Adding Member Routes](https://guides.rubyonrails.org/routing.html#adding-member-routes)
- [MDN — Usando o Fetch](https://developer.mozilla.org/pt-BR/docs/Web/API/Fetch_API/Using_Fetch)
- [MDN — `async function`](https://developer.mozilla.org/pt-BR/docs/Web/JavaScript/Reference/Statements/async_function)
- [MDN — Origem](https://developer.mozilla.org/pt-BR/docs/Glossary/Origin)
- [Leaflet — `Marker` (`zIndexOffset`)](https://leafletjs.com/reference.html#marker-zindexoffset)
- [minitest-mock](https://github.com/minitest/minitest-mock)
- [image_processing](https://github.com/janko/image_processing)
- [bundler-audit](https://github.com/rubysec/bundler-audit)
