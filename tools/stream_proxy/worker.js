/**
 * Optional Cloudflare Worker proxy template for MiAni.
 *
 * Routes:
 * - GET /proxy?url=<encoded_url>   CORS proxy for Shikimori / Kodik API calls on Web.
 * - GET /resolve?url=<embed_url>   Stream resolution hook returning:
 *   { embedUrl, sources: { "720p": "...", "480p": "..." }, headers: {} }
 *
 * Set ALLOWED_HOSTS to keep the worker locked down to trusted domains.
 */

const ALLOWED_HOSTS = new Set([
  'shikimori.one',
  'kodikapi.com',
  'kodik.info',
  'kodik.biz',
  'kodik.cc',
  'aniqit.com',
]);

function corsHeaders(origin) {
  return {
    'Access-Control-Allow-Origin': origin || '*',
    'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Range',
    'Access-Control-Max-Age': '86400',
  };
}

export default {
  async fetch(request) {
    const reqUrl = new URL(request.url);
    const origin = request.headers.get('Origin') || '*';

    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: corsHeaders(origin) });
    }

    const targetParam = reqUrl.searchParams.get('url');
    if (!targetParam) {
      return new Response(
        JSON.stringify({ error: 'Missing url query parameter' }),
        {
          status: 400,
          headers: {
            'Content-Type': 'application/json',
            ...corsHeaders(origin),
          },
        },
      );
    }

    let target;
    try {
      target = new URL(targetParam);
    } catch {
      return new Response(JSON.stringify({ error: 'Invalid target URL' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json', ...corsHeaders(origin) },
      });
    }

    if (!ALLOWED_HOSTS.has(target.hostname)) {
      return new Response(JSON.stringify({ error: 'Host not allowed' }), {
        status: 403,
        headers: { 'Content-Type': 'application/json', ...corsHeaders(origin) },
      });
    }

    if (reqUrl.pathname === '/proxy') {
      const upstream = await fetch(target.toString(), {
        headers: {
          'User-Agent': 'MiAni-Worker/1.0',
          Accept: request.headers.get('Accept') || '*/*',
        },
      });
      const headers = new Headers(upstream.headers);
      for (const [k, v] of Object.entries(corsHeaders(origin))) {
        headers.set(k, v);
      }
      return new Response(upstream.body, {
        status: upstream.status,
        headers,
      });
    }

    if (reqUrl.pathname === '/resolve') {
      // Extend this handler with your preferred stream extraction logic.
      // By default, it safely returns the embed URL for player fallback.
      return new Response(
        JSON.stringify({
          embedUrl: target.toString(),
          sources: {},
          headers: {},
        }),
        {
          status: 200,
          headers: {
            'Content-Type': 'application/json',
            ...corsHeaders(origin),
          },
        },
      );
    }

    return new Response(JSON.stringify({ status: 'ok', service: 'miani-proxy' }), {
      status: 200,
      headers: { 'Content-Type': 'application/json', ...corsHeaders(origin) },
    });
  },
};
