# Território Inteligente

O mapa colaborativo das academias ao ar livre do nosso território, feito por quem vive nele.

**🌐 No ar:** [territoriointeligente.incubadorascriativas.org.br](https://territoriointeligente.incubadorascriativas.org.br)

Protótipo desenvolvido pelas turmas do **Incubadoras Criativas – Hackeando pela Saúde** (Guará e Ceilândia, DF), em 2026. Foi entregue em 12 de dezembro de 2026, ao fim do ciclo.

<p align="center">
  <img src="docs/imagens/capa-computador.png" alt="A capa do Território Inteligente no computador: o mapa com as academias ao ar livre de Ceilândia e do Guará" width="68%">
  &nbsp;
  <img src="docs/imagens/capa-celular.png" alt="A mesma capa no celular, com a barra de navegação embaixo" width="24%">
</p>

## O que o app faz

**Para quem usa a academia**

- Um mapa com as academias ao ar livre do território, que dá para abrir em tela cheia.
- Uma ficha de cada academia, com mapa, fotos, equipamentos e observações da comunidade.
- O entorno de cada academia, com escolas, unidades de saúde e outros equipamentos públicos por perto, a partir dos dados do CulturaEduca.
- Um guia dos equipamentos das academias ao ar livre, com o que cada um trabalha.
- Rotinas de exercícios prontas, para fazer com os equipamentos da academia.
- Funciona como app: dá para instalá-lo na tela inicial do celular, e ele avisa quando falta internet.

**Para quem colabora**

- Cadastro e login, com e-mail e senha ou com a conta Google.
- Um perfil com nome, identificador e avatar.
- Envio de fotos e observações sobre as academias.
- A exclusão da própria conta, a qualquer momento.

**Para quem cuida do site**

- A moderação das fotos e observações enviadas.
- Um resumo diário, por e-mail, do que chegou para moderar.
- A administração de usuários.

## Tecnologias

- **Ruby on Rails 8.1**, com Ruby 4.0 e PostgreSQL
- **Hotwire** (Turbo e Stimulus), com importmap e Propshaft, sem etapa de build de JavaScript
- **CSS puro**, sem framework
- **Leaflet**, com os mapas do OpenStreetMap
- **Devise** e **OmniAuth**, para o login
- **Solid Queue** e **Solid Cache**, para as tarefas em segundo plano e o cache, sem Redis
- **PWA**: manifest e service worker, com os recursos que o Rails 8 já traz

## Como rodar na sua máquina

Primeiro, prepare o ambiente (Ruby, PostgreSQL e Git) seguindo os [tutoriais de iniciação](https://github.com/Incubadoras-Criativas/tutoriais). Depois:

```bash
git clone https://github.com/Incubadoras-Criativas/territorio-inteligente.git
cd territorio-inteligente
bundle install
bin/rails db:setup
bin/dev
```

Abra [http://localhost:3000](http://localhost:3000). O `db:setup` cria o banco e carrega os dados de exemplo: um admin, até 50 usuários fictícios, os equipamentos, o território e as academias. Assim, o site já abre com cara de site em uso.

O app roda sem nenhuma credencial. Só o botão **Entrar com Google** precisa de credenciais próprias do Google; sem elas, o cadastro com e-mail e senha funciona normalmente.

Para rodar os testes:

```bash
bin/rails test
bin/rails test:system
```

## Aprenda Rails com este projeto

A pasta [`docs/`](docs/), com o [índice dos capítulos](docs/README.md), conta, **capítulo a capítulo**, como a aplicação foi construída: do primeiro `rails new` ao app instalável no celular. Cada capítulo explica o que foi feito e por quê, com analogias, exercícios e um "Tente quebrar". Também tem uma **tag** no Git (`cap-0400`, `cap-0410`...) para estudar o código exatamente como ele estava naquele ponto.

Ela foi escrita para quem está começando. Se você quer aprender Rails programando um app de verdade, comece por ela.

## Como contribuir

Todo trabalho entra por **Pull Request**, a partir de uma branch, e só é mesclado com os testes do CI passando. O fluxo está nos [tutoriais](https://github.com/Incubadoras-Criativas/tutoriais).

Achou um erro ou tem uma ideia? Abra uma [issue](https://github.com/Incubadoras-Criativas/territorio-inteligente/issues).

## Quem faz

Um projeto **Incubadoras Criativas – Hackeando pela Saúde**, realizado pelo **Instituto Candeeiro**, em parceria com a **Casa Akotirene** e a **Administração Regional do Guará**, com o apoio da **Fiocruz**, do **SUS** e do **Ministério da Saúde**, do Governo Federal.

O código foi escrito pelas turmas de 2026, com os educadores do projeto.

## Dados

- **Mapas:** © colaboradores do [OpenStreetMap](https://www.openstreetmap.org/copyright), licença ODbL.
- **Equipamentos públicos do entorno:** [CulturaEduca](https://culturaeduca.cc/).

## Licenças

- **Código:** [GNU AGPL-3.0](LICENSE)
- **Textos do guia, relatos, imagens e documentação:** [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.pt-br)
- **Ícones:** [Lucide](https://lucide.dev), licença ISC (`app/assets/images/icones/LICENSE-lucide.txt`)
