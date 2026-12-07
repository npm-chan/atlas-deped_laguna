// ATLAS service worker — app-shell caching so the app still loads with no
// network connection. Bump CACHE_VERSION whenever app files change.
const CACHE_VERSION = "atlas-v44";
const APP_SHELL = [
  "./",
  "./index.html",
  "./style.css",
  "./dark.css",
  "./dark-fixes.css",
  "./js/00-initial-database.js",
  "./js/01-core-data.js",
  "./js/02-storage-sync.js",
  "./js/03-bell-time.js",
  "./js/04-schedule-core.js",
  "./js/04b-weekly-plan.js",
  "./js/05-conflict-detection.js",
  "./js/06-scheduler-engine.js",
  "./js/07-generation-ui.js",
  "./js/08-ai-assistant.js",
  "./js/09-conflict-ui.js",
  "./js/10-crud.js",
  "./js/11-pages-core.js",
  "./js/12-years-terms-subjects.js",
  "./js/13-final-schedule.js",
  "./js/14-events-import.js",
  "./js/15-auth.js",
  "./js/16-tour-startup.js",
  "./manifest.json",
  "./icons/icon-192.png",
  "./icons/icon-512.png",
  "./icons/icon-maskable-192.png",
  "./icons/icon-maskable-512.png"
];
// Third-party assets the app needs to actually run offline once installed.
// Cached opportunistically (see fetch handler) rather than pre-cached here,
// since a slow/broken CDN shouldn't block installation of the app shell.
const RUNTIME_CACHEABLE_HOSTS = [
  "cdnjs.cloudflare.com",
  "www.gstatic.com"
];

self.addEventListener("install", (event)=>{
  event.waitUntil(
    caches.open(CACHE_VERSION).then(cache => cache.addAll(APP_SHELL)).then(()=> self.skipWaiting())
  );
});

self.addEventListener("activate", (event)=>{
  event.waitUntil(
    caches.keys().then(keys =>
      Promise.all(keys.filter(k => k !== CACHE_VERSION).map(k => caches.delete(k)))
    ).then(()=> self.clients.claim())
  );
});

self.addEventListener("fetch", (event)=>{
  const req = event.request;
  if(req.method !== "GET") return; // never intercept writes

  const url = new URL(req.url);
  const isAppShell = url.origin === self.location.origin;
  const isRuntimeCacheable = RUNTIME_CACHEABLE_HOSTS.includes(url.hostname);
  if(!isAppShell && !isRuntimeCacheable) return;

  // Network-first for the app shell, falling back to the cache when offline.
  // Cache-first for third-party libraries, since their versioned URLs do not change.
  if(isAppShell){
    event.respondWith(
      fetch(req).then(res=>{
        const copy = res.clone();
        caches.open(CACHE_VERSION).then(cache=> cache.put(req, copy));
        return res;
      }).catch(()=> caches.match(req).then(cached => cached || caches.match("./index.html")))
    );
  } else {
    event.respondWith(
      caches.match(req).then(cached => cached || fetch(req).then(res=>{
        const copy = res.clone();
        caches.open(CACHE_VERSION).then(cache=> cache.put(req, copy));
        return res;
      }))
    );
  }
});
