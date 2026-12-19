/* Mendeleev PWA offline service worker.
 * The build pipeline enables --web-content-hash and copies the full Flutter
 * precache manifest, including the locally bundled rendering engine.
 */
const CACHE_PREFIX = "mendeleev-web-";
const META_CACHE = "mendeleev-web-meta";
const ACTIVE_CACHE_KEY = new URL("__mendeleev_active_cache__", self.registration.scope).href;

async function readActiveCacheName() {
  const meta = await caches.open(META_CACHE);
  const marker = await meta.match(ACTIVE_CACHE_KEY);
  return marker ? marker.text() : null;
}

self.addEventListener("install", (event) => {
  event.waitUntil((async () => {
    const scope = self.registration.scope;
    const manifestUrl = new URL("precache_manifest.json", scope);

    const response = await fetch(manifestUrl, { cache: "no-store" });
    if (!response.ok) {
      throw new Error("Unable to load Flutter precache_manifest.json");
    }

    const manifest = await response.json();
    if (!Array.isArray(manifest.entries)) {
      throw new Error("Invalid Flutter precache manifest");
    }

    const signature = manifest.entries
      .map((entry) => `${entry.url}:${entry.hash}`)
      .join("|");

    const digest = await crypto.subtle.digest(
      "SHA-256",
      new TextEncoder().encode(signature)
    );

    const version = Array.from(new Uint8Array(digest))
      .map((byte) => byte.toString(16).padStart(2, "0"))
      .join("")
      .slice(0, 16);

    const cacheName = CACHE_PREFIX + version;
    const cache = await caches.open(cacheName);

    const urls = manifest.entries.map(
      (entry) => new URL(entry.url, scope).href
    );

    // Always retain the app shell for offline navigation.
    urls.push(new URL("index.html", scope).href);

    await cache.addAll([...new Set(urls)]);

    const meta = await caches.open(META_CACHE);
    await meta.put(ACTIVE_CACHE_KEY, new Response(cacheName));

    await self.skipWaiting();
  })());
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const activeCache = await readActiveCacheName();
    const keys = await caches.keys();

    await Promise.all(
      keys
        .filter((key) =>
          key.startsWith(CACHE_PREFIX) && key !== activeCache
        )
        .map((key) => caches.delete(key))
    );

    await self.clients.claim();
  })());
});

self.addEventListener("fetch", (event) => {
  const request = event.request;

  if (request.method !== "GET") return;

  const requestUrl = new URL(request.url);
  if (requestUrl.origin !== self.location.origin) return;

  event.respondWith((async () => {
    const cacheName = await readActiveCacheName();
    const cache = cacheName ? await caches.open(cacheName) : null;

    const cached = cache ? await cache.match(request) : null;
    if (cached) return cached;

    try {
      const networkResponse = await fetch(request);

      if (cache && networkResponse.ok && networkResponse.type === "basic") {
        await cache.put(request, networkResponse.clone());
      }

      return networkResponse;
    } catch (error) {
      if (cache) {
        const fallback = await cache.match(request);
        if (fallback) return fallback;

        if (request.mode === "navigate") {
          const appShell = await cache.match(
            new URL("index.html", self.registration.scope).href
          );
          if (appShell) return appShell;
        }
      }

      return new Response("Offline: this resource is not cached yet.", {
        status: 503,
        statusText: "Service Unavailable",
        headers: { "Content-Type": "text/plain; charset=utf-8" }
      });
    }
  })());
});
