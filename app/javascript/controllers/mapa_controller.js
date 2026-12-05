import { Controller } from "@hotwired/stimulus"
import * as L from "leaflet"
import { camadaDeFundo, controleLegenda, controleTelaCheia, opcoesDoMapa, pino } from "mapas"

// Mapa só de leitura, com uma lista de pontos: [{ lat, lng, titulo, tipo, url }].
// O mapa fica no target "area" (ou no próprio elemento, se não houver target).
// Opcional: um botão "Perto de mim" e uma área de avisos (target "status").
export default class extends Controller {
  static targets = [ "area", "status" ]

  static values = {
    pontos: Array,
    entornoUrl: String,
    // Marco Zero do DF, para quando não há nenhum ponto
    centro: { type: Array, default: [ -15.7942, -47.8825 ] }
  }

  connect() {

    const area = this.hasAreaTarget ? this.areaTarget : this.element

    // A roda do mouse e, no celular, o arrastar com um dedo começam desligados:
    // quem está rolando a página não fica preso no mapa
    this.mapa = L.map(area, opcoesDoMapa({ scrollWheelZoom: false, dragging: !L.Browser.mobile }))
    camadaDeFundo().addTo(this.mapa)
    controleTelaCheia({ aoAbrir: () => this.liberar() }).addTo(this.mapa)

    this.marcadores = this.pontosValue.map((ponto) => this.marcador(ponto).addTo(this.mapa))

    this.enquadrar(this.marcadores)

    // Tocou ou clicou no mapa: a pessoa quer mexer nele
    this.mapa.once("click", () => this.liberar())

    // Os equipamentos do entorno chegam depois: a página não espera por eles
    if (this.hasEntornoUrlValue) this.carregarEntorno()
  }

  disconnect() {
    this.mapa?.remove()
    this.mapa = null
  }

  // Botão "Perto de mim": a localização só é pedida quando a pessoa toca
  pertoDeMim() {
    if (!navigator.geolocation) {
      this.avisar("Este navegador não informa a localização.")
      return
    }

    this.avisar("Procurando a sua localização…")
    navigator.geolocation.getCurrentPosition(
      (posicao) => this.mostrarOndeEstou(posicao),
      () => this.avisar("Não foi possível usar a sua localização."),
      { enableHighAccuracy: true, timeout: 20000, maximumAge: 60000 }
    )
  }

  // --- daqui para baixo, só uso interno ---

    marcador({ lat, lng, titulo, tipo, url, rotulo, cor, distancia_m }) {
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
      tipoDoPonto.textContent = distancia_m == null ? rotulo : `${rotulo} · a ${this.distancia(distancia_m)}`
      balao.append(document.createElement("br"), tipoDoPonto)
    }

    const marcador = L.marker([ lat, lng ], {
      icon: pino(tipo),
      title: titulo,
      keyboard: true,
      zIndexOffset: tipo === "academia" ? 1000 : 0
    }).bindPopup(balao)

    // A cor de cada área vem do servidor, já conferida, e vira uma variável CSS do pino
    if (cor) marcador.on("add", () => marcador.getElement()?.style.setProperty("--cor-pino", cor))

    return marcador
  }

  async carregarEntorno() {
    try {
      const resposta = await fetch(this.entornoUrlValue, { headers: { Accept: "application/json" } })
      if (!resposta.ok || !this.mapa) return

      const pontos = await resposta.json()
      if (!this.mapa) return // a pessoa saiu da página enquanto esperava

      const novos = pontos.map((ponto) => this.marcador(ponto).addTo(this.mapa))

      // Uma linha na legenda para cada área que apareceu, mais a academia
      const areas = new Map()
      pontos.forEach(({ area, cor }) => { if (area && !areas.has(area)) areas.set(area, cor) })
      if (areas.size > 0) {
        controleLegenda([
        { nome: "Academia", classe: "pino-academia" },
        ...[ ...areas ].map(([ nome, cor ]) => ({ nome, classe: "pino-entorno", cor }))
        ]).addTo(this.mapa)
      }

      // Reenquadra para mostrar tudo, a menos que a pessoa já esteja mexendo no mapa
      if (!this.liberado) this.enquadrar([ ...this.marcadores, ...novos ])
    } catch {
      // Sem o entorno, o mapa continua mostrando a academia
      console.error("[entorno]", erro)
    }
  }

  // Nenhum ponto: o Marco Zero. Um ponto: aproxima nele. Vários: mostra todos de uma vez.
  enquadrar(marcadores) {
    if (marcadores.length === 0) {
      this.mapa.setView(this.centroValue, 11)
    } else if (marcadores.length === 1) {
      this.mapa.setView(marcadores[0].getLatLng(), 17)
    } else {
      this.mapa.fitBounds(L.featureGroup(marcadores).getBounds(), { padding: [ 32, 32 ] })
    }
  }

  mostrarOndeEstou(posicao) {
    const aqui = L.latLng(posicao.coords.latitude, posicao.coords.longitude)

    this.voceEstaAqui?.remove()
    this.voceEstaAqui = L.circleMarker(aqui, { radius: 9, weight: 3, className: "voce-esta-aqui" })
    .addTo(this.mapa)
    .bindPopup("Você está aqui")

    this.liberar()
    this.mapa.setView(aqui, 15)
    this.avisar("")
  }

  liberar() {
    this.liberado = true
    this.mapa.dragging.enable()
    this.mapa.scrollWheelZoom.enable()
  }

  avisar(texto) {
    if (this.hasStatusTarget) this.statusTarget.textContent = texto
  }

  // 350 → "350 m"; 1240 → "1,2 km"
  distancia(metros) {
    if (metros < 1000) return `${Math.round(metros / 10) * 10} m`
      return `${(metros / 1000).toFixed(1).replace(".", ",")} km`
  }
}
