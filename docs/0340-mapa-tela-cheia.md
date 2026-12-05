# 0340 — O mapa em tela cheia

> **Neste capítulo:** dois acertos em **todos os mapas** do projeto. Ao afastar o zoom, os continentes **não se repetem mais** para os lados, e o mapa não deixa arrastar para fora do mundo. E os mapas da ficha e da capa ganham um **botão de tela cheia**, que funciona no computador, no Android e até no iPhone, onde a tela cheia do navegador não existe. As duas mudanças moram no `mapas.js`, o módulo que todos os mapas compartilham. De brinde, sai do `routes.rb` uma linha repetida.

**Tag deste capítulo:** `cap-0340`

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

Este capítulo não tem migrations nem gems novas: o `bundle install` e o `db:migrate` não vão fazer nada.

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
> git switch -c estudo-0340 cap-0340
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
> git branch -D estudo-0340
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

## Parte 1 — Dois incômodos

Quem usava os mapas encontrava dois problemas:

1. **Ao afastar muito o zoom, o mundo se repetia** para os lados: duas Américas, duas Áfricas. E dava para arrastar o mapa até um vazio cinza.
2. **No celular, o mapa da ficha é pequeno.** Para ver as ruas em volta da academia e os equipamentos do entorno, faltava espaço, e não havia como ampliar sem sair da página.

| Regra | Como fica no código |
| --- | --- |
| O mundo aparece **uma vez só** | `noWrap: true` na camada de fundo |
| Não dá para afastar até o mundo ficar menor que o mapa | `minZoom: 3` |
| Não dá para arrastar para fora do mundo | `maxBounds` com `maxBoundsViscosity` |
| Os mapas da ficha e da capa têm **tela cheia** | Um controle novo do Leaflet, no canto do mapa |
| A tela cheia funciona **também no iPhone** | Uma classe CSS, quando o navegador não oferece a tela cheia |
| Valem para **todos os mapas** | Tudo no `mapas.js`, o módulo compartilhado |

---

## Parte 2 — Uma linha a menos no `routes.rb`

O `config/routes.rb` tinha duas linhas para a galeria:

```ruby
  resources :imagens, only: %i[index create destroy], path: "galeria"

  resources :imagens, only: %i[index show create destroy], path: "galeria"
```

A segunda já tinha tudo o que a primeira tinha, e mais o `show`. Quando duas rotas respondem ao mesmo endereço, o Rails usa **a primeira que encontrar**, e as outras ficam esquecidas lá embaixo. Aqui não havia erro, porque as duas levavam ao mesmo lugar, mas uma linha repetida confunde quem lê. Ficou só a segunda:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  resources :imagens, only: %i[index show create destroy], path: "galeria"
```

Essa mudança foi num **commit à parte**, com a sua própria mensagem. É outro assunto: se um dia precisar ser desfeita, ela sai sozinha, sem levar o mapa junto.

> Para conferir as rotas de um projeto, rode `bin/rails routes -g galeria`. O `-g` filtra pelo texto, como o `grep`.

---

## Parte 3 — O mundo uma vez só

No `app/javascript/mapas.js`, duas mudanças.

### 3.1 As opções de todo mapa

```js
// 📖 JÁ ESTÁ NO PROJETO
// O mundo uma vez só: sem repetir os continentes para os lados, e sem arrastar para fora dele
const LIMITES_DO_MUNDO = [ [ -85, -180 ], [ 85, 180 ] ]

export function opcoesDoMapa(extras = {}) {
  return {
    minZoom: 3,
    maxBounds: LIMITES_DO_MUNDO,
    maxBoundsViscosity: 1.0,
    ...extras
  }
}
```

- **`minZoom: 3`**: no zoom 0, o mundo inteiro cabe em 256 pixels; a cada nível, dobra. No zoom 3, ele tem 2.048 pixels, mais largo que qualquer mapa do projeto, e o vazio cinza não aparece mais.
- **`maxBounds`**: os limites do mundo. **Por que 85, e não 90?** O mapa do OpenStreetMap usa uma projeção (a de Mercator) que estica as regiões perto dos polos, cada vez mais, até o infinito. Por isso, os mapas da web cortam o mundo em cerca de 85 graus de latitude.
- **`maxBoundsViscosity: 1.0`**: quão firme é a parede dos limites. Com 1.0, o mapa simplesmente para. Com valores menores, ele deixa "esticar" um pouco para fora e volta, como um elástico.
- **`...extras`**: os três pontos **espalham** as opções extras dentro do objeto. Cada mapa pode acrescentar as suas, ou mudar uma das comuns.

> É o mesmo princípio de um `default_scope` com `merge`, ou de um método com argumentos padrão: o comum fica num lugar só, e cada caso acrescenta o que é seu.

### 3.2 A camada de fundo

```js
// 📖 JÁ ESTÁ NO PROJETO
export function camadaDeFundo() {
  return L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
    maxZoom: 19,
    noWrap: true,
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
  })
}
```

O **`noWrap: true`** faz a camada de fundo parar de repetir as telhas do mundo para os lados.

### 3.3 Os três mapas usam as opções comuns

No `mapa_controller.js`, que desenha os mapas da ficha e da capa:

```js
// 📖 JÁ ESTÁ NO PROJETO
    this.mapa = L.map(area, opcoesDoMapa({ scrollWheelZoom: false, dragging: !L.Browser.mobile }))
```

E no `localizacao_controller.js`, o mapa do formulário de cadastro:

```js
// 📖 JÁ ESTÁ NO PROJETO
    this.mapa = L.map(this.mapaTarget, opcoesDoMapa()).setView(ponto || this.centroValue, ponto ? 17 : 13)
```

Os dois `import` ganharam o `opcoesDoMapa`. Um mapa que vier a ser criado no futuro, se usar o `opcoesDoMapa`, já nasce sem os continentes repetidos.

---

## Parte 4 — O botão de tela cheia

### 4.1 Um controle do Leaflet

Os botões **+** e **−** do mapa são **controles** do Leaflet: elementos que ficam num canto do mapa, por cima dele. Dá para criar controles próprios, com o `L.Control.extend`. No `mapas.js`:

```js
// 📖 JÁ ESTÁ NO PROJETO
// Ícones "maximize" e "minimize" do Lucide (licença ISC)
const ICONE_ABRIR = '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 3H5a2 2 0 0 0-2 2v3"/><path d="M21 8V5a2 2 0 0 0-2-2h-3"/><path d="M3 16v3a2 2 0 0 0 2 2h3"/><path d="M16 21h3a2 2 0 0 0 2-2v-3"/></svg>'
const ICONE_FECHAR = '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 3v3a2 2 0 0 1-2 2H3"/><path d="M21 8h-3a2 2 0 0 1-2-2V3"/><path d="M3 16h3a2 2 0 0 1 2 2v3"/><path d="M16 21v-3a2 2 0 0 1 2-2h3"/></svg>'

// Botão de tela cheia, no canto do mapa.
// Usa a tela cheia do navegador; onde ela não existe (iPhone), o mapa cobre a tela com CSS.
export function controleTelaCheia({ aoAbrir = () => {} } = {}) {
  const Controle = L.Control.extend({
    options: { position: "topright" },

    onAdd(mapa) {
      this.mapa = mapa
      this.area = mapa.getContainer()

      this.botao = L.DomUtil.create("button", "mapa-tela-cheia leaflet-bar")
      this.botao.type = "button"
      L.DomEvent.disableClickPropagation(this.botao)
      L.DomEvent.on(this.botao, "click", () => this.alternar())

      this.aoMudar = () => this.atualizar()
      this.aoTeclar = (evento) => { if (evento.key === "Escape" && this.expandido()) this.alternar() }
      this.area.addEventListener("fullscreenchange", this.aoMudar)
      document.addEventListener("keydown", this.aoTeclar)

      this.atualizar()
      return this.botao
    },

    onRemove() {
      this.area.removeEventListener("fullscreenchange", this.aoMudar)
      document.removeEventListener("keydown", this.aoTeclar)
    },

    expandido() {
      return document.fullscreenElement === this.area || this.area.classList.contains("mapa-expandido")
    },

    alternar() {
      if (document.fullscreenElement === this.area) {
        document.exitFullscreen()
      } else if (this.area.classList.contains("mapa-expandido")) {
        this.area.classList.remove("mapa-expandido")
        this.atualizar()
      } else if (this.area.requestFullscreen) {
        this.area.requestFullscreen().catch(() => this.expandirComCss())
      } else {
        this.expandirComCss()
      }
    },

    expandirComCss() {
      this.area.classList.add("mapa-expandido")
      this.atualizar()
    },

    // O mapa mudou de tamanho: o Leaflet precisa recalcular, e o botão troca de ícone e de nome
    atualizar() {
      const expandido = this.expandido()
      this.botao.innerHTML = expandido ? ICONE_FECHAR : ICONE_ABRIR
      this.botao.title = expandido ? "Sair da tela cheia" : "Tela cheia"
      this.botao.setAttribute("aria-label", expandido ? "Sair da tela cheia" : "Mostrar o mapa em tela cheia")
      this.mapa.invalidateSize()
      if (expandido) aoAbrir()
    }
  })

  return new Controle()
}
```

O ciclo de vida de um controle tem dois momentos:

- **`onAdd(mapa)`**: o Leaflet chama quando o controle entra no mapa. Devolve o elemento HTML que vai aparecer no canto.
- **`onRemove()`**: o Leaflet chama quando o mapa é removido, ao sair da página. É a hora de desligar tudo o que foi ligado no `onAdd`.

> É como o `connect` e o `disconnect` de um controller Stimulus: o que se liga na chegada se desliga na saída.

### 4.2 Duas telas cheias

| Caminho | Quando | Como |
| --- | --- | --- |
| **Tela cheia do navegador** | Computador e Android | `requestFullscreen()`: o mapa ocupa a tela inteira, sem a barra do navegador |
| **Tela cheia de CSS** | iPhone, ou quando o navegador recusa | A classe `mapa-expandido`: o mapa cobre a página |

No iPhone, o Safari só oferece a tela cheia do navegador para **vídeos**. Para não deixar ninguém de fora, o controle testa se o recurso existe (`if (this.area.requestFullscreen)`) e, se não existir, usa o caminho do CSS.

O **`.catch(...)`** cuida de outro caso: o `requestFullscreen` devolve uma **promessa**, e alguns navegadores a **recusam** (por configuração, ou dentro de um aplicativo). Recusada, o controle também usa o caminho do CSS. Pense num plano B: se a porta da frente estiver trancada, entra-se pela dos fundos.

### 4.3 Detalhes que fazem diferença

- **`invalidateSize()`**: o Leaflet mede o tamanho do mapa quando ele nasce, e desenha as telhas para aquele tamanho. Se o mapa cresce e ninguém avisa, ele continua desenhando no tamanho antigo, e o resto da tela fica cinza. O `invalidateSize` diz: *"meça de novo"*.
- **`fullscreenchange`**: a pessoa pode sair da tela cheia do navegador **sem** usar o nosso botão (com o Esc, ou o gesto de voltar no Android). Esse evento avisa o controle, que troca o ícone e remede o mapa.
- **A tecla Esc** também fecha a tela cheia de CSS, para os dois caminhos se comportarem igual.
- **`disableClickPropagation`**: sem isso, o clique no botão "atravessaria" e chegaria ao mapa embaixo dele.
- **O nome muda com o estado**: "Mostrar o mapa em tela cheia" ou "Sair da tela cheia". Quem usa leitor de tela sabe o que o botão vai fazer **agora**. Como o botão só tem um ícone, sem texto visível, o `aria-label` é o nome dele.
- **`aoAbrir`**: ao entrar em tela cheia, a pessoa quer mexer no mapa. O controle chama a função que receber, e o `mapa_controller` passa o seu `liberar`, que liga o arrastar e a roda do mouse.

### 4.4 O controle no mapa

No `connect` do `mapa_controller.js`, logo depois da camada de fundo:

```js
// 📖 JÁ ESTÁ NO PROJETO
    controleTelaCheia({ aoAbrir: () => this.liberar() }).addTo(this.mapa)
```

E o `import`:

```js
// 📖 JÁ ESTÁ NO PROJETO
import { camadaDeFundo, controleTelaCheia, opcoesDoMapa, pino } from "mapas"
```

Assim, o botão aparece nos mapas da **ficha** e da **capa**. O mapa do formulário de cadastro não tem o botão, porque ali a pessoa está escolhendo um ponto, e não explorando o bairro.

---

## Parte 5 — O CSS

No `05-leaflet.css`:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
/* O botão de tela cheia, no canto do mapa, no estilo dos botões + e − do Leaflet */
.mapa-tela-cheia {
  display: grid;
  place-items: center;
  width: 34px;
  height: 34px;
  padding: 0;
  background: white;
  color: #333;
  cursor: pointer;
}

/* Tela cheia do navegador: sem moldura */
.leaflet-container:fullscreen {
  border: 0;
  border-radius: 0;
}

/* Onde não há tela cheia do navegador (iPhone), o mapa cobre a tela.
   O !important vence o "position: relative" que o próprio Leaflet põe no elemento. */
.leaflet-container.mapa-expandido {
  position: fixed !important;
  inset: 0;
  z-index: 2000;
  width: 100vw;
  height: 100dvh;
  border: 0;
  border-radius: 0;
}
```

- **`leaflet-bar`**, a classe que o botão também recebe, é a mesma dos botões **+** e **−**. O botão novo herda a borda e a sombra deles, e parece parte do mapa.
- **`:fullscreen`** é uma pseudo-classe: vale só enquanto o elemento está em tela cheia, como o `:hover` vale só enquanto o mouse está em cima.
- **`!important`**: o Leaflet escreve `position: relative` **direto no elemento**, no atributo `style`. Um estilo escrito no elemento vence qualquer regra de arquivo CSS, a menos que a regra use `!important`. É um dos poucos casos em que o `!important` é a ferramenta certa, e o comentário explica o porquê para quem vier depois.
- **`inset: 0`** é o atalho para `top: 0; right: 0; bottom: 0; left: 0`.
- **`100dvh`**: a altura da tela **visível**. No celular, a barra de endereço do navegador aparece e some, e o `100vh` comum não desconta isso: o pé do mapa ficaria escondido atrás dela. O `d` é de *dinâmico*.

---

## Parte 6 — O teste

No `test/system/academias_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "o mapa da ficha tem o botão de tela cheia" do
    visit academia_path(academias(:publicada))

    assert_selector ".mapa-ficha.leaflet-container"
    assert_selector "button[aria-label='Mostrar o mapa em tela cheia']"
  end
```

O teste procura o botão pelo **`aria-label`**, o nome que o leitor de tela anuncia. Por que não `assert_button "Mostrar o mapa em tela cheia"`? O `assert_button` do Capybara procura pelo texto visível, pelo `id`, pelo `name`, pelo `value` ou pelo `title`, mas **não** pelo `aria-label`. Como o botão só tem um ícone, o `assert_button` não o encontraria.

Clicar e entrar em tela cheia não dá para testar de forma confiável no Chrome sem tela que roda os testes. Essa parte fica para o teste à mão.

> 📸 Quando um teste de sistema falha, a saída mostra uma linha `[Screenshot Image]` com o caminho de uma imagem em `tmp/screenshots/`. É uma **foto da tela** no momento exato da falha. Abra-a: muitas vezes, ela mostra o problema na hora.

```bash
bin/rails test
bin/rails test:system
bin/rubocop
bin/brakeman --no-pager
```

---

## Parte 7 — Testando no navegador

1. **Afaste o zoom ao máximo** na ficha de uma academia, na capa e no formulário de cadastro. O mundo aparece **uma vez só**, e o mapa não deixa arrastar para fora dele.
2. **No computador**, clique no botão de tela cheia: o mapa ocupa o monitor. O botão e a tecla **Esc** saem.
3. **No Android**, o mesmo. O gesto de voltar também sai.
4. **No iPhone**, o mapa cobre a página, e o botão volta.
5. Em tela cheia, **os pinos e os balões** continuam funcionando, inclusive os do entorno.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Entrar em tela cheia e sair com o **Esc** | O botão volta ao ícone de "abrir", e o mapa volta ao tamanho da página, sem faixas cinzas |
| No DevTools, ativar o modo celular (Ctrl+Shift+M), escolher um iPhone e testar | O mapa entra em tela cheia do navegador, porque é o Chrome por baixo. O caminho do CSS só aparece num iPhone de verdade |
| Entrar em tela cheia, sair da página pelo menu e voltar | Tudo normal: o `onRemove` desligou os ouvintes do teclado |
| Arrastar o mapa com força para a Antártida | Ele para no limite do mundo |

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **`noWrap`** | Opção da camada de fundo que impede o mundo de se repetir para os lados. |
| **`maxBounds`** | Os limites até onde o mapa pode ser arrastado. |
| **Projeção de Mercator** | O jeito de "desenrolar" a Terra num plano usado pelos mapas da web. Estica as regiões perto dos polos. |
| **Controle** (Leaflet) | Um elemento num canto do mapa, como os botões + e −. |
| **`onAdd` / `onRemove`** | O que um controle faz ao entrar e ao sair do mapa. |
| **Tela cheia** (*Fullscreen API*) | O recurso do navegador que faz um elemento ocupar a tela inteira. |
| **Promessa** (*Promise*) | Um valor que chega no futuro, e que pode ser cumprido ou recusado. |
| **`invalidateSize`** | Avisa o Leaflet que o mapa mudou de tamanho. |
| **`:fullscreen`** | Pseudo-classe CSS que vale enquanto o elemento está em tela cheia. |
| **`dvh`** | Porcentagem da altura **visível** da tela, descontando as barras do navegador. |
| **Espalhar** (`...`) | Copiar as propriedades de um objeto para dentro de outro. |

---

## O que aprendemos

- O que todos os mapas usam mora num módulo só: um acerto ali vale para todos.
- Um recurso que não existe em todo lugar precisa de um plano B, para não deixar ninguém de fora.
- O que se liga na chegada se desliga na saída.
- Quando um elemento muda de tamanho, quem o desenhou precisa ser avisado.
- Um botão só com ícone precisa de um nome para quem não o vê, e o nome acompanha o estado.
- O `!important` é a ferramenta certa quando é preciso vencer um estilo escrito direto no elemento, e o comentário explica o porquê.
- Cada assunto no seu commit: o que precisa ser desfeito sai sozinho.

**Próximo capítulo:** [0350 — O entorno mais perto e mais claro](0350-entorno-por-perto.md)

---

## Fontes

- [Leaflet — `TileLayer` (`noWrap`)](https://leafletjs.com/reference.html#tilelayer-nowrap)
- [Leaflet — opções do `Map` (`minZoom`, `maxBounds`, `maxBoundsViscosity`)](https://leafletjs.com/reference.html#map-option)
- [Leaflet — `Control`](https://leafletjs.com/reference.html#control)
- [Leaflet — `invalidateSize`](https://leafletjs.com/reference.html#map-invalidatesize)
- [MDN — Fullscreen API](https://developer.mozilla.org/pt-BR/docs/Web/API/Fullscreen_API)
- [MDN — `:fullscreen`](https://developer.mozilla.org/pt-BR/docs/Web/CSS/:fullscreen)
- [MDN — Unidades de viewport (`dvh`)](https://developer.mozilla.org/en-US/docs/Web/CSS/length#relative_length_units_based_on_viewport)
- [MDN — Sintaxe de espalhamento (`...`)](https://developer.mozilla.org/pt-BR/docs/Web/JavaScript/Reference/Operators/Spread_syntax)
- [Lucide — ícones](https://lucide.dev/)
- [Capybara — `aria-label` e `enable_aria_label`](https://rubydoc.info/github/teamcapybara/capybara/master/Capybara#configure-class_method)
