// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

import "trix"
import "@rails/actiontext"

// O app instalável: registra o "porteiro" que mostra o aviso sem conexão
if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("/service-worker.js")
}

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
