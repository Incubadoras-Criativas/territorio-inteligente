# 0350 — O entorno mais perto e mais claro

> **Neste capítulo:** o mapa do entorno fica mais **justo** e mais **legível**. Os pontos que aparecem passam a ser os **mais próximos** da academia, e o balão mostra **a que distância** cada um está. Os pinos do entorno ficam **menores** que o da academia, ganham **uma cor por área** (saúde, educação, assistência social, cultura), definida no próprio arquivo de camadas, e o mapa ganha uma **legenda**.

**Tag deste capítulo:** `cap-0350`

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
> git switch -c estudo-0350 cap-0350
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
> git branch -D estudo-0350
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

## Parte 1 — O que o teste de 20 km mostrou

Com o arquivo de camadas preenchido pela turma (tutorial 041), um teste com o raio aumentado para **20 km** revelou um problema. Os pinos se amontoavam em algumas regiões do DF e sumiam de outras, como se o mapa tivesse escolhido onde olhar.

E tinha. O `MAXFEATURES=50` **não** pede ao Geoserver os 50 pontos mais próximos: pede **os 50 primeiros que ele encontrar** dentro do retângulo, na ordem em que estão guardados no banco dele. Com 20 km, isso fica evidente. Com 1 km, o problema é o mesmo, só que escondido: num bairro com muitas escolas, o mapa podia mostrar 50 escolas quaisquer do retângulo, e não as 50 mais perto da academia.

> Pense numa pilha de fichas de cadastro. Pedir "as 50 primeiras fichas" não é o mesmo que pedir "as 50 pessoas que moram mais perto". Para isso, é preciso olhar o endereço de cada ficha.

Este capítulo resolve isso e aproveita para deixar o mapa mais legível:

| O que muda | Como fica no código |
| --- | --- |
| Os pontos mostrados são os **mais próximos** | O Ruby pede uma folga, calcula a distância e ordena |
| Os pontos nos **cantos** do retângulo, fora do raio, saem | Um filtro pela distância |
| O balão mostra **a que distância** está cada ponto | O campo novo `distancia_m` |
| Os pinos do entorno são **menores** | Um tamanho por tipo, no `pino()` |
| **Uma cor por área**, definida no YAML | Os campos `area` e `cor` em cada camada |
| A cor do YAML é **conferida** antes de chegar ao navegador | O `cor_segura`, com um teste |
| O mapa tem uma **legenda** | Um controle novo do Leaflet |

---

## Parte 2 — Os mais próximos primeiro

### 2.1 Pedir e escolher, separados

No `app/models/culturaeduca/entorno.rb`, o antigo `buscar` se dividiu em dois:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    # Dentro do raio, dos mais próximos para os mais distantes, até o máximo.
    def buscar(camada)
      features = pedir(camada)
      return nil if features.nil?

      features.filter_map { converter(it, camada) }
              .select { it[:distancia_m] <= raio_km * 1000 }
              .sort_by { it[:distancia_m] }
              .first(maximo)
    rescue StandardError => erro
      # Servidor fora do ar, lento ou resposta estranha: a ficha abre sem esses pontos.
      # Devolver nil faz o cache NÃO guardar a falha; na próxima visita, tenta de novo.
      Rails.logger.warn("[CulturaEduca] #{camada['typename']}: #{erro.class}: #{erro.message}")
      nil
    end

    def pedir(camada)
      uri = ENDERECO.dup
      uri.query = URI.encode_www_form(
        SERVICE: "WFS", VERSION: "1.0.0", REQUEST: "GetFeature",
        TYPENAME: camada.fetch("typename"), BBOX: bbox,
        MAXFEATURES: maximo * FOLGA,
        OUTPUTFORMAT: "application/json"
      )

      resposta = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
                                 open_timeout: TEMPO_LIMITE, read_timeout: TEMPO_LIMITE) do |http|
        http.get(uri.request_uri)
      end
      return nil unless resposta.is_a?(Net::HTTPSuccess)

      JSON.parse(resposta.body).fetch("features", [])
    end
```

- **`pedir`** só conversa com o Geoserver e devolve o que ele mandou.
- **`buscar`** decide o que fica: converte, filtra pelo raio, ordena pela distância e corta no máximo.

A separação tem um ganho além da organização: **o teste consegue trocar só o `pedir`** por uma lista feita à mão, e testar toda a escolha sem internet (Parte 6).

O encadeamento do `buscar` lê como uma frase. É o mesmo estilo de um escopo encadeado do Active Record, `where(...).order(...).limit(...)`, só que sobre uma lista que já está na memória:

| Passo | O que faz |
| --- | --- |
| `filter_map { converter(...) }` | Converte cada ponto do GeoJSON; os que não têm coordenadas (`nil`) saem |
| `select { ... <= raio_km * 1000 }` | Fica só com os que estão dentro do **círculo** do raio |
| `sort_by { it[:distancia_m] }` | Ordena do mais perto para o mais longe |
| `first(maximo)` | Fica com os primeiros, até o máximo |

### 2.2 A folga

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    FOLGA = 4 # pede 4 vezes mais pontos do que mostra, para poder escolher os mais próximos
```

Para escolher os mais próximos, é preciso ter **de onde** escolher. O pedido ao Geoserver passou a ser `maximo * FOLGA`: com o máximo de 50, o sistema pede 200 e fica com os 50 mais perto.

Um limite, dito com honestidade: se uma camada tiver **mais de 200 pontos** dentro do retângulo, a escolha volta a não ser perfeita. Com 1 km de raio, isso é raro.

### 2.3 O quadrado e o círculo

O `BBOX` é um **quadrado** de 2 km de lado em volta da academia. Mas um ponto no canto do quadrado está a cerca de **1,4 km** da academia, e não a 1 km. O `select` pela distância recorta o quadrado num **círculo**: o raio passa a valer em todas as direções, como o nome promete.

### 2.4 A distância

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    # Distância aproximada, em metros. Para poucos quilômetros, tratar a Terra
    # como plana erra menos que a largura de uma rua.
    def distancia_m(lat, lng)
      norte_sul = (lat - @lat) * KM_POR_GRAU
      leste_oeste = (lng - @lng) * KM_POR_GRAU * Math.cos(@lat * Math::PI / 180)
      (Math.hypot(norte_sul, leste_oeste) * 1000).round
    end
```

É a mesma conta do retângulo, do capítulo 0330, ao contrário: lá, quilômetros viravam graus; aqui, graus viram quilômetros. Com o deslocamento para o norte e para o leste, o **`Math.hypot`** calcula a distância em linha reta, pelo teorema de Pitágoras: a raiz quadrada da soma dos quadrados.

> A Terra é redonda, e para grandes distâncias existe uma fórmula mais precisa (a de *haversine*). Mas, num raio de poucos quilômetros, tratá-la como plana erra poucos metros. Escolher a conta mais simples que resolve o problema é uma decisão de engenharia, e o comentário no código registra o porquê.

A constante `KM_POR_GRAU = 111.0` passou a ser usada nas duas contas, a do retângulo e a da distância. O número mora num lugar só.

### 2.5 Um cache novo

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    VERSAO_DO_CACHE = 2 # mude sempre que mudar o formato do que é guardado

    def chave(camada)
      [ "culturaeduca", VERSAO_DO_CACHE, Digest::MD5.hexdigest(camada.to_json),
        raio_km, maximo, @lat.round(4), @lng.round(4) ]
    end
```

Em produção, o cache já guardava pontos no formato do capítulo 0330, **sem** a distância e sem a cor, válidos por **90 dias**. Sem mudar a chave, as fichas continuariam recebendo esses bilhetes antigos até março.

A **versão** na chave resolve isso de uma vez: com `2`, nenhuma chave nova coincide com uma antiga, e todo o cache antigo é ignorado. Ele não precisa ser apagado à mão; expira sozinho.

> É como trocar a fechadura: as chaves antigas continuam existindo, mas não abrem mais nada.

O **`maximo`** também entrou na chave, porque mudar o máximo muda o resultado.

### 2.6 A distância no balão

No `mapa_controller.js`, o balão mostra o tipo e a distância: *"Unidade de Saúde · a 350 m"*.

```js
// 📖 JÁ ESTÁ NO PROJETO
    if (rotulo) {
      const tipoDoPonto = document.createElement("small")
      tipoDoPonto.textContent = distancia_m == null ? rotulo : `${rotulo} · a ${this.distancia(distancia_m)}`
      balao.append(document.createElement("br"), tipoDoPonto)
    }
```

```js
// 📖 JÁ ESTÁ NO PROJETO
  // 350 → "350 m"; 1240 → "1,2 km"
  distancia(metros) {
    if (metros < 1000) return `${Math.round(metros / 10) * 10} m`
    return `${(metros / 1000).toFixed(1).replace(".", ",")} km`
  }
```

- **Arredondada de 10 em 10 metros**: "a 347 m" daria uma falsa impressão de precisão, para uma distância em linha reta, sobre uma posição que muitas vezes é aproximada.
- **`replace(".", ",")`**: o `toFixed` do JavaScript sempre usa ponto. No Brasil, o decimal é com vírgula.
- **`distancia_m == null`**: o ponto da academia não tem distância (é a origem), e o balão dela continua igual.

---

## Parte 3 — O pino menor

No `app/javascript/mapas.js`:

```js
// 📖 JÁ ESTÁ NO PROJETO
// O tamanho de cada tipo de pino: a academia é o assunto da página, e é a maior
const TAMANHOS = { academia: 28, entorno: 20 }

export function pino(tipo = "academia") {
  const tamanho = TAMANHOS[tipo] || TAMANHOS.academia
  return L.divIcon({
    className: `pino pino-${tipo}`,
    iconSize: [ tamanho, tamanho ],
    iconAnchor: [ tamanho / 2, tamanho ],
    popupAnchor: [ 0, -tamanho ]
  })
}
```

- **O `iconAnchor` acompanha o tamanho.** É ele que diz qual ponto do ícone fica exatamente sobre o lugar: o meio da largura e o pé da altura, onde está a ponta da gota.
- **`|| TAMANHOS.academia`**: um tipo que não esteja na tabela usa o tamanho grande. Nada quebra se, um dia, surgir um tipo novo.

O pino menor faz mais do que economizar espaço. Ele diz, de relance, qual é o assunto da página. E ajuda **quem não distingue bem as cores**: a academia e o entorno passam a ser diferentes também no **tamanho**, e não só na cor.

No `15-formularios.css`, a borda fica mais fina no pino pequeno:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
.pino-entorno {
  background: var(--cor-pino, var(--cor-entorno));
  border-width: 2px;
}
```

O **`var(--cor-pino, var(--cor-entorno))`** é uma variável com reserva: *"use a cor deste pino, se ele tiver uma; senão, o azul-petróleo"*. É o equivalente CSS do `||` do JavaScript.

---

## Parte 4 — Uma cor por área

### 4.1 No arquivo de camadas

Cada camada ganhou dois campos:

```yaml
# 📖 JÁ ESTÁ NO PROJETO
  - typename: culturaeduca:eq_saude_2025
    rotulo: Unidade de Saúde
    campo_nome: no_fantasia
    campo_link: url_cnes
    area: Saúde
    cor: "#a51d2d"

  - typename: culturaeduca:eq_cras_2023
    rotulo: CRAS
    campo_nome: q01
    area: Assistência Social
    cor: "#2e7d32"
```

**Uma cor por área, e não por camada.** Sete cores num mapa já ficam difíceis de distinguir, e a lista de camadas pode crescer. As áreas são quatro, as mesmas categorias do menu do CulturaEduca: Saúde, Educação, Assistência Social e Cultura. CRAS, CREAS e Centro POP, por exemplo, dividem a mesma cor.

As cores evitam o **laranja**, que é a cor da academia, e o **roxo**, que é a borda de todos os pinos.

> ⚠️ **As aspas na cor são obrigatórias.** No YAML, o `#` começa um comentário. Sem as aspas, `cor: #a51d2d` é lido como `cor:` vazio, seguido de um comentário, e a cor some sem nenhum aviso.

### 4.2 A cor passa por uma conferência

A cor sai do YAML, passa pelo servidor e vai parar dentro de um `style`, no navegador. É o mesmo raciocínio do `link_seguro` do capítulo 0330: **o que vai para o navegador passa por uma conferência**.

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    COR = /\A#\h{6}\z/
```

```ruby
# 📖 JÁ ESTÁ NO PROJETO
    # A cor vai parar num style no navegador: só passa o formato #rrggbb
    def cor_segura(camada)
      camada["cor"] if camada["cor"].to_s.match?(COR)
    end
```

A expressão regular lê assim: **`\A`** (o começo do texto), **`#`**, **`\h{6}`** (exatamente seis dígitos hexadecimais, de `0` a `9` e de `a` a `f`), **`\z`** (o fim do texto). Qualquer coisa a mais ou a menos é recusada, e o ponto fica com a cor padrão do entorno.

O `converter` ganhou duas linhas no hash:

```ruby
# 📖 JÁ ESTÁ NO PROJETO
        area: camada["area"],
        cor: cor_segura(camada),
```

### 4.3 A cor chega ao pino

No `mapa_controller.js`, no fim do `marcador`:

```js
// 📖 JÁ ESTÁ NO PROJETO
    const marcador = L.marker([ lat, lng ], {
      icon: pino(tipo),
      title: titulo,
      keyboard: true,
      zIndexOffset: tipo === "academia" ? 1000 : 0
    }).bindPopup(balao)

    // A cor de cada área vem do servidor, já conferida, e vira uma variável CSS do pino
    if (cor) marcador.on("add", () => marcador.getElement()?.style.setProperty("--cor-pino", cor))
    return marcador
```

O elemento HTML do pino **só existe depois que ele entra no mapa**. Por isso, a cor é aplicada no evento **`add`**, e não na hora de criar o marcador. O `setProperty("--cor-pino", cor)` define a variável CSS que a regra do `.pino-entorno` (Parte 3) usa.

> O `setProperty` só consegue definir **uma** propriedade, a que foi nomeada. Mesmo que uma cor estranha escapasse da conferência do Ruby, ela não conseguiria "escrever" outras regras de estilo. São duas camadas de proteção: a do servidor e a do próprio método.

---

## Parte 5 — A legenda

Com cores diferentes, o mapa precisa dizer o que cada cor quer dizer. No `mapas.js`, um controle novo, no mesmo estilo do botão de tela cheia do capítulo 0340:

```js
// 📖 JÁ ESTÁ NO PROJETO
// Legenda: um item por tipo de pino, com a sua cor
export function controleLegenda(itens) {
  const Controle = L.Control.extend({
    options: { position: "bottomleft" },

    onAdd() {
      const lista = L.DomUtil.create("ul", "mapa-legenda")
      L.DomEvent.disableClickPropagation(lista)

      itens.forEach(({ nome, classe, cor }) => {
        const item = L.DomUtil.create("li", "", lista)
        const amostra = L.DomUtil.create("span", `mapa-legenda-cor ${classe}`, item)
        if (cor) amostra.style.setProperty("--cor-pino", cor)
        item.append(nome) // como texto, nunca como HTML
      })

      return lista
    }
  })

  return new Controle()
}
```

- **`item.append(nome)`**: o `append` com um texto cria um **nó de texto**, e não interpreta HTML. É a mesma proteção do `textContent` dos balões.
- **A amostra de cor** usa a mesma variável `--cor-pino` do pino. A cor da legenda e a do mapa saem do mesmo lugar e nunca ficam diferentes.

No `mapa_controller.js`, o `import` ganhou o `controleLegenda`:

```js
// 📖 JÁ ESTÁ NO PROJETO
import { camadaDeFundo, controleLegenda, controleTelaCheia, opcoesDoMapa, pino } from "mapas"
```

E o `carregarEntorno` monta a legenda logo depois de desenhar os pontos:

```js
// 📖 JÁ ESTÁ NO PROJETO
      // Uma linha na legenda para cada área que apareceu, mais a academia
      const areas = new Map()
      pontos.forEach(({ area, cor }) => { if (area && !areas.has(area)) areas.set(area, cor) })
      if (areas.size > 0) {
        controleLegenda([
          { nome: "Academia", classe: "pino-academia" },
          ...[ ...areas ].map(([ nome, cor ]) => ({ nome, classe: "pino-entorno", cor }))
        ]).addTo(this.mapa)
      }
```

- **`Map`**: uma lista de pares chave e valor que **guarda a ordem** em que foram inseridos e não repete chaves. Cada área entra uma vez só, com a cor do primeiro ponto em que apareceu. É parecido com um `Hash` do Ruby.
- **A legenda mostra só as áreas que aparecem naquele mapa.** Uma academia sem nenhuma biblioteca por perto não mostra "Cultura" na legenda.
- **Sem nenhum ponto com área, não há legenda.** A capa, que não tem entorno, continua igual.
- **A legenda é um controle do Leaflet**: continua visível em tela cheia.

No `05-leaflet.css`:

```css
/* 📖 JÁ ESTÁ NO PROJETO */
/* A legenda, no canto de baixo do mapa */
.mapa-legenda {
  margin: 0;
  padding: 0.25rem 0.5rem;
  list-style: none;
  background: rgb(255 255 255 / 0.9);
  border-radius: 4px;
  font-size: 0.8rem;
  line-height: 1.6;
}

.mapa-legenda li {
  display: flex;
  align-items: center;
  gap: 0.4rem;
}

.mapa-legenda-cor {
  flex: none;
  width: 0.8rem;
  height: 0.8rem;
  border: 2px solid var(--cor-roxo);
  border-radius: 50%;
  background: var(--cor-pino, var(--cor-entorno));
}

.mapa-legenda-cor.pino-academia {
  background: var(--cor-laranja);
}
```

O **`rgb(255 255 255 / 0.9)`** é um branco com 90% de opacidade: a legenda fica legível, e o mapa continua aparecendo de leve por trás.

---

## Parte 6 — Os testes

No `test/models/culturaeduca/entorno_test.rb`, dois ajudantes e três testes novos. No topo do arquivo, o `require "minitest/mock"`, para o `stub`.

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  def configuracao_de_teste(camada = {})
    {
      "raio_km" => 1, "validade_dias" => 90, "maximo_por_camada" => 50,
      "camadas" => [ { "typename" => "culturaeduca:eq_teste", "rotulo" => "Teste", "campo_nome" => "nome" }.merge(camada) ]
    }
  end

  # Um ponto deslocado da academia em (-15.8, -48.1). 0,001 grau é cerca de 110 metros.
  def ponto(nome, norte: 0, leste: 0)
    { "geometry" => { "coordinates" => [ -48.1 + leste, -15.8 + norte ] }, "properties" => { "nome" => nome } }
  end
```

### 6.1 Os mais próximos, dentro do raio

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "mostra só os pontos dentro do raio, dos mais próximos para os mais distantes" do
    pontos = [
      ponto("Longe", norte: 0.005),                   # uns 550 m
      ponto("No canto", norte: 0.008, leste: 0.008),  # dentro do retângulo, fora do raio (uns 1,2 km)
      ponto("Perto", leste: 0.001)                    # uns 110 m
    ]

    Culturaeduca::Entorno.stub(:configuracao, configuracao_de_teste) do
      entorno = Culturaeduca::Entorno.new(lat: -15.8, lng: -48.1)
      entorno.stub(:pedir, pontos) do
        assert_equal [ "Perto", "Longe" ], entorno.pontos.map { it[:titulo] }
      end
    end
  end
```

Um teste, três garantias: o ponto do **canto** saiu (o círculo), os que ficaram estão **em ordem** de distância, e nenhum pedido foi ao Geoserver.

Repare nos **dois dublês**, um dentro do outro:

- **`Culturaeduca::Entorno.stub(:configuracao, ...)`** troca o arquivo de camadas de verdade por uma configuração de teste. O teste não depende do que a turma pôs no YAML.
- **`entorno.stub(:pedir, pontos)`** troca a conversa com o Geoserver por uma lista feita à mão. É aqui que a separação entre `pedir` e `buscar` (Parte 2) paga o seu preço.

E o cache? No ambiente de testes, o Rails usa o **`null_store`**, um cache que não guarda nada. O bloco do `fetch` roda sempre, e um teste nunca recebe a resposta de outro.

### 6.2 As cores do arquivo

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "toda camada tem uma área e uma cor no formato #rrggbb" do
    Culturaeduca::Entorno.configuracao.fetch("camadas").each do |camada|
      assert camada["area"].present?, "Falta a área em #{camada['typename']}"
      assert_match(/\A#\h{6}\z/, camada["cor"].to_s, "Cor inválida em #{camada['typename']}")
    end
  end
```

Este confere o **arquivo de verdade**. Se alguém esquecer as aspas numa cor, ou a área de uma camada nova, o CI acusa no PR, com o nome da camada.

### 6.3 Uma cor estranha não passa

```ruby
# 📖 JÁ ESTÁ NO PROJETO
  test "uma cor fora do formato não chega ao navegador" do
    config = configuracao_de_teste("cor" => "red; background: url(https://exemplo.com)")

    Culturaeduca::Entorno.stub(:configuracao, config) do
      entorno = Culturaeduca::Entorno.new(lat: -15.8, lng: -48.1)
      entorno.stub(:pedir, [ ponto("Perto", leste: 0.001) ]) do
        assert_nil entorno.pontos.first[:cor]
      end
    end
  end
```

O teste 6.2 protege o arquivo; este protege o **código**. Mesmo que uma cor estranha entre no arquivo e passe pelo PR, o `cor_segura` a barra.

### 6.4 Rodando

```bash
bin/rails test
bin/rails test:system
bin/rubocop
bin/brakeman --no-pager
```

---

## Parte 7 — Testando no navegador

1. **Abra a ficha de uma academia.** Os pinos do entorno são **menores** que o da academia, e coloridos por área.
2. **No canto de baixo**, a legenda mostra a academia e as áreas que aparecem naquele mapa.
3. **Clique num pino do entorno**: o balão mostra o nome, o tipo e a distância (*"CRAS · a 450 m"*).
4. **Entre em tela cheia**: a legenda continua lá.
5. **No celular** (ou no modo celular do DevTools, Ctrl+Shift+M), tudo cabe na tela.

### Tente quebrar

| Tente | O que deve acontecer |
| --- | --- |
| Tirar as aspas de uma cor no YAML e rodar `bin/rails test` | O teste das cores falha, com o nome da camada |
| Trocar uma cor por `"vermelho"` e abrir a ficha (sem rodar os testes) | Os pinos daquela camada ficam com o azul-petróleo padrão |
| Aumentar o `raio_km` para `3` | Os pontos continuam em volta da academia, do mais perto para o mais longe, e não amontoados em outra região |
| Abrir a capa | Sem entorno, sem legenda: só as academias |

**Desfaça as mudanças no YAML depois.** Com `git restore config/camadas_culturaeduca.yml`, o arquivo volta ao que está no repositório.

> **Para depois:** num celular estreito, a legenda ocupa boa parte do mapa. Um botão para recolhê-la resolveria. E, com o máximo de 50 pontos por camada e sete camadas, um bairro denso pode ficar com pinos demais: o `maximo_por_camada` do YAML é o lugar de ajustar.

---

## Palavras novas deste capítulo

| Palavra | O que significa |
| --- | --- |
| **Folga** | Pedir mais do que se vai mostrar, para poder escolher. |
| **`filter_map`** | Transforma cada item de uma lista e descarta os que viram `nil`. |
| **`sort_by`** | Ordena uma lista pelo valor que o bloco devolve. |
| **`Math.hypot`** | A distância em linha reta a partir de dois deslocamentos (teorema de Pitágoras). |
| **Versão do cache** | Um número na chave do cache que, ao mudar, invalida todo o cache antigo. |
| **`iconAnchor`** | O ponto do ícone que fica exatamente sobre o lugar, no mapa. |
| **Variável CSS com reserva** | `var(--a, valor)`: usa `--a` se existir; senão, o valor de reserva. |
| **Hexadecimal** | Números escritos com 16 símbolos (0–9 e a–f). As cores `#rrggbb` usam dois para cada cor. |
| **`Map`** (JavaScript) | Uma lista de pares chave e valor, sem chaves repetidas, que guarda a ordem. |
| **`null_store`** | O cache dos testes: não guarda nada. |

---

## O que aprendemos

- "Os primeiros" não são "os mais próximos": para escolher, é preciso ter de onde escolher.
- Separar quem **pede** de quem **escolhe** deixa testar a escolha sem a internet.
- A conta mais simples que resolve o problema é uma boa escolha, e o comentário registra o porquê.
- Quando muda o formato do que o cache guarda, muda a chave.
- O tamanho e a cor dizem, de relance, o que é principal e o que é contexto, e o tamanho ajuda quem não distingue cores.
- Cores diferentes pedem uma legenda.
- O que vai para o navegador passa por uma conferência, mesmo vindo de um arquivo nosso.
- Um teste protege o arquivo; outro, o código. Os dois juntos protegem o sistema.

**Próximo capítulo:** [0360 — As rotinas de exercícios](0360-rotinas.md)

---

## Fontes

- [Ruby — `Enumerable#filter_map`](https://docs.ruby-lang.org/en/master/Enumerable.html#method-i-filter_map)
- [Ruby — `Enumerable#sort_by`](https://docs.ruby-lang.org/en/master/Enumerable.html#method-i-sort_by)
- [Ruby — `Math.hypot`](https://docs.ruby-lang.org/en/master/Math.html#method-c-hypot)
- [Guia do Rails — Caching with Rails: Low-Level Caching](https://guides.rubyonrails.org/caching_with_rails.html#low-level-caching)
- [Geoserver — Referência do WFS (`maxFeatures`)](https://docs.geoserver.org/stable/en/user/services/wfs/reference.html)
- [Leaflet — `DivIcon` (`iconAnchor`)](https://leafletjs.com/reference.html#divicon)
- [Leaflet — `Control`](https://leafletjs.com/reference.html#control)
- [MDN — Variáveis CSS (`var()`)](https://developer.mozilla.org/pt-BR/docs/Web/CSS/var)
- [MDN — `CSSStyleDeclaration.setProperty`](https://developer.mozilla.org/pt-BR/docs/Web/API/CSSStyleDeclaration/setProperty)
- [MDN — `Map`](https://developer.mozilla.org/pt-BR/docs/Web/JavaScript/Reference/Global_Objects/Map)
- [YAML — comentários](https://yaml.org/spec/1.2.2/#comments)
