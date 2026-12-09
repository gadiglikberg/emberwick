// Lets the home screen app (iPhone, Android Chrome) start without internet.
// Pages are fetched fresh when online and fall back to the saved copy offline.
const C = 'emberwick-v1';
self.addEventListener('install', e => {
  e.waitUntil(caches.open(C).then(c => c.addAll(['./', 'icons/icon-180.png', 'icons/admin-180.png'])));
  self.skipWaiting();
});
self.addEventListener('activate', e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.filter(k => k !== C).map(k => caches.delete(k)))).then(() => self.clients.claim())));
const keep = (req, res) => { if (res.ok || res.type === 'opaque') { const cp = res.clone(); caches.open(C).then(c => c.put(req, cp)); } return res; };
self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET') return;
  if (r.mode === 'navigate') {
    // Every page address (?app=1, ?app=1&admin=1, ...) is the same game file
    e.respondWith(fetch(r).then(res => keep('./', res)).catch(() => caches.match('./')));
    return;
  }
  const u = new URL(r.url);
  if (u.origin !== location.origin && !/^fonts\.(googleapis|gstatic)\.com$/.test(u.hostname)) return;
  e.respondWith(caches.match(r).then(hit => {
    const net = fetch(r).then(res => keep(r, res)).catch(() => hit);
    return hit || net;
  }));
});
