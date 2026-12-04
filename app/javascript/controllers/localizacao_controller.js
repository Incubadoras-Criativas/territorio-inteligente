import { Controller } from "@hotwired/stimulus"
import * as L from "leaflet"
import { camadaDeFundo, opcoesDoMapa, pino } from "mapas"

// Mapa com pino arrastável, ligado aos campos de latitude e longitude.
// O botão "Usar minha localização" pede as coordenadas ao GPS do celular.
// Sem JavaScript, os campos continuam lá para digitar.
export default class extends Controller {
  static targets = [ "latitude", "longitude", "mapa", "status" ]

  // Marco Zero do DF, na Rodoviária do Plano Piloto, para quando ainda não há ponto
  static values = { centro: { type: Array, default: [ -15.7942, -47.8825 ] } }

  connect() {
    const ponto = this.pontoDosCampos()

    this.mapa = L.map(this.mapaTarget, opcoesDoMapa()).setView(ponto || this.centroValue, ponto ? 17 : 13)
    camadaDeFundo().addTo(this.mapa)

    // Tocar no mapa marca o ponto (e move o pino, se já houver um)
    this.mapa.on("click", (evento) => this.moverPara(evento.latlng))

    if (ponto) {
      this.colocarPino(ponto)
    } else {
      this.localizarSeJaPermitido()
    }
  }

  disconnect() {
    this.mapa?.remove()
  }

  // Botão "Usar minha localização"
  localizar() {
    if (!navigator.geolocation) {
      this.avisar("Este navegador não informa a localização. Toque no mapa para marcar o ponto.")
      return
    }

    this.avisar("Procurando a sua localização…")
    navigator.geolocation.getCurrentPosition(
      (posicao) => this.encontrou(posicao),
      (erro) => this.falhou(erro),
      { enableHighAccuracy: true, timeout: 20000, maximumAge: 0 }
    )
  }

  // Quando alguém digita nos campos, o pino acompanha
  digitou() {
    const ponto = this.pontoDosCampos()
    if (!ponto) return

      this.colocarPino(ponto)
      this.mapa.setView(ponto)
  }

  // --- daqui para baixo, só uso interno ---

  encontrou(posicao) {
    const { latitude, longitude, accuracy } = posicao.coords
    this.moverPara(L.latLng(latitude, longitude))
    this.mapa.setView([ latitude, longitude ], 18)

    this.precisao?.remove()
    this.precisao = L.circle([ latitude, longitude ], { radius: accuracy, weight: 1 }).addTo(this.mapa)

    const metros = Math.round(accuracy)

    if (metros > 100) {
      const distancia = metros >= 1000 ? `${(metros / 1000).toFixed(1).replace(".", ",")} km` : `${metros} m`
      this.avisar(`Atenção: a localização está imprecisa (erro de até ${distancia}). Confira o pino e arraste até o lugar exato, ou toque no mapa onde fica a academia.`)
    } else {
      this.avisar(`Localização encontrada, com precisão de uns ${metros} m. Se precisar, arraste o pino até o lugar exato.`)
    }
  }

  falhou(erro) {
    const mensagens = {
      1: "Você não permitiu o uso da localização. Toque no mapa para marcar o ponto.",
      2: "Não foi possível descobrir a localização agora. Tente de novo ou toque no mapa.",
      3: "A localização demorou demais. Tente de novo, de preferência ao ar livre."
    }
    this.avisar(mensagens[erro.code] || "Não foi possível usar a localização.")
  }

  moverPara(latlng) {
    this.colocarPino(latlng)
    this.preencherCampos(latlng)
  }

  colocarPino(latlng) {
    if (this.pino) {
      this.pino.setLatLng(latlng)
      return
    }

    this.pino = L.marker(latlng, { draggable: true, icon: pino(), keyboard: true, title: "Local da academia" })
    .addTo(this.mapa)
    this.pino.on("dragend", () => this.preencherCampos(this.pino.getLatLng()))
  }

  preencherCampos(latlng) {
    this.latitudeTarget.value = latlng.lat.toFixed(6)
    this.longitudeTarget.value = latlng.lng.toFixed(6)
  }

  pontoDosCampos() {
    const lat = parseFloat(this.latitudeTarget.value)
    const lng = parseFloat(this.longitudeTarget.value)
    return Number.isFinite(lat) && Number.isFinite(lng) ? L.latLng(lat, lng) : null
  }

  avisar(texto) {
    this.statusTarget.textContent = texto
  }

  // Se a pessoa já permitiu a localização antes, localiza sozinho, sem perguntar.
  // Se não, espera o toque no botão: pedir a localização sem ação da pessoa é má prática.
  async localizarSeJaPermitido() {
    if (!navigator.permissions || !window.isSecureContext) return

      try {
        const permissao = await navigator.permissions.query({ name: "geolocation" })
        if (permissao.state === "granted") this.localizar()
      } catch {
        // Navegador sem suporte a essa consulta: segue com o botão
      }
  }
}
