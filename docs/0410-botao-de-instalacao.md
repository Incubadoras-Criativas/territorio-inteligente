# 0410 — O botão de instalação

> **Neste capítulo:** o app instalável do capítulo 0390 ganha um **botão "Instalar o app"**. Um ícone discreto no cabeçalho e um item no menu aparecem **só quando o navegador permite instalar e o app ainda não foi instalado**. No iPhone, onde não há botão possível, o menu ensina o caminho. E um teste de sistema imita o aviso do navegador para conferir tudo isso sem instalar nada.

**Tag deste capítulo:** `cap-0410`

---

## Para ter o código deste capítulo na sua máquina

```bash
cd ~/projetos/territorio-inteligente
git switch main
git pull
bundle install
bin/rails db:migrate
bin/rails test
bin/rails test:system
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
> git switch -c estudo-0410 cap-0410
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
> git branch -D estudo-0410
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

## Parte 1 — Por que um botão

No capítulo 0390, o Território Inteligente virou um app instalável. Mas instalar dependia de a pessoa **saber** que podia, e de achar a opção escondida no menu do navegador, com um nome diferente em cada um: "Instalar app", "Adicionar à tela inicial", um ícone pequeno na barra de endereço. Na prática, quase ninguém acha.

Um botão "Instalar o app" no próprio site resolve isso. Mas um botão que aparece sempre seria pior que nenhum:

- no Firefox, ele não teria o que fazer;
- para quem **já instalou**, ele seria um convite inútil, em toda página;
- dentro do app instalado, seria quase uma piada.

A regra, então: **o botão só aparece quando funciona.** Quando o navegador permite instalar e o app ainda não foi instalado.

| Onde | O que aparece |
| --- | --- |
| Chrome, Edge e outros navegadores baseados no Chromium, com o app ainda não instalado | O ícone no cabeçalho e o item "Instalar o app" no menu |
| Safari do iPhone | No menu, uma dica de como instalar pelo botão Compartilhar |
| Firefox | Nada: o Firefox não avisa o site de que a instalação é possível |
| Dentro do app instalado | Nada |

> É como a placa "Vende-se" numa casa: faz sentido enquanto a casa está à venda. Depois de vendida, a placa só confunde.

---

## Parte 2 — Como o site sabe que pode instalar

### 2.1 O aviso do navegador

O site não consegue perguntar ao navegador "posso ser instalado?". É o navegador que **avisa**, por conta própria, com um evento chamado **`beforeinstallprompt`** ("antes da janela de instalação"). Ele chega quando todas as condições do capítulo 0390 estão cumpridas: HTTPS, manifest, ícones e service worker, e o app ainda não está instalado.

O evento traz um objeto com dois recursos:

| Recurso | O que faz |
| --- | --- |
| **`prompt()`** | Abre a janela de instalação do navegador |
| **`userChoice`** | Uma promessa que responde o que a pessoa escolheu: `"accepted"` ou `"dismissed"` |

Por padrão, o navegador usa o aviso para mostrar a sua própria sugestão de instalação. O site pode **guardar** o aviso, com `preventDefault()`, e usá-lo depois, quando a pessoa tocar no botão.

Esse evento existe só nos navegadores baseados no Chromium. É por isso que, no Firefox, o botão não aparece: não há aviso, e sem aviso o site não tem como abrir a janela de instalação.

### 2.2 E como sabe que já está instalado

Há duas perguntas diferentes:

- **"Estou rodando como app agora?"** Essa o site responde sozinho. No app instalado, a página abre no modo `standalone`, sem a barra do navegador, o mesmo `display` do manifest. O CSS e o JavaScript conseguem perguntar isso com `matchMedia("(display-mode: standalone)")`. No iPhone, a pergunta equivalente é `navigator.standalone`.
- **"O app está instalado, e eu estou no navegador?"** Essa o site não consegue responder diretamente. Mas não precisa: com o app instalado, o navegador **não manda** o `beforeinstallprompt`, e o botão não aparece.

E quando a instalação acontece com o site aberto, o navegador avisa com outro evento, o **`appinstalled`**.

---

## Parte 3 — Guardar o aviso

No fim do `app/javascript/application.js`, depois do registro do service worker:

```js
// 📖 JÁ ESTÁ NO PROJETO
// O navegador avisa quando o app pode ser instalado (e ainda não foi).
// Guardamos o aviso para os botões "Instalar o app" usarem quando a pessoa quiser.
window.addEventListener("beforeinstallprompt", (evento) => {
  evento.preventDefault()
  window.pedidoDeInstalacao = evento
  document.dispatchEvent(new CustomEvent("instalacao:mudou"))
})

window.addEventListener("appinstalled", () => {
  window.pedidoDeInstalacao = null
  document.dispatchEvent(new CustomEvent("instalacao:mudou"))
})
```

**Por que na `window`, e não no controller?** Por causa do Turbo. O navegador manda o aviso **uma vez só**, logo que a página carrega. Depois, o Turbo troca as páginas sem recarregar, e os controllers Stimulus são desconectados e conectados de novo a cada troca. Guardado num controller, o aviso se perderia na primeira navegação. Guardado na `window`, ele sobrevive enquanto a aba estiver aberta.

> No Rails, é a diferença entre uma variável de instância do controller, que vive só durante uma requisição, e a `session`, que atravessa as requisições.

**O `instalacao:mudou`** é um **evento nosso**, inventado para o projeto, com o `CustomEvent`. O nome segue o costume do Stimulus, `assunto:acontecimento`. Ele avisa a todos os interessados que algo mudou: o aviso chegou, ou o app foi instalado. Quem ouvir, se atualiza.

---

## Parte 4 — O controller

Em `app/javascript/controllers/instalar_controller.js`:

```js
// 📖 JÁ ESTÁ NO PROJETO
import { Controller } from "@hotwired/stimulus"

// O app instalável: mostra os botões de instalação só quando o navegador
// permite e o app ainda não foi instalado. No iPhone, mostra como instalar.
export default class extends Controller {
  static targets = [ "botao", "iphone" ]

  connect() {
    this.atualizar = () => this.mostrar()
    document.addEventListener("instalacao:mudou", this.atualizar)
    this.mostrar()
  }

  disconnect() {
    document.removeEventListener("instalacao:mudou", this.atualizar)
  }

  async instalar() {
    const pedido = window.pedidoDeInstalacao
    if (!pedido) return

    pedido.prompt()
    await pedido.userChoice
    window.pedidoDeInstalacao = null // o aviso só pode ser usado uma vez
    document.dispatchEvent(new CustomEvent("instalacao:mudou"))
  }

  mostrar() {
    const jaEhApp = window.matchMedia("(display-mode: standalone)").matches || navigator.standalone === true
    const podeInstalar = !jaEhApp && Boolean(window.pedidoDeInstalacao)
    const iphone = !jaEhApp && /iPhone|iPod/.test(navigator.userAgent)

    this.botaoTargets.forEach((botao) => { botao.hidden = !podeInstalar })
    this.iphoneTargets.forEach((dica) => { dica.hidden = !iphone })
  }
}
```

Por partes:

- **`connect` e `disconnect`.** Ao conectar, o controller passa a ouvir o `instalacao:mudou` e já se ajusta ao estado atual. Ao desconectar, para de ouvir. Sem o `removeEventListener`, cada navegação do Turbo deixaria um ouvinte a mais pendurado no `document`. Por isso a função é guardada em `this.atualizar`: para remover um ouvinte, é preciso passar **a mesma função** que foi adicionada.
- **`instalar`.** Abre a janela do navegador com `prompt()` e espera a resposta. Aceitando ou recusando, o aviso **não pode ser usado de novo**: o navegador só permite um `prompt()` por aviso. Por isso ele é apagado, e os botões somem.
- **`mostrar`.** Calcula as três perguntas e liga ou desliga os targets com o atributo `hidden`.
- **`botaoTargets` e `iphoneTargets`, no plural.** O mesmo controller é usado em dois lugares, e cada um tem só os targets de que precisa. No cabeçalho só há o botão; o `forEach` sobre a lista vazia de dicas simplesmente não faz nada.

### 4.1 Por que a dica do iPhone

No iPhone, nenhum navegador manda o `beforeinstallprompt`: a Apple não oferece esse recurso. Lá, um site não consegue abrir a janela de instalação. O único caminho é o da pessoa: no Safari, **Compartilhar → Adicionar à Tela de Início**. O melhor que o site pode fazer é **ensinar o caminho**, e é isso que a dica faz.

O teste `/iPhone|iPod/` lê o **user agent**, o texto com que o navegador se apresenta. Não é um método perfeito, e a Parte 8 conta o porquê.

---

## Parte 5 — Os dois lugares

### 5.1 O ícone no cabeçalho

Em `app/views/layouts/application.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<header class="topo">
  <%= link_to root_path, class: "marca" do %>
    <%= image_tag "logo-simbolo.png", alt: "", width: 40, height: 40, class: "marca-simbolo" %>
    <span>Território Inteligente</span>
  <% end %>

  <div data-controller="instalar">
    <button type="button" class="botao-instalar" hidden
            data-instalar-target="botao" data-action="instalar#instalar"
            aria-label="Instalar o app" title="Instalar o app">
      <%= icone("download") %>
    </button>
  </div>
</header>
```

- O botão **nasce escondido**, com `hidden`. Quem o mostra é o controller, e só quando pode. Assim, num navegador sem JavaScript, ou antes de o controller conectar, ele nunca aparece à toa.
- O botão é só um ícone, sem texto visível. O **`aria-label`** dá a ele um nome para o leitor de tela, e o **`title`** mostra o nome quando o mouse para em cima.

### 5.2 O item no menu

Na seção "Sobre" do menu:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<h2 class="menu-secao">Sobre</h2>
<ul role="list" class="menu-sobre" data-controller="instalar">
  <li data-instalar-target="botao" hidden>
    <button type="button" class="link-instalar" data-action="instalar#instalar">Instalar o app</button>
  </li>
  <li class="dica" data-instalar-target="iphone" hidden>
    Para instalar no iPhone: no Safari, toque em Compartilhar e depois em "Adicionar à Tela de Início".
  </li>
  <li><%= link_to "Quem somos", quem_somos_path %></li>
  <li><%= link_to "Termos de uso", termos_path %></li>
  <li><%= link_to "Política de privacidade", privacidade_path %></li>
  <li><%= link_to "Código-fonte (AGPL-3.0)", "https://github.com/Incubadoras-Criativas/territorio-inteligente" %></li>
</ul>
```

Aqui, o target é o **`<li>` inteiro**, e não o `<button>`. Quando ele some, o item da lista some junto, sem deixar um espaço vazio entre os vizinhos.

**Um botão, e não um link.** "Instalar o app" não leva a lugar nenhum: ele **faz** uma coisa. Pela regra do HTML, quem leva a outro endereço é o `<a>`, e quem faz uma ação é o `<button>`. O CSS dá ao botão a cara dos links vizinhos, mas, por dentro, ele continua sendo o elemento certo, e o leitor de tela o anuncia como botão.

> No Rails, é a diferença entre o `link_to`, para ir a uma página, e o `button_to`, para fazer uma ação.

### 5.3 Dois controllers, um assunto

Há **duas cópias** do controller na página, uma no cabeçalho e outra no menu. Elas não conversam diretamente: as duas ouvem o mesmo `instalacao:mudou`. Quando a pessoa instala pelo menu, o controller do menu avisa, e o do cabeçalho esconde o ícone. Nenhum precisa saber que o outro existe.

> É como o alto-falante de uma estação: o aviso é dado uma vez, e cada passageiro decide se é com ele.

---

## Parte 6 — O CSS

Em `app/assets/stylesheets/20-navegacao.css`:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
/* O ícone de instalação, à direita do cabeçalho */
.topo {
  justify-content: space-between;
}

.botao-instalar {
  display: grid;
  place-items: center;
  width: 2.75rem;
  height: 2.75rem;
  padding: 0;
  border: 0;
  border-radius: 50%;
  background: none;
  color: var(--cor-amarelo);
  cursor: pointer;
}

/* O item "Instalar o app" do menu, com cara de link, como os vizinhos */
.link-instalar,
.link-instalar:hover {
  padding: var(--espaco-1) 0;
  border: 0;
  border-radius: 0;
  background: none;
  color: var(--cor-link);
  font: inherit;
  text-decoration: underline;
  cursor: pointer;
}

/* Sem esta regra, o display: grid do botão venceria o atributo hidden */
[hidden] {
  display: none !important;
}
```

- **`justify-content: space-between`** empurra a marca para a esquerda e o botão para a direita. O `.topo` já era `flex` desde o capítulo 0400.
- **2.75rem** são uns 44 pixels: o tamanho que um dedo acerta sem esforço.
- **O ícone é amarelo**, como o nome ao lado, para combinar com o cabeçalho.

### 6.1 O `hidden` que não escondia

O atributo `hidden` funciona porque o navegador tem uma regra própria para ele: `display: none`. Mas é uma regra **do navegador**, e qualquer `display` escrito no CSS do site vence. O `.botao-instalar` tem `display: grid`. Sem a última regra, o botão "escondido" apareceria sempre.

O **`!important`** devolve ao `hidden` a palavra final. Esse é um dos raros usos em que o `!important` é a ferramenta certa: a intenção é justamente que **nada** desfaça o `hidden`.

### 6.2 O botão com cara de link

O projeto tem uma regra geral para os botões, com fundo colorido no `:hover`. O botão do menu a herdava e, com o mouse em cima, ganhava um fundo verde que nenhum link vizinho tinha. A regra do `.link-instalar` tira esse fundo e usa a cor dos links, `--cor-link`.

Ela vale também para o **`:hover`**, e por isso vence. O seletor `.link-instalar:hover`, com uma classe e uma pseudo-classe, é mais **específico** que um `button:hover`, com um elemento e uma pseudo-classe. É a especificidade, vista no capítulo 0400, decidindo de novo.

---

## Parte 7 — O teste

O teste não consegue instalar nada de verdade: não há como responder à janela de instalação do navegador. Mas consegue **imitar o aviso**, e conferir que o botão aparece e some na hora certa.

Em `test/system/instalacao_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
require "application_system_test_case"

class InstalacaoTest < ApplicationSystemTestCase
  test "o botão de instalação só aparece quando o navegador permite" do
    visit root_path

    # O Chrome do teste às vezes manda um aviso de verdade; começamos do zero
    page.execute_script(<<~JS)
      window.pedidoDeInstalacao = null
      document.dispatchEvent(new CustomEvent("instalacao:mudou"))
    JS
    assert_no_selector "button[aria-label='Instalar o app']"

    # Imita o aviso que o Chrome manda quando o app pode ser instalado
    page.execute_script(<<~JS)
      const aviso = new Event("beforeinstallprompt")
      aviso.prompt = () => {}
      aviso.userChoice = Promise.resolve({ outcome: "dismissed" })
      window.dispatchEvent(aviso)
    JS
    assert_selector "button[aria-label='Instalar o app']"

    find("button[aria-label='Instalar o app']").click
    assert_no_selector "button[aria-label='Instalar o app']"
  end
end
```

- O **`execute_script`** roda um JavaScript dentro do navegador do teste.
- O **aviso falso** é um evento comum com o nome `beforeinstallprompt`, mais um `prompt` que não faz nada e um `userChoice` que responde "recusado". É um **dublê**, como o do Geoserver nos testes do entorno, só que do lado do navegador.
- O teste confere os três momentos: **sem aviso**, nada de botão; **com aviso**, o botão aparece; **depois da resposta**, ele some.
- O **`assert_no_selector`** só conta elementos **visíveis**. Sem a regra do `[hidden]`, ele veria o botão "escondido", e o teste falharia logo no começo.

### 7.1 O Chrome que avisava de verdade

O primeiro bloco do teste, que apaga o aviso antes de tudo, tem uma história. O servidor do teste roda em `127.0.0.1`, que, como o `localhost`, é aceito sem HTTPS. O app tem manifest, ícones e service worker. Para o Chrome do teste, ele é um app instalável **de verdade**, e às vezes o aviso real chega antes de o teste olhar. Aí o botão já está na tela, e a primeira verificação falha.

A solução foi o teste **preparar o próprio estado**, em vez de supor qual seria. É a mesma ideia das fixtures do Rails: o teste não depende do que encontrou no banco, nem do humor do navegador.

### 7.2 Rodar o teste

```bash
bin/rails test test/system/instalacao_test.rb
bin/rails test:system
```

---

## Parte 8 — O que ainda pode melhorar

- **O iPad não ganha a dica.** Desde 2019, o Safari do iPad se apresenta como se fosse um Mac, e o teste `/iPhone|iPod/` não o reconhece. Para pegá-lo, seria preciso combinar o user agent com outros sinais, como a tela de toque. Fica como melhoria.
- **O Firefox não ganha nada.** No Firefox do celular, a pessoa instala pelo menu do próprio navegador, quando ele oferece essa opção. Uma dica, como a do iPhone, poderia ensinar o caminho.
- **Ler o user agent é frágil.** Os navegadores mudam o texto com que se apresentam. Quando der para perguntar ao navegador se ele **tem** o recurso, como o `"serviceWorker" in navigator` do capítulo 0390, é melhor que adivinhar **quem** ele é. Para a dica do iPhone, infelizmente, não há essa pergunta.

---

## Parte 9 — Testando no navegador

No `localhost`, pelo Chrome ou pelo Chromium:

1. Se o app estiver instalado, **desinstale**, e recarregue a página.
2. Em alguns segundos, o ícone de download aparece à direita do cabeçalho, e o item "Instalar o app" aparece no menu, na seção "Sobre".
3. Toque num dos dois: abre a janela de instalação. Recuse.
4. Os dois somem: o aviso foi usado. Recarregue a página, e eles voltam.
5. Agora instale. Abra o app instalado: nem o ícone nem o item aparecem.

No Firefox, nada aparece, como esperado.

Para ver a dica do iPhone sem um iPhone: no DevTools, ligue o **modo de dispositivo** (Ctrl+Shift+M), escolha um iPhone na lista, e recarregue. A dica aparece no menu. O DevTools troca o user agent, e o teste `/iPhone|iPod/` se deixa enganar.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Apagar a regra `[hidden]` do CSS | O ícone aparece sempre, mesmo no Firefox, e o teste de sistema falha. **Desfaça depois** |
| Tirar o `evento.preventDefault()` do `application.js` | O Chrome pode mostrar a sua própria sugestão de instalação, além do nosso botão. **Desfaça depois** |
| Guardar o aviso numa variável do controller, em vez da `window`, e navegar para outra página | O botão some depois da primeira navegação: o Turbo desconectou o controller, e o aviso se perdeu. **Desfaça depois** |
| Tirar o `removeEventListener` do `disconnect`, pôr um `console.log` no `mostrar` e navegar entre páginas | A cada navegação, o `console.log` aparece mais vezes: ouvintes acumulados. **Desfaça depois** |
| No console do navegador, rodar `document.dispatchEvent(new CustomEvent("instalacao:mudou"))` | Nada muda: o evento só pede que os botões se atualizem, e o estado é o mesmo |

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **`beforeinstallprompt`** | O aviso do navegador de que o app pode ser instalado. Só nos navegadores baseados no Chromium. |
| **`prompt()`** | Abre a janela de instalação. Só pode ser chamado uma vez por aviso. |
| **`userChoice`** | A resposta da pessoa à janela de instalação: aceitou ou recusou. |
| **`appinstalled`** | O aviso do navegador de que o app acabou de ser instalado. |
| **`CustomEvent`** | Um evento inventado pelo próprio site, para avisar partes do código umas às outras. |
| **`display-mode`** | A pergunta do CSS e do JavaScript sobre como a página está aberta, por exemplo, como app (`standalone`). |
| **Atributo `hidden`** | Esconde um elemento, desde que nenhum `display` do CSS o desfaça. |
| **`!important`** | Faz uma declaração do CSS vencer as outras, qualquer que seja a especificidade. |
| **`aria-label`** | Um nome para o leitor de tela, quando o elemento não tem texto visível. |
| **User agent** | O texto com que o navegador se apresenta ao site. |
| **Dublê** | Um objeto falso que imita o verdadeiro durante um teste. |

---

## O que aprendemos

- Um botão que nem sempre funciona deve aparecer só quando funciona.
- O site não pergunta ao navegador se pode ser instalado: o navegador avisa, e o site guarda o aviso.
- Com o Turbo, o que precisa durar entre as páginas não pode morar num controller.
- Um evento próprio deixa partes da página se atualizarem juntas, sem se conhecerem.
- O que leva a outro lugar é link; o que faz uma ação é botão, mesmo com cara de link.
- O atributo `hidden` perde para qualquer `display` do CSS, a não ser que alguém o proteja.
- Um teste prepara o próprio estado, em vez de supor qual seria.
- Quando não há botão possível, como no iPhone, ensinar o caminho ainda ajuda.

**Próximo capítulo:** em breve.

---

## Fontes

- [MDN — Tornar PWAs instaláveis](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Guides/Making_PWAs_installable)
- [MDN — Evento `beforeinstallprompt`](https://developer.mozilla.org/en-US/docs/Web/API/Window/beforeinstallprompt_event)
- [MDN — Evento `appinstalled`](https://developer.mozilla.org/en-US/docs/Web/API/Window/appinstalled_event)
- [MDN — `display-mode`](https://developer.mozilla.org/pt-BR/docs/Web/CSS/@media/display-mode)
- [MDN — `CustomEvent`](https://developer.mozilla.org/pt-BR/docs/Web/API/CustomEvent)
- [MDN — Atributo `hidden`](https://developer.mozilla.org/pt-BR/docs/Web/HTML/Global_attributes/hidden)
- [web.dev — Como oferecer a sua própria experiência de instalação](https://web.dev/learn/pwa/installation-prompt)
- [Stimulus — Lifecycle callbacks](https://stimulus.hotwired.dev/reference/lifecycle-callbacks)
- [Capybara — `execute_script`](https://rubydoc.info/github/teamcapybara/capybara/master/Capybara/Session#execute_script-instance_method)
