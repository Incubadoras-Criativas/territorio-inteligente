# 0400 — A identidade do projeto

> **Neste capítulo:** o Território Inteligente passa a mostrar **quem ele é e quem o apoia**. O cabeçalho ganha a logo do produto, ao lado do nome. Todas as páginas ganham um rodapé com o projeto Incubadoras Criativas e a régua de parceiros e apoiadores, dividida em grupos para ficar legível no celular e cumprir o manual de uso da marca do Governo Federal. No caminho, uma atualização de segurança e uma mudança na máquina do CI.

**Tag deste capítulo:** `cap-0400`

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

Este capítulo não tem migrations. O `bundle install` traz a atualização de segurança da Parte 7.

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
> git switch -c estudo-0400 cap-0400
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
> git branch -D estudo-0400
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

## Parte 1 — Quem faz e quem apoia

Um projeto social vive de parcerias. As instituições que realizam, apoiam e financiam o Incubadoras Criativas precisam aparecer no que ele produz: é assim que elas mostram onde investiram, e que o projeto mostra a quem deve a sua existência. Por isso, a coordenação pediu a **identidade do projeto em todos os cabeçalhos e rodapés** do Território Inteligente.

O desafio é atender ao pedido **sem prejudicar quem usa o site**. O Território Inteligente foi pensado para o celular, onde cada centímetro da tela conta: o mapa, a lista de academias e a barra de navegação já disputam o espaço. As decisões:

| Pedido | Como foi atendido | Por quê |
| --- | --- | --- |
| A logo do produto no topo, com o título ao lado | O **símbolo** da logo no cabeçalho, com o nome em texto | Texto desenhado numa imagem fica ilegível em tamanho pequeno, e o leitor de tela não o lê |
| A identidade e a régua em todas as páginas | Um **rodapé** em todas as páginas, no fim do conteúdo | Fica visível em todas as páginas sem ocupar espaço fixo na tela |
| A régua abaixo do menu | O mesmo rodapé no fim do **menu completo** | O menu é onde fica o "Sobre" do projeto |
| O projeto na régua | "Um projeto Incubadoras Criativas", com a logo, antes da régua | O projeto vem antes dos parceiros |
| A régua legível | A régua dividida em **grupos** | Ver a Parte 4 |

> Num livro, os apoiadores aparecem na folha de rosto e na contracapa, e não no canto de cada página. Estão no livro todo, sem atrapalhar a leitura.

---

## Parte 2 — A logo no cabeçalho

### 2.1 Só o símbolo

A logo do Território Inteligente tem duas partes: o **símbolo** (a pessoa no aparelho, dentro do arco) e o **nome** escrito ao lado. No cabeçalho, entra só o símbolo, como imagem. O nome continua sendo **texto**:

- texto desenhado numa imagem fica borrado em tamanho pequeno;
- o leitor de tela lê o texto, mas não lê a imagem;
- o texto usa a fonte e a cor do próprio site.

O símbolo foi recortado da logo, com o **fundo transparente**, e salvo em `app/assets/images/logo-simbolo.png`. Como a logo foi desenhada sobre um verde quase igual ao do cabeçalho, ele encaixa sem moldura.

### 2.2 O código

Em `app/views/layouts/application.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<header class="topo">
  <%= link_to root_path, class: "marca" do %>
    <%= image_tag "logo-simbolo.png", alt: "", width: 40, height: 40, class: "marca-simbolo" %>
    <span>Território Inteligente</span>
  <% end %>
</header>
```

- O **`link_to` com bloco** (`do ... end`) permite pôr mais de um elemento dentro do link: a imagem e o texto. Tocar em qualquer um dos dois leva à página inicial.
- O **`alt: ""`** é de propósito: o nome já está escrito ao lado. Com um `alt` preenchido, o leitor de tela leria "Território Inteligente" duas vezes.
- **`width` e `height`** reservam o espaço da imagem antes de ela carregar. Sem eles, o cabeçalho "pularia" quando a imagem chegasse.

### 2.3 A linha de base

No `app/assets/stylesheets/20-navegacao.css`:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
.topo {
  display: flex;
  align-items: center;
  background: var(--cor-roxo);
  padding: 0.4em var(--espaco-2); /* em cima e embaixo; dos lados */
}

.marca {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
}

.marca-simbolo {
  width: 2.5rem;
  height: 2.5rem;
}
```

O **`display: flex`** no `.topo` resolve um problema clássico. Sem ele, o `.marca` é um elemento **em linha**, como uma palavra num texto. E elementos em linha se apoiam na **linha de base** do texto, a linha imaginária onde as letras "sentam". Embaixo dela, o navegador reserva o espaço das letras que descem, como o "g" e o "p". Esse espaço sobrava embaixo da logo, e o cabeçalho parecia desalinhado, com mais espaço embaixo que em cima.

> Pense num caderno pautado: as letras sentam na linha, e o espaço embaixo dela fica reservado para as "pernas" do g e do p, mesmo quando nenhuma letra precisa dele.

Com o `.topo` como flex, o `align-items: center` centraliza o conteúdo pela altura, sem pensar em linha de base.

O **`padding`** de cima e de baixo diminuiu de 1em para 0.4em: a logo ocupa o espaço que sobrou, e o cabeçalho fica da mesma altura de antes.

---

## Parte 3 — O rodapé de apoio

### 3.1 Um partial

Em `app/views/layouts/_apoio.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<footer class="apoio">
  <p class="apoio-projeto">
    <%= image_tag "incubadoras-criativas.png", alt: "", width: 56, height: 56 %>
    <span>Um projeto <strong>Incubadoras Criativas – Hackeando pela Saúde</strong></span>
  </p>
  <div class="regua">
    <div class="regua-grupos">
      <%= image_tag "regua-parceria.png", loading: "lazy",
            alt: "Parceria: Casa Akotirene e Administração Regional do Guará, Gerência de Cultura." %>
      <%= image_tag "regua-realizacao.png", loading: "lazy", alt: "Realização: Instituto Candeeiro." %>
      <%= image_tag "regua-apoio.png", loading: "lazy", alt: "Apoio: Fiocruz, SUS e Ministério da Saúde." %>
      <%= image_tag "regua-governo.png", loading: "lazy", class: "regua-governo", alt: "Governo do Brasil." %>
    </div>
  </div>
</footer>
```

- **`<footer>`**: o elemento do HTML para o rodapé. Quem usa leitor de tela pode pular direto para ele, ou pular por cima dele.
- **Cada grupo tem o seu `alt`**, com o papel de cada instituição. Para quem não vê as imagens, a régua continua dizendo quem é parceiro, quem realiza e quem apoia.
- **`loading: "lazy"`**: o rodapé fica no fim da página, e as imagens só são baixadas quando a pessoa chega perto dele.

### 3.2 Em todas as páginas

No `application.html.erb`, logo depois do `yield`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
    <%= yield %>
    <%= render "layouts/apoio" %>
```

O **`yield`** é o lugar onde entra o conteúdo de cada página. O que vem depois dele, no layout, aparece no fim de **todas** as páginas. É um só lugar para mudar, e o rodapé muda no site inteiro.

### 3.3 E no menu

A coordenação pediu também a régua **"abaixo do menu"**. O menu completo, aquele que sobe do rodapé quando se toca em **☰ Menu**, ganhou o mesmo partial, no fim do `<nav>`, depois do botão "Sair":

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
        <% if user_signed_in? %>
          <%= button_to "Sair", destroy_user_session_path, method: :delete %>
        <% end %>
        <%= render "layouts/apoio" %>
      </nav>
```

O menu é o lugar onde ficam o "Quem somos", os termos e a política: é ali que quem quer saber **sobre** o projeto procura. A régua fica junto, sem tirar espaço de nenhuma outra tela.

É aqui que o partial mostra o seu valor: o **mesmo** arquivo aparece em dois lugares. Quando as logos oficiais chegarem, a troca vale para o rodapé e para o menu de uma vez.

### 3.4 Dentro do fluxo

O rodapé fica dentro do fluxo da página, e não fixo na tela: quem está usando o mapa não perde espaço, e quem rola até o fim encontra o rodapé. A regra que já existia, o `padding-bottom` do `body`, garante que a barra de navegação de baixo não o cubra.

A página "Quem somos", que tinha a régua no meio do texto, deixou de tê-la: o rodapé já aparece nela também. Duas réguas na mesma página seriam uma repetição.

### 3.5 O CSS do rodapé

```css
/* 📖 JÁ ESTÁ NO PROJETO */
.apoio {
  margin-top: 3rem;
  padding-top: 1rem;
  border-top: 1px solid rgb(0 0 0 / 0.1);
}

.apoio-projeto {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.apoio-projeto img {
  flex: none;
  border-radius: 8px;
}
```

O **`flex: none`** impede que a logo do projeto encolha quando o texto ao lado ocupa duas ou três linhas, num celular estreito.

---

## Parte 4 — A régua em grupos

### 4.1 O problema

A régua de apoios recebida pelo projeto é uma imagem só, com todas as logos lado a lado: 3028 × 316 pixels. Num celular de 320 pixels de largura, ela encolhe para **33 pixels de altura**. Cada logo fica com uns 40 pixels de largura: **ilegível**. A régua estava na página, mas ninguém conseguia ver quem apoiava o projeto.

### 4.2 O manual da marca do Governo Federal

Havia também uma regra a cumprir. O **manual de uso da marca do Governo Federal**, da SECOM, define, entre outras coisas:

| Regra | O que diz |
| --- | --- |
| **Tamanho mínimo** | Em meio digital, a marca não pode ter menos de **200 pixels** de largura |
| **Ordem** | Numa assinatura com outras marcas, a do Governo Federal fica **por último**: à direita, na horizontal, ou embaixo, na vertical |
| **Tamanho relativo** | Ela nunca pode ser menor que as outras marcas da assinatura |
| **Área de proteção** | Um espaço livre em volta dela, igual à espessura da letra "I" de BRASIL |

Na régua inteira, a marca do Governo ficava com uns **70 pixels** no celular e uns **90** no computador. A régua inteira descumpria o manual nos dois.

### 4.3 A solução

A régua foi dividida em **quatro imagens**, recortadas da original, cada uma com o seu rótulo:

| Imagem | Conteúdo |
| --- | --- |
| `regua-parceria.png` | Casa Akotirene e Administração Regional do Guará |
| `regua-realizacao.png` | Instituto Candeeiro |
| `regua-apoio.png` | Fiocruz, SUS e Ministério da Saúde |
| `regua-governo.png` | Governo do Brasil, com a área de proteção |

O que foi **preservado**:

- **a ordem** da régua original: parceria, realização, apoio e Governo Federal por último;
- **os rótulos**: cada logo continua no seu grupo;
- **as logos intactas**: nenhum recorte mudou cor, proporção ou o espaço em volta de uma marca.

### 4.4 O CSS

```css
/* 📖 JÁ ESTÁ NO PROJETO */
/* No celular, os grupos da régua empilhados; em telas largas, lado a lado */
.regua-grupos {
  display: grid;
  gap: 1.25rem;
  justify-items: center;
  margin-top: 1rem;
}

.regua-grupos img {
  width: 100%;
  max-height: 7rem;
  height: auto;
  object-fit: contain;
}

/* A marca do Governo Federal: nunca menor que 200 px de largura (manual da SECOM) */
.regua-grupos img.regua-governo {
  width: 220px;
  max-height: none;
}

@media (min-width: 48rem) {
  .regua-grupos {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    align-items: center;
    gap: 2rem;
  }

  .regua-grupos img {
    width: auto;
    max-width: 22rem;
  }
}
```

- **No celular**, um `grid` de uma coluna empilha os grupos. Cada um usa a largura da tela, e a marca do Governo fica sozinha na última linha, com 220 pixels: a assinatura **vertical** do manual.
- **No computador**, um `flex` com `flex-wrap` põe os grupos **lado a lado**, e os quebra em mais de uma linha se não couberem.
- **`object-fit: contain`**: a imagem cabe inteira na caixa, sem ser cortada nem distorcida.
- **`img.regua-governo`** é mais específico que **`.regua-grupos img`**, porque tem um nome de elemento a mais. Por isso, a regra do Governo vence a regra geral e escapa do limite de altura. É a **especificidade** do CSS: quando duas regras disputam a mesma propriedade, a mais específica ganha.
- **`@media (min-width: 48rem)`**: as regras dentro dele só valem em telas com pelo menos 48rem (768 pixels) de largura.

> ⚠️ **Não volte a usar a régua inteira.** Ela descumpre o tamanho mínimo da marca do Governo Federal em qualquer tela. Esse aviso também está na descrição do PR desta etapa.

### 4.5 O que ainda pode melhorar

Os recortes vêm de uma imagem PNG. Nas telas de alta densidade, a marca do Governo, ampliada para 220 pixels, pode ficar levemente suave. O ideal é usar os **arquivos oficiais** das marcas, em SVG, que não perdem nitidez em nenhum tamanho. E, se SUS, Ministério da Saúde e Governo do Brasil precisarem aparecer numa **assinatura única**, a versão vertical oficial dessa assinatura. Os dois pedidos foram feitos à designer do projeto. Quando os arquivos chegarem, é só trocar as imagens: o código continua o mesmo.

---

## Parte 5 — A régua no código

O nome de cada arquivo diz o seu grupo (`regua-parceria`, `regua-apoio`...), e não o nome das instituições. Se um apoiador entrar ou sair do projeto, troca-se a imagem do grupo, e nem o partial nem o CSS precisam mudar.

O mesmo vale para a logo do projeto (`incubadoras-criativas.png`), que teve o fundo branco removido para se integrar ao fundo creme da página.

---

## Parte 6 — Testando no navegador

1. **No celular** (ou no modo celular do DevTools, Ctrl+Shift+M, com 320 pixels de largura):
   - o cabeçalho mostra o símbolo e o nome, centralizados pela altura;
   - role até o fim de qualquer página: o rodapé mostra o projeto e os quatro grupos empilhados, com a marca do Governo na última linha;
   - o rodapé não fica escondido atrás da barra de navegação.
2. **No computador**: os grupos aparecem lado a lado, numa ou duas linhas.
3. **"Quem somos"**: a régua aparece só uma vez, no rodapé.
4. **O menu**: toque em ☰ Menu e role até o fim. Depois do botão "Sair" (ou dos links, se você não estiver logado), aparece o mesmo rodapé.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| No DevTools, inspecionar a marca do Governo no celular | A largura é de 220 pixels, acima do mínimo de 200 |
| Arrastar a borda da janela do computador, estreitando-a devagar | Os grupos passam de lado a lado para empilhados, sem nunca ficarem espremidos |
| Desligar as imagens no navegador e ler o rodapé | Os textos alternativos dizem o papel de cada instituição |
| Tirar o `display: flex` do `.topo` | O espaço embaixo da logo volta a aparecer. **Desfaça depois** |

---

## Parte 7 — Manutenção: segurança e a máquina do CI

Durante esta etapa, o CI acusou dois problemas que **não** tinham nada a ver com a identidade visual. Eles atingiam qualquer PR, e foram corrigidos num PR próprio, mesclado no `main` antes deste.

### 7.1 O `addressable`

A gem `addressable`, que trabalha com endereços web e é usada pelo Capybara, entre outras, recebeu vários alertas de segurança de uma vez. O roteiro de sempre:

```bash
# 📖 JÁ ESTÁ NO PROJETO
bundle update addressable --conservative
bin/bundler-audit check --update
```

### 7.2 A máquina do CI

Ao mesmo tempo, o CI passou a falhar com uma mensagem estranha:

```
E: Unable to locate package libvips
```

O `libvips` não tinha sumido. O que mudou foi a **máquina**: o GitHub trocou a máquina padrão do CI, a `ubuntu-latest`, para uma versão nova do Ubuntu, e, nela, o `apt` não encontrava os repositórios do próprio Ubuntu. O sinal estava no log: o `apt-get update` só baixava a lista de pacotes da Microsoft, e nenhuma do Ubuntu.

A correção foi **fixar a versão** da máquina, no `.github/workflows/ci.yml`:

```yaml
# 📖 JÁ ESTÁ NO PROJETO
    runs-on: ubuntu-24.04
```

em todos os jobs, no lugar do `ubuntu-latest`.

> "A mais recente" é cômodo até o dia em que a mais recente muda sem avisar. Uma versão fixa faz o CI se comportar sempre igual. Quando a versão nova estiver estável, troca-se o número de propósito, num PR próprio, e não por surpresa.

É a mesma ideia do `Gemfile.lock`, que fixa a versão exata de cada gem: o projeto muda quando alguém decide, e não quando o mundo muda.

### 7.3 Trazer a correção para a branch

Com a correção mesclada no `main` do GitHub, a branch da identidade ainda não a tinha. O caminho:

```bash
git switch main
git pull
git switch feature/0400-identidade
git merge main
git push
```

O `git merge main` junta à branch o `main` **da sua máquina**. Por isso, o `git pull` no `main` vem antes: sem ele, o `main` local não conhece a correção, e o merge responde *"Already up to date"*. No GitHub, o botão **Update branch** do PR faz o mesmo merge, sem passar pela sua máquina.

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **Identidade visual** | O conjunto de logo, cores e tipografia que faz um projeto ser reconhecido. |
| **Régua de logos** | A faixa com as marcas de quem realiza, apoia e financia um projeto. |
| **Assinatura** | A forma oficial de mostrar uma marca junto com outras. |
| **Área de proteção** | O espaço livre obrigatório em volta de uma marca. |
| **Linha de base** | A linha imaginária onde as letras "sentam". |
| **`<footer>`** | O elemento do HTML para o rodapé. |
| **`yield`** | O lugar do layout onde entra o conteúdo de cada página. |
| **Especificidade** | A regra do CSS que decide qual regra vence quando duas disputam a mesma propriedade. |
| **`object-fit: contain`** | Faz a imagem caber inteira na caixa, sem cortar nem distorcer. |
| **`runs-on`** | A máquina em que um job do CI roda. |

---

## O que aprendemos

- Mostrar quem apoia o projeto e cuidar de quem usa o site não são pedidos opostos: o rodapé atende aos dois.
- Texto é texto, e não imagem: o nome ao lado do símbolo continua legível e acessível.
- O desalinhamento de um elemento em linha costuma ser a linha de base.
- O que aparece em todas as páginas mora num só lugar: o layout e um partial, que pode ser usado em mais de um lugar.
- Uma marca oficial tem regras, e elas valem também na tela do celular.
- Dividir a régua preservou o que importa: a ordem, os papéis e as marcas intactas.
- "A mais recente" muda sem avisar; uma versão fixa muda quando alguém decide.

**Próximo capítulo:** [0410 — O botão de instalação](0410-botao-de-instalacao.md)

---

## Fontes

- [SECOM — Manual de uso da marca do Governo Federal](https://www.gov.br/secom/pt-br/central-de-conteudo/guias-e-manuais/uso-da-marca-do-governo-federal)
- [MDN — `<footer>`](https://developer.mozilla.org/pt-BR/docs/Web/HTML/Element/footer)
- [MDN — `vertical-align` e a linha de base](https://developer.mozilla.org/pt-BR/docs/Web/CSS/vertical-align)
- [MDN — Especificidade](https://developer.mozilla.org/pt-BR/docs/Web/CSS/Specificity)
- [MDN — `object-fit`](https://developer.mozilla.org/pt-BR/docs/Web/CSS/object-fit)
- [Guia do Rails — Layouts and Rendering: Using Partials](https://guides.rubyonrails.org/layouts_and_rendering.html#using-partials)
- [GitHub — Executores hospedados pelo GitHub](https://docs.github.com/pt/actions/using-github-hosted-runners/using-github-hosted-runners/about-github-hosted-runners)
