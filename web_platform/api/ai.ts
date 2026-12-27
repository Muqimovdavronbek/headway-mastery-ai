export const config = {
  runtime: 'edge',
};

const MODELS = [
  'gemini-3.5-flash-lite',
  'gemini-3.8-flash',
  'gemini-3.6-flash',
  'gemini-2.5-flash',
];

function corsHeaders(req: Request): Record<string, string> {
  const origin = req.headers.get('origin') ?? '*';
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
  };
}

export default async function handler(req: Request): Promise<Response> {
  const cors = corsHeaders(req);
  if (req.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: cors });
  }

  const apiKey = (process.env.GEMINI_API_KEY || '').trim();
  if (req.method === 'GET') {
    return new Response(
      JSON.stringify({ status: 'ok', configured: Boolean(apiKey) }),
      { status: 200, headers: { ...cors, 'Content-Type': 'application/json' } },
    );
  }

  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...cors, 'Content-Type': 'application/json' },
    });
  }

  if (!apiKey) {
    return new Response(
      JSON.stringify({ error: 'GEMINI_API_KEY not configured on server' }),
      { status: 503, headers: { ...cors, 'Content-Type': 'application/json' } },
    );
  }

  const body = (await req.json().catch(() => ({}))) as Record<string, unknown>;
  const action = String(body.action ?? 'chat');

  if (action === 'vocab') {
    const prompt = String(body.prompt ?? '').trim();
    for (const model of MODELS) {
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: JSON.stringify({
            contents: [{ role: 'user', parts: [{ text: prompt }] }],
            generationConfig: { responseMimeType: 'application/json' },
          }),
        },
      );
      if (res.ok) {
        const data = (await res.json()) as {
          candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
        };
        const rawJson = data.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
        if (rawJson.trim()) {
          return new Response(JSON.stringify({ rawJson }), {
            status: 200,
            headers: { ...cors, 'Content-Type': 'application/json' },
          });
        }
      }
    }
    return new Response(JSON.stringify({ error: 'Vocab generation failed' }), {
      status: 502,
      headers: { ...cors, 'Content-Type': 'application/json' },
    });
  }

  const systemPrompt = String(body.systemPrompt ?? '');
  const contents = (body.contents ?? []) as Array<{
    role: 'user' | 'model';
    parts: Array<{ text: string }>;
  }>;

  let lastStatus = 502;
  let lastErr = 'AI request failed';

  for (const model of MODELS) {
    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey,
        },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: systemPrompt }] },
          contents,
          generationConfig: { maxOutputTokens: 900 },
        }),
      },
    );
    if (res.ok) {
      const data = (await res.json()) as {
        candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
      };
      const text = (data.candidates?.[0]?.content?.parts ?? [])
        .map((p) => p.text ?? '')
        .join('\n')
        .trim();
      if (text) {
        return new Response(JSON.stringify({ text, model }), {
          status: 200,
          headers: { ...cors, 'Content-Type': 'application/json' },
        });
      }
    } else {
      lastStatus = res.status;
      const errJson = (await res.json().catch(() => null)) as {
        error?: { message?: string };
      } | null;
      lastErr = errJson?.error?.message ?? `HTTP ${res.status}`;
      if (res.status === 401 || res.status === 403) break;
    }
  }

  return new Response(JSON.stringify({ error: lastErr }), {
    status: lastStatus,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });
}
