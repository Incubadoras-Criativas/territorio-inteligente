// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

import "trix"
import "@rails/actiontext"

// O app instalável: registra o "porteiro" que mostra o aviso sem conexão
if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("/service-worker.js")
}
