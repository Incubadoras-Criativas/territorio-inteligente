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
