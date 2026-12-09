// O "porteiro" do app: fica entre as páginas e a internet.
// Aqui ele só faz uma coisa: sem conexão, mostra a página de aviso.
const CACHE = "territorio-v1"
const SEM_CONEXAO = "/offline.html"

self.addEventListener("install", (evento) => {
  evento.waitUntil(caches.open(CACHE).then((cache) => cache.add(SEM_CONEXAO)))
  self.skipWaiting()
})

self.addEventListener("activate", (evento) => {
  // Apaga as versões antigas do cache
  evento.waitUntil(
    caches.keys().then((nomes) => Promise.all(nomes.filter((n) => n !== CACHE).map((n) => caches.delete(n))))
  )
  self.clients.claim()
})

self.addEventListener("fetch", (evento) => {
  // Só as páginas; imagens, CSS e pedidos de dados passam direto
  if (evento.request.mode !== "navigate") return
    evento.respondWith(fetch(evento.request).catch(() => caches.match(SEM_CONEXAO)))
})
