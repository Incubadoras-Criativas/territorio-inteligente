# 0380 — Quem somos, termos de uso e privacidade

> **Neste capítulo:** o Território Inteligente ganha as páginas que dizem **quem ele é** e **quais são as regras**: o "Quem somos", os termos de uso e a política de privacidade, revisada. Os textos foram escritos a partir do que o sistema **realmente faz**, e não de um modelo genérico. O cadastro passa a pedir o aceite dos dois documentos, com a idade mínima de 13 anos.

**Tag deste capítulo:** `cap-0380`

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
> git switch -c estudo-0380 cap-0380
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
> git branch -D estudo-0380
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

## Parte 1 — Por que textos próprios

Todo site que guarda dados de pessoas precisa explicar o que faz com eles. Pedir a uma IA "uma política de privacidade" é fácil, e o resultado parece correto. Mas um texto **genérico** tem dois defeitos graves:

- ele **promete** o que o sistema não faz ("poderemos utilizar cookies analíticos...");
- e **cala** o que o sistema faz (a galeria privada, a moderação, o servidor na Alemanha, a exclusão que mantém as observações sem o nome).

Uma política que não descreve o sistema real não protege ninguém: nem quem usa, que não fica sabendo o que acontece com os seus dados, nem o projeto, que fica preso a promessas que não cumpre.

> Uma bula de remédio genérica, que serve para qualquer remédio, não serve para nenhum. A bula precisa falar **deste** remédio.

Por isso, os três textos deste capítulo foram escritos a partir de um **inventário do próprio sistema**: o que ele coleta, de onde, para quê, e quem mais recebe algum dado. As discussões com as turmas, e um levantamento feito numa delas, ajudaram a organizar os temas dos termos de uso.

> ⚠️ Estes textos foram escritos com cuidado, mas **não são um parecer jurídico**. Quando for possível, vale a leitura de alguém da área do Direito.

---

## Parte 2 — O inventário

Antes de escrever uma linha, uma tabela: tudo o que o Território Inteligente guarda ou repassa.

| Dado | De onde vem | Para quê |
| --- | --- | --- |
| Nome, e-mail e senha (cifrada) | Cadastro | Identificar a pessoa e permitir o login |
| Nome e e-mail do Google | Login com Google | O mesmo, sem senha no sistema |
| Identificador e avatar | Perfil | Mostrar a autoria, quando a pessoa escolhe |
| Data do aceite | Cadastro | Provar o consentimento |
| Academias: nome, referência, coordenadas | Cadastro de academias | O mapa |
| Observações: data, condições, relato | Observações | O retrato do território |
| Imagens da galeria (até 100 MB) | Envio de fotos | Ilustrar academias e observações, depois da moderação |
| Localização do aparelho | "Perto de mim" e o formulário | Centralizar o mapa e preencher as coordenadas; **não é guardada** |
| IP e registros de acesso | Servidor | Segurança e funcionamento |
| Cookies de sessão e "Lembrar-me" | Login | Manter a pessoa conectada |

E quem mais recebe algum dado:

| Quem | O quê |
| --- | --- |
| **Contabo** (hospedagem, na Alemanha) | Tudo o que está no servidor |
| **OpenStreetMap** | O IP de quem vê o mapa, porque o navegador busca nele as imagens do mapa |
| **Google** | Só de quem usa o login com Google |
| **Provedor de e-mail** | O endereço de quem recebe os e-mails da conta |
| **CulturaEduca** | **Nada**: a consulta ao entorno sai do nosso servidor, e não do navegador |

Fazer esse inventário é um exercício que vale por si: ele obriga a olhar o sistema inteiro do ponto de vista de **quem tem os dados**, e não de quem programa. E cada linha dele virou uma frase da política.

---

## Parte 3 — A política de privacidade, revisada

A política já existia, desde o capítulo do cadastro, e estava boa. A revisão acrescentou o que o sistema ganhou depois dela, e o que faltava pela LGPD.

### 3.1 O que entrou

| O quê | Por quê |
| --- | --- |
| **Quem cuida dos dados**: o Instituto Candeeiro | A LGPD exige que a pessoa saiba quem é o *controlador* |
| **O canal de contato**: contato@candeeiro.org.br | Um caminho para exercer os direitos, que continua funcionando depois que as turmas terminarem |
| **A base legal** de cada uso | A lei pede que cada uso dos dados tenha uma justificativa (art. 7): o serviço pedido, o consentimento, o interesse legítimo |
| **A galeria privada** e o limite de 100 MB | Recurso novo, do capítulo da galeria |
| **O botão "Perto de mim"** | Recurso novo, do capítulo do mapa na capa |
| **O CulturaEduca**, que não recebe nada | Recurso novo, do capítulo do entorno |
| **A transferência internacional**: o servidor está na Alemanha | A lei exige informar quando os dados saem do Brasil (art. 33) |
| **A exclusão de conta**, no lugar certo | Recurso novo, do capítulo da exclusão, com o que de fato acontece |
| **Como protegemos** | HTTPS, senhas cifradas, acesso restrito, proteção do servidor |
| **Incidentes de segurança** | O compromisso de avisar as pessoas e a ANPD |
| **O prazo de 15 dias** para os pedidos | O prazo da lei (art. 19) |
| **A idade mínima de 13 anos** | Veja a Parte 4 |

### 3.2 O que saiu

- A frase *"este texto está em revisão pela coordenação"*.
- A instrução de excluir a conta em "Trocar e-mail ou senha": a exclusão agora fica no fim de "Meu perfil".
- O e-mail antigo de contato, trocado pelo canal do Instituto.

### 3.3 A data da versão

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<p class="dica">Versão de 9 de dezembro de 2026. Quando este texto mudar, a data acima muda também, e as mudanças importantes serão avisadas no site.</p>
```

Uma política tem **versões**. A data no topo diz a quem lê qual versão está valendo, e o histórico do Git guarda todas as anteriores, com a data e o motivo de cada mudança.

### 3.4 Um comentário para depois

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
  <%# Acrescentar a razão social e o CNPJ do Instituto Candeeiro quando chegarem %>
```

A razão social e o CNPJ ainda não tinham chegado quando o texto foi escrito. O **comentário ERB** (`<%# ... %>`) não aparece na página, mas fica no código, onde quem for mexer no arquivo o encontra.

---

## Parte 4 — Crianças e adolescentes

Parte de quem usa o Território Inteligente é adolescente: as próprias turmas. A LGPD trata os dados de crianças e adolescentes com cuidado especial (art. 14):

- dados de **crianças**, até 12 anos incompletos, só com o consentimento de um dos pais ou responsável;
- dados de **adolescentes** são tratados sempre no seu **melhor interesse**.

A decisão do projeto: **idade mínima de 13 anos** para criar uma conta, e, abaixo dos 18, o uso com o conhecimento dos responsáveis. Para **ver** o mapa, não é preciso conta nem idade.

O próprio sistema já tinha sido desenhado com isso em mente, e a política agora diz isso com todas as letras:

- os **avatares** no lugar de fotos do rosto;
- o **identificador** no lugar do nome;
- a escolha de **não ser identificado** nas observações;
- o pedido de que as **fotos não mostrem pessoas**.

Pela mesma razão, a página "Quem somos" **não lista os nomes dos alunos**. Publicar o nome de um adolescente, ligado ao lugar e ao horário das aulas, pediria a autorização dos responsáveis. Quem quiser aparecer já aparece, com a conta que escolheu, entre os contribuidores do repositório no GitHub.

---

## Parte 5 — Os termos de uso

Os termos são as **regras de convivência** do site. Eles foram escritos na mesma linguagem simples da política, em onze partes curtas:

| Parte | O que diz |
| --- | --- |
| 1. O que é | O site, quem o fez, e que é gratuito e sem propaganda |
| 2. A sua conta | A idade mínima, a senha, o identificador, a exclusão |
| 3. Como contribuir | Informações verdadeiras, fotos próprias, **não fotografar pessoas sem autorização**, respeito |
| 4. O que não é permitido | Usos ilegais, conteúdo falso, invasão, robôs |
| 5. Licença do que você envia | **CC BY-SA 4.0** |
| 6. O conteúdo do projeto | As licenças dos textos, do código, dos mapas e dos dados do entorno |
| 7. Cuidados com as informações do mapa | O mapa pode estar desatualizado; estar nele não é garantia de segurança |
| 8. Cuidados com a saúde | As rotinas não substituem um profissional; **quando parar** |
| 9. Funcionamento do site | O site pode sair do ar e mudar |
| 10. Mudanças nestes termos | A versão e o aviso |
| 11. Leis e contato | A LGPD, o Marco Civil e o canal de contato |

### 5.1 A cláusula mais importante

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
  <h2>5. Licença do que você envia</h2>
  <p>O Território Inteligente é um bem comum: o que se constrói nele fica disponível para todos. Por isso, ao enviar academias, observações e fotos, você continua sendo o autor, mas <strong>autoriza</strong> que elas sejam publicadas sob a licença <a href="https://creativecommons.org/licenses/by-sa/4.0/deed.pt-br">Creative Commons Atribuição-CompartilhaIgual 4.0 (CC BY-SA 4.0)</a>.</p>
```

Desde o começo, o projeto decidiu que o conteúdo seria **CC BY-SA**. Mas uma licença só vale se **quem é o autor** a concede. Sem essa cláusula, quem envia uma foto continuaria com todos os direitos sobre ela, e o projeto não teria autorização para publicá-la sob uma licença aberta.

A cláusula também explica o que acontece quando a pessoa exclui a conta: a autorização continua valendo, e o conteúdo fica no mapa, sem o nome dela. É a mesma regra do capítulo da exclusão, dita do ponto de vista da licença.

### 5.2 A saúde nos termos

As rotinas de exercícios do capítulo 0360 trouxeram uma responsabilidade nova. Os termos repetem, em linguagem direta, os avisos que já aparecem na caixa de segurança das rotinas: as orientações são gerais, não substituem um profissional, e há sinais que pedem para **parar imediatamente**.

---

## Parte 6 — Quem somos

A página conta a história do projeto, em quatro blocos:

1. **o que é** o Território Inteligente;
2. **feito por jovens do Guará e da Ceilândia**: como as turmas pesquisaram, discutiram e construíram o site;
3. **software livre, conhecimento aberto**: as licenças, e por que elas permitem levar o projeto a outros lugares;
4. **quem faz parte**: realização, parceria, apoio e colaboração, com a régua de logos.

### 6.1 A régua de logos

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
  <%= image_tag "regua-2026.png",
        alt: "Parceria: Casa Akotirene e Administração Regional do Guará, Gerência de Cultura. Realização: Instituto Candeeiro. Apoio: Fiocruz, SUS, Ministério da Saúde e Governo do Brasil.",
        class: "regua-de-logos", loading: "lazy" %>
```

A régua é uma única imagem com vários logos, a mesma usada nos materiais do projeto. Para quem usa leitor de tela, uma imagem de logos não diz nada. Por isso, o **texto alternativo** descreve o que a imagem mostra: quem é parceiro, quem realiza e quem apoia. A página também lista as mesmas instituições em texto, logo acima da régua.

No CSS:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
.regua-de-logos {
  display: block;
  width: 100%;
  height: auto;
  margin: 1.5rem 0;
}
```

A imagem original tem mais de 3.000 pixels de largura. O **`width: 100%`** com **`height: auto`** a encolhe até caber na tela, mantendo a proporção.

---

## Parte 7 — O código

### 7.1 As rotas

No `config/routes.rb`, ao lado da política:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  get "privacidade", to: "paginas#privacidade"
  get "termos", to: "paginas#termos"
  get "quem-somos", to: "paginas#quem_somos", as: :quem_somos
```

- O endereço usa **hífen** (`quem-somos`), que é o costume nas URLs. A action usa **sublinhado** (`quem_somos`), porque um nome de método Ruby não pode ter hífen.
- Por isso o **`as: :quem_somos`**: sem ele, o Rails tentaria montar o nome do helper a partir de `quem-somos`, e o helper ficaria estranho. Com ele, o helper é `quem_somos_path`.

### 7.2 O controller que não precisa de código

O `PaginasController` não ganhou nenhuma linha. Quando o Rails recebe um pedido para uma action que **não existe** como método, mas existe uma **view** com o nome dela, ele simplesmente renderiza a view. É a convenção sobre configuração do Rails: se não há nada a fazer além de mostrar a página, não é preciso escrever nada.

### 7.3 O menu

Na seção "Sobre" do menu:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
        <h2 class="menu-secao">Sobre</h2>
        <ul role="list" class="menu-sobre">
          <li><%= link_to "Quem somos", quem_somos_path %></li>
          <li><%= link_to "Termos de uso", termos_path %></li>
          <li><%= link_to "Política de privacidade", privacidade_path %></li>
          <li><%= link_to "Código-fonte (AGPL-3.0)", "https://github.com/Incubadoras-Criativas/territorio-inteligente" %></li>
        </ul>
```

"Quem somos" vem primeiro: quem chega curioso quer saber, antes de tudo, do que se trata.

### 7.4 O aceite no cadastro

Na tela de cadastro, `app/views/devise/registrations/new.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
  <div class="campo">
    <%= f.check_box :aceite_privacidade, required: true %>
    <%= f.label :aceite_privacidade do %>
      Tenho 13 anos ou mais, e li e concordo com os
      <%= link_to "termos de uso", termos_path, target: "_blank" %> e a
      <%= link_to "política de privacidade", privacidade_path, target: "_blank" %>
    <% end %>
    <%= f.erro_de :aceite_privacidade %>
  </div>
```

- **Os dois documentos numa só caixa.** Uma caixa para cada documento seria mais um clique, sem proteger ninguém a mais.
- **A idade entra na frase.** A pessoa declara que tem 13 anos ou mais. Não é uma verificação, mas é a declaração que os termos pedem.
- **`target: "_blank"`**: os links abrem em outra aba, para a pessoa ler sem perder o que já preencheu no formulário.
- **A coluna continua se chamando `aceite_privacidade`**, e a data do aceite vale para os dois documentos. Renomeá-la exigiria uma migration e mexeria em vários lugares. O nome ficou menos exato que o uso, e isso fica registrado aqui, para quem quiser ajustar no futuro.

### 7.5 O aceite de quem entra com o Google

Quem entra com o Google não passa pela tela de cadastro. A frase de aceite fica junto do botão, no `app/views/devise/shared/_google.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
  <p class="dica">Ao continuar com o Google, você declara ter 13 anos ou mais e concorda com os
    <%= link_to "termos de uso", termos_path, target: "_blank" %> e a
    <%= link_to "política de privacidade", privacidade_path, target: "_blank" %>.</p>
```

A frase é a mesma da caixa do cadastro. Quem entra pelo Google não aceita menos do que quem cria a conta com senha.

---

## Parte 8 — Testando no navegador

1. Abra o menu e entre em **Quem somos**, **Termos de uso** e **Política de privacidade**. Confira os links de uma página para a outra.
2. Na página "Quem somos", confira se a régua de logos aparece inteira, inclusive no celular (Ctrl+Shift+M, no DevTools).
3. Saia da conta e abra **Cadastrar**: a caixa de aceite mostra a idade e os dois documentos.
4. Abra **Entrar**: a frase junto do botão do Google mostra o mesmo.
5. Clique num link da caixa de aceite: o documento abre em outra aba, e o formulário continua preenchido.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Criar uma conta sem marcar a caixa | O navegador não envia o formulário (`required`), e, se enviar, o Rails mostra o erro embaixo da caixa |
| Abrir `/quem_somos`, com sublinhado | 404: o endereço é `/quem-somos` |
| Renomear a `regua-2026.png` e abrir "Quem somos" | Erro: o Propshaft não encontra a imagem. **Desfaça depois** |
| Ler a política em voz alta, no leitor de tela do celular | Os títulos e as listas organizam a leitura |

### Um exercício

As três páginas não têm teste automático. Escreva um teste de controller que abra cada uma delas e confira o título:

```ruby
require "test_helper"

class PaginasControllerTest < ActionDispatch::IntegrationTest
  test "as páginas institucionais abrem" do
    { quem_somos_path => "Quem somos", termos_path => "Termos de uso", privacidade_path => "Política de privacidade" }.each do |caminho, titulo|
      get caminho
      assert_response :success
      assert_select "h1", titulo
    end
  end
end
```

Ele pegaria, por exemplo, a imagem da régua esquecida fora do repositório.

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **Controlador** (LGPD) | Quem decide sobre os dados pessoais e responde por eles. |
| **Base legal** | A justificativa, prevista na lei, para cada uso dos dados. |
| **Transferência internacional** | Quando os dados saem do país, por exemplo, para um servidor no exterior. |
| **Melhor interesse** | O princípio que guia o tratamento dos dados de crianças e adolescentes. |
| **Inventário de dados** | A lista de tudo o que um sistema coleta, de onde vem, para quê e quem mais recebe. |
| **Termos de uso** | As regras de convivência de um site, que a pessoa aceita ao criar a conta. |
| **Comentário ERB** | `<%# ... %>`: um comentário que fica no código e não aparece na página. |
| **Ação implícita** | Uma action sem método, que só renderiza a view com o mesmo nome. |

---

## O que aprendemos

- Uma política genérica promete o que o sistema não faz e cala o que ele faz.
- Antes de escrever sobre dados, faz-se o inventário do sistema.
- Uma licença aberta só vale se quem é o autor a concede.
- Os dados de adolescentes pedem cuidado no sistema e no texto.
- Uma imagem de logos precisa de um texto alternativo que diga o que ela mostra.
- O Rails dispensa o código quando não há nada a fazer além de mostrar a página.
- Textos legais também têm versões, e o Git guarda todas.

**Próximo capítulo:** [0390 — O app no celular: PWA](0390-pwa.md)

---

## Fontes

- [Lei Geral de Proteção de Dados (Lei nº 13.709/2018)](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)
- [Marco Civil da Internet (Lei nº 12.965/2014)](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2014/lei/l12965.htm)
- [ANPD — Autoridade Nacional de Proteção de Dados](https://www.gov.br/anpd/pt-br)
- [Creative Commons — Atribuição-CompartilhaIgual 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.pt-br)
- [GNU AGPL-3.0](https://www.gnu.org/licenses/agpl-3.0.html)
- [Guia do Rails — Layouts and Rendering: Rendering by Default](https://guides.rubyonrails.org/layouts_and_rendering.html#rendering-by-default-convention-over-configuration-in-action)
- [Guia do Rails — Rails Routing: Naming Routes](https://guides.rubyonrails.org/routing.html#naming-routes)
- [W3C — Imagens com texto e logos](https://www.w3.org/WAI/tutorials/images/textual/)
