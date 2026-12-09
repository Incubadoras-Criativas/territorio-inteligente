# 0370 — Excluir a conta

> **Neste capítulo:** quem usa o Território Inteligente passa a poder **excluir a própria conta**, como garante a LGPD. A exclusão apaga o que é da pessoa (a conta e a galeria de imagens) e mantém, **sem o nome dela**, o que já é do território (as academias e as observações). O admin também pode excluir a conta de outra pessoa, mas nunca a própria. No caminho, um buraco no banco é fechado, e as telas aprendem a lidar com contribuições sem autor.

**Tag deste capítulo:** `cap-0370`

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
> git switch -c estudo-0370 cap-0370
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
> git branch -D estudo-0370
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

## Parte 1 — O direito de ir embora

A LGPD, a Lei Geral de Proteção de Dados, garante a quem usa um sistema uma série de direitos sobre os próprios dados (art. 18). Um deles é pedir a **eliminação** dos dados pessoais. No Território Inteligente, isso quer dizer: **excluir a própria conta**, sem precisar pedir a ninguém.

A pergunta difícil não é *como* apagar a conta, e sim **o que fazer com o que a pessoa deixou no sistema**. Ela cadastrou academias, registrou observações, enviou fotos. Algumas dessas coisas são dela; outras já são do território.

As decisões:

| O que a pessoa deixou | O que acontece | Por quê |
| --- | --- | --- |
| **A conta** (nome, e-mail, identificador, avatar) | É apagada | É o dado pessoal por excelência |
| **A galeria** (as imagens enviadas) | É apagada, junto com as fotos ligadas a academias e observações | Uma foto pode mostrar pessoas e lugares da vida de quem a tirou |
| **As academias** que cadastrou | Continuam, **sem autor** | São dados do território, e outras pessoas podem já ter registrado observações nelas |
| **As observações** que registrou | Continuam, **sem autor** | Mesmo motivo. E a observação já podia ser publicada sem identificar quem a escreveu |
| **As fotos que moderou** | Continuam, sem o registro de quem moderou | A foto é de outra pessoa; só a marca de quem aprovou some |

> Pense numa pessoa que se muda de um bairro. Ela leva os seus móveis e as suas fotos, e o nome dela sai da caixa de correio. Mas a árvore que ela ajudou a plantar na praça continua lá: já é da praça.

Pela LGPD, um dado que **não identifica mais ninguém** deixa de ser dado pessoal. Por isso, manter as contribuições sem o autor é compatível com o direito de eliminação.

Mais três regras:

| Regra | Por quê |
| --- | --- |
| O **admin** não pode excluir a própria conta | Senão, o sistema pode ficar sem ninguém para administrá-lo |
| A confirmação é **digitar EXCLUIR** | Quem entra com o Google não tem senha no sistema, então pedir a senha não serviria |
| Só o **admin** pode excluir a conta de outra pessoa | É uma decisão grave, para casos de abuso |

> **E o direito de baixar os próprios dados?** A LGPD também garante o **acesso** aos dados e a **portabilidade** (art. 18). Mas a lei não exige um botão de download: o acesso pode ser atendido por pedido, em até 15 dias (art. 19). O que não pode faltar é o **caminho** para o pedido, que fica na política de privacidade. As imagens, cada pessoa já pode baixar pela própria galeria.

---

## Parte 2 — O que o banco já fazia

Boa parte do trabalho já estava feita, desde os capítulos das academias, das observações e da galeria. No `app/models/user.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  has_many :academias, foreign_key: :autor_id, inverse_of: :autor, dependent: :nullify
  has_many :observacoes, foreign_key: :autor_id, inverse_of: :autor, dependent: :nullify
  has_many :imagens, dependent: :destroy
```

- **`dependent: :nullify`**: ao apagar o usuário, o Rails põe `NULL` no `autor_id` das academias e das observações dele. Elas continuam, sem autor.
- **`dependent: :destroy`**: ao apagar o usuário, o Rails apaga cada imagem da galeria. E cada `Imagem` tem `has_many :fotos, dependent: :destroy`: as fotos ligadas a ela vão junto. É um efeito em cascata, como peças de dominó.

E o próprio banco tinha a mesma regra, no `db/schema.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  add_foreign_key "academias", "users", column: "autor_id", on_delete: :nullify
  add_foreign_key "observacoes", "users", column: "autor_id", on_delete: :nullify
```

São **duas camadas** com a mesma regra. O `dependent:` do model vale quando o usuário é apagado pelo Rails (`user.destroy`). O `on_delete:` do banco vale mesmo se alguém apagar o usuário direto no banco, pelo `psql`, sem passar pelo Rails.

---

## Parte 3 — O buraco das fotos

Faltava uma tabela. As fotos guardam **quem as anexou** (`autor_id`) e **quem as moderou** (`moderador_id`). As duas colunas têm chave estrangeira para `users`, mas **nenhuma regra** para quando o usuário é apagado:

```ruby
  add_foreign_key "fotos", "users", column: "autor_id"
  add_foreign_key "fotos", "users", column: "moderador_id"
```

Sem regra, o banco **protege** a ligação: ele recusa apagar um usuário enquanto houver uma foto apontando para ele. Um moderador que já tivesse aprovado fotos não conseguiria excluir a conta. O PostgreSQL responderia com um erro de chave estrangeira.

> Uma chave estrangeira sem regra é um porteiro que não deixa ninguém sair do prédio enquanto houver correspondência no nome dele.

A correção, no `app/models/user.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  has_many :fotos, foreign_key: :autor_id, inverse_of: :autor, dependent: :destroy
  has_many :fotos_moderadas, class_name: "Foto", foreign_key: :moderador_id,
           inverse_of: :moderador, dependent: :nullify
```

- **As fotos que a pessoa anexou** vão embora com ela (`destroy`).
- **As fotos que a pessoa moderou** continuam, porque são de outras pessoas, e só perdem o registro de quem as aprovou (`nullify`).
- **`class_name: "Foto"`**: o nome `fotos_moderadas` não é o nome de um model. O `class_name` diz ao Rails que model usar.
- **`inverse_of:`**: diz ao Rails qual é a associação do outro lado (`belongs_to :autor` e `belongs_to :moderador`, na `Foto`). Com nomes fora do padrão, o Rails não consegue adivinhar sozinho.

---

## Parte 4 — A pessoa exclui a própria conta

### 4.1 O controller

O Devise já traz uma exclusão de conta pronta, no módulo `registerable`: a action `destroy` do `Devise::RegistrationsController`. Ela apaga o usuário, encerra a sessão e redireciona. Faltavam duas travas. Em `app/controllers/users/registrations_controller.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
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
```

- **Herdar do controller do Devise** mantém todo o comportamento original. O nosso controller só acrescenta uma conferência **antes** do `destroy`.
- **Um `redirect_to` num `before_action` interrompe a action.** Se uma das travas disparar, o `destroy` do Devise nem chega a rodar.
- **`resource`** é o usuário logado. O Devise o carrega num `before_action` próprio, que roda antes do nosso.
- **`!= "EXCLUIR"`**: a comparação é exata. "excluir", em minúsculas, não vale. A palavra exata obriga a pessoa a parar e ler.

O Devise precisa saber que existe um controller novo. No `config/routes.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks",
    registrations: "users/registrations"
  }
```

### 4.2 O formulário

No fim do `app/views/perfis/edit.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<% unless current_user.admin? %>
  <section class="excluir-conta">
    <h2>Excluir minha conta</h2>
    <p>Ao excluir a conta, apagamos o seu nome, o seu e-mail e a sua galeria de imagens, inclusive as fotos
       que você anexou a academias e observações. As academias e observações que você registrou continuam
       no site, sem o seu nome. <strong>Não é possível desfazer.</strong></p>

    <%= form_with url: user_registration_path, method: :delete,
                  data: { turbo_confirm: "Tem certeza? A exclusão não pode ser desfeita." } do |f| %>
      <%= f.label :confirmacao, "Para confirmar, digite EXCLUIR" %>
      <%= f.text_field :confirmacao, autocomplete: "off" %>
      <%= f.submit "Excluir minha conta", class: "botao-perigo" %>
    <% end %>
  </section>
<% end %>
```

- **O texto diz exatamente o que acontece** com cada coisa. A pessoa precisa saber o que está decidindo antes de decidir. Essa é uma das bases do consentimento na LGPD.
- **O admin nem vê a seção.** A trava do controller continua lá, por garantia: esconder um botão não é segurança, porque qualquer um pode montar o pedido à mão.
- **`form_with url:`, sem `model:`**: o formulário não edita um registro. Ele envia um pedido `DELETE` com um único campo.
- **`turbo_confirm`**: o Turbo mostra o "tem certeza?" do navegador antes de enviar. São **duas** confirmações: digitar a palavra e confirmar a caixa.
- **`autocomplete: "off"`**: o navegador não sugere a palavra. Ela precisa ser digitada.

O botão vermelho, no `15-formularios.css`:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
.botao-perigo {
  background: #a51d2d;
  color: white;
}
```

O vermelho avisa, antes da leitura, que aquele botão é diferente dos outros.

---

## Parte 5 — O admin exclui a conta de outra pessoa

No `config/routes.rb`, a rota ganha o `:destroy`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  namespace :admin do
    resources :users, only: [ :index, :edit, :update, :destroy ]
    # ...
  end
```

No `app/controllers/admin/users_controller.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    before_action :set_user, only: [ :edit, :update, :destroy ]

    def destroy
      if @user == current_user
        redirect_to admin_users_path, alert: "Você não pode excluir a sua própria conta."
      else
        @user.destroy
        redirect_to admin_users_path, notice: "Conta de #{@user.nome} excluída."
      end
    end
```

O controller herda do `Admin::BaseController`, que já garante que só o admin chega aqui. A trava contra excluir a própria conta segue a mesma lógica da que já existia no `update`, que impede o admin de tirar o próprio acesso de administrador.

Repare no `notice`: o `@user.nome` ainda funciona **depois** do `destroy`. O registro saiu do banco, mas o objeto Ruby continua na memória, com os dados que tinha.

No `app/views/admin/users/edit.html.erb`:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
<% unless @user == current_user %>
  <%= button_to "Excluir esta conta", admin_user_path(@user), method: :delete, class: "botao-perigo",
                form: { data: { turbo_confirm: "Excluir a conta de #{@user.nome}? Não é possível desfazer." } } %>
<% end %>
```

O **`button_to`** cria um pequeno formulário com um único botão. É o jeito certo de fazer um pedido `DELETE`: um link (`<a>`) só faz pedidos `GET`, e um `GET` nunca deve apagar nada, porque navegadores e robôs seguem links sozinhos.

---

## Parte 6 — As telas sem autor

Com academias e observações sem autor, toda tela que mostra o autor precisa aguentar um `nil`. Uma busca encontrou todos os lugares:

```bash
grep -rn "autor\.\|\.autor\b" app/views app/mailers app/jobs app/helpers
```

| Onde | Situação |
| --- | --- |
| Painel de moderação, fotos (`foto.autor.login`) | Seguro: as fotos vão embora com a conta, então toda foto que aparece tem autor |
| Painel de moderação, academias e observações | Seguro: já usava `autor&.login \|\| "autor desconhecido"` |
| `observacoes/_observacao.html.erb` | Seguro: usa o `autor_publico` do model, que devolve `nil` quando não há autor |
| `observacoes/_form.html.erb` | **Precisava de ajuste** |

O formulário perguntava se o nome do autor devia aparecer, e mostrava o nome com `(observacao.autor || current_user).login`. Numa observação **sem autor**, o `||` caía no `current_user`, e o formulário oferecia "Sim, mostrar *o nome do moderador*". O moderador que só queria corrigir um erro de digitação podia, sem querer, assinar a observação de outra pessoa.

A pergunta passou a aparecer só quando faz sentido:

```erb
<%# 📖 JÁ ESTÁ NO PROJETO %>
  <% if observacao.new_record? || observacao.autor %>
    <fieldset class="campo">
      <legend>Mostrar o seu identificador nesta observação?</legend>
      <label><%= f.radio_button :exibir_autor, false %> Não, mostrar só a data</label>
      <label><%= f.radio_button :exibir_autor, true %> Sim, mostrar "<%= (observacao.autor || current_user).login %>"</label>
    </fieldset>
  <% end %>
```

- Numa observação **nova**, o autor será quem está escrevendo: o `current_user` está certo.
- Numa observação **com autor**, aparece o nome dele.
- Numa observação **sem autor**, a pergunta some.

Uma segunda busca, pelo **moderador**, não encontrou nada: nenhuma tela mostra o nome de quem moderou.

> Quando uma coluna passa a poder ser vazia, é preciso visitar todos os lugares que a usam. O `grep` faz essa visita em segundos, e mostra até os lugares que já estavam certos.

---

## Parte 7 — Os testes

### 7.1 O que vai e o que fica

No `test/models/user_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "ao excluir a conta, a galeria vai embora e as contribuições ficam sem autor" do
    ana = users(:ana)
    academia = academias(:rascunho_da_ana)
    ana.imagens.create!(
      arquivo: { io: file_fixture("foto.jpg").open, filename: "foto.jpg", content_type: "image/jpeg" },
      termo_fotos: true
    )

    assert_difference -> { Imagem.count }, -1 do
      ana.destroy
    end

    assert_nil academia.reload.autor_id
  end
```

O **`reload`** busca a academia de novo no banco. Sem ele, o teste olharia o objeto que já estava na memória, com o `autor_id` antigo, e não o que o banco guardou depois da exclusão.

### 7.2 As travas

Em `test/controllers/users/registrations_controller_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
require "test_helper"

class Users::RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "sem digitar EXCLUIR, a conta continua" do
    sign_in users(:ana)
    assert_no_difference -> { User.count } do
      delete user_registration_path, params: { confirmacao: "excluir" }
    end
  end

  test "digitando EXCLUIR, a conta é apagada" do
    sign_in users(:ana)
    assert_difference -> { User.count }, -1 do
      delete user_registration_path, params: { confirmacao: "EXCLUIR" }
    end
  end

  test "o admin não exclui a própria conta" do
    sign_in users(:admin)
    assert_no_difference -> { User.count } do
      delete user_registration_path, params: { confirmacao: "EXCLUIR" }
    end
  end
end
```

O primeiro teste usa **"excluir", em minúsculas**, de propósito: ele prova que a comparação é exata.

O terceiro teste faz o pedido **direto**, sem passar pela tela. É o caso de quem monta o pedido à mão: a seção nem aparece para o admin, mas a trava do controller segura do mesmo jeito.

### 7.3 A observação órfã

No `test/controllers/academias_controller_test.rb`:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "uma observação de quem excluiu a conta continua aparecendo, sem nome" do
    academia = academias(:publicada)
    observacao = academia.observacoes.first
    skip "a fixture não tem observação" unless observacao
    observacao.update_columns(autor_id: nil, exibir_autor: true)

    get academia_path(academia)

    assert_response :success
  end
```

- **`update_columns`** grava direto no banco, sem validações nem callbacks. Aqui, isso é de propósito: o teste simula o resultado do `nullify`, sem precisar criar e apagar um usuário.
- **`exibir_autor: true`** é o pior caso: a observação pedia para mostrar um nome que não existe mais.
- **`skip`**: se um dia a fixture ficar sem observações, o teste avisa que foi pulado, em vez de passar sem testar nada.

### 7.4 Rodando

```bash
bin/rails test
bin/rails test:system
bin/rubocop
bin/brakeman --no-pager
```

---

## Parte 8 — Testando no navegador

Use uma **conta de teste**, nunca uma conta de verdade:

1. Entre com um usuário **comum**, envie uma imagem para a galeria e anexe-a a uma academia.
2. No perfil, role até **Excluir minha conta**. Digite outra coisa e confirme: a conta continua, com o aviso.
3. Digite **EXCLUIR** e confirme: a sessão é encerrada, e o site volta à capa.
4. Entre como **admin** e abra a academia: ela continua, mas a foto sumiu.
5. No seu perfil de admin, a seção de exclusão **não aparece**.
6. Em **Administração → Usuários**, abra uma outra conta de teste e use **Excluir esta conta**.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Excluir a conta de um **moderador** que já aprovou fotos | A conta é apagada, e as fotos que ele aprovou continuam |
| Como moderador, editar uma observação de quem excluiu a conta | A pergunta "Mostrar o seu identificador?" não aparece |
| Como admin, abrir a edição da **própria** conta na administração | O botão "Excluir esta conta" não aparece |
| Excluir uma conta e tentar entrar com ela de novo | O login falha: a conta não existe mais |

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **Eliminação** (LGPD) | O direito de pedir que os próprios dados pessoais sejam apagados. |
| **Portabilidade** (LGPD) | O direito de levar os próprios dados para outro serviço. |
| **Dado anonimizado** | Um dado que não identifica mais ninguém, e por isso deixa de ser dado pessoal. |
| **`dependent: :nullify`** | Ao apagar o registro, põe `NULL` na chave dos registros ligados a ele. |
| **`dependent: :destroy`** | Ao apagar o registro, apaga também os registros ligados a ele. |
| **`on_delete:`** | A mesma regra, escrita no próprio banco, e não no model. |
| **`class_name`** | Diz ao Rails qual model usar numa associação com nome fora do padrão. |
| **`inverse_of`** | Diz ao Rails qual é a associação do outro lado. |
| **`button_to`** | Um formulário com um único botão, para pedidos que mudam dados. |
| **`update_columns`** | Grava direto no banco, sem validações nem callbacks. |

---

## O que aprendemos

- Excluir uma conta é decidir o que é da pessoa e o que já é do território.
- Um dado que não identifica mais ninguém deixa de ser dado pessoal.
- A mesma regra no model e no banco protege por dois caminhos.
- Uma chave estrangeira sem regra impede a exclusão: toda tabela que aponta para o usuário precisa de uma regra.
- Uma ação irreversível pede um gesto deliberado: digitar a palavra exata.
- Esconder um botão não é segurança: a trava fica no controller.
- Quando uma coluna passa a poder ser vazia, todas as telas que a usam precisam ser visitadas.
- Um `GET` nunca apaga nada.

**Próximo capítulo:** [0380 — Quem somos, termos de uso e privacidade](0380-paginas-institucionais.md)

---

## Fontes

- [Lei Geral de Proteção de Dados (Lei nº 13.709/2018) — arts. 18 e 19](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)
- [ANPD — Direitos dos titulares](https://www.gov.br/anpd/pt-br)
- [Guia do Rails — Active Record Associations: `:dependent`](https://guides.rubyonrails.org/association_basics.html#dependent)
- [Guia do Rails — Active Record Migrations: Foreign Keys](https://guides.rubyonrails.org/active_record_migrations.html#foreign-keys)
- [Devise — Configuring controllers](https://github.com/heartcombo/devise#configuring-controllers)
- [Rails — `button_to`](https://api.rubyonrails.org/classes/ActionView/Helpers/UrlHelper.html#method-i-button_to)
- [Turbo Handbook — `data-turbo-confirm`](https://turbo.hotwired.dev/reference/attributes)
- [Rails — `update_columns`](https://api.rubyonrails.org/classes/ActiveRecord/Persistence.html#method-i-update_columns)
