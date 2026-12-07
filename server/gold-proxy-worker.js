// Optional Cloudflare Worker: keeps the goldApi.dev key out of the app and caches the
// price so thousands of users share a handful of upstream requests (free plan = 100/hour
// for the whole account). Stateless: it stores no user data and does not read request bodies.
//
// Deploy:  wrangler secret put GOLD_API_KEY   then   wrangler deploy
// App:     --dart-define=GOLD_API_BASE_URL=https://<your-worker>.workers.dev/api/v1
export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (request.method !== 'GET' || url.pathname !== '/api/v1/karat') {
      return new Response('Not found', { status: 404 });
    }
    const cache = caches.default;
    const cacheKey = new Request('https://cache.mizan.local/karat-usd');
    const hit = await cache.match(cacheKey);
    if (hit) return hit;

    const upstream = await fetch('https://goldapi.dev/api/v1/karat?currency=USD', {
      headers: { 'X-API-Key': env.GOLD_API_KEY, Accept: 'application/json' },
    });
    const res = new Response(upstream.body, {
      status: upstream.status,
      headers: {
        'Content-Type': 'application/json',
        'Cache-Control': upstream.ok ? 'public, max-age=900' : 'no-store',
      },
    });
    if (upstream.ok) ctx.waitUntil(cache.put(cacheKey, res.clone()));
    return res;
  },
};
