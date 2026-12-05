import * as L from "leaflet"

// O que todo mapa do projeto usa: as opções, o mapa de fundo, o pino e o botão de tela cheia.

// O mundo uma vez só: sem repetir os continentes para os lados, e sem arrastar para fora dele
const LIMITES_DO_MUNDO = [ [ -85, -180 ], [ 85, 180 ] ]
// O tamanho de cada tipo de pino: a academia é o assunto da página, e é a maior
const TAMANHOS = { academia: 28, entorno: 20 }


export function opcoesDoMapa(extras = {}) {
  return {
    minZoom: 3,
    maxBounds: LIMITES_DO_MUNDO,
    maxBoundsViscosity: 1.0,
    ...extras
  }
}

// O mapa de fundo do OpenStreetMap, com o crédito que a licença exige
export function camadaDeFundo() {
  return L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
    maxZoom: 19,
    noWrap: true,
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
  })
}

// Pino feito em CSS: dispensa as imagens do Leaflet.
// O tipo vira uma classe (pino-academia, pino-entorno...), e cada tipo tem a sua cor.
export function pino(tipo = "academia") {
  const tamanho = TAMANHOS[tipo] || TAMANHOS.academia
  return L.divIcon({
    className: `pino pino-${tipo}`,
    iconSize: [ tamanho, tamanho ],
    iconAnchor: [ tamanho / 2, tamanho ],
    popupAnchor: [ 0, -tamanho ]
  })
}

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
