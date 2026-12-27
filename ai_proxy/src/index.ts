export interface Env {
  GEMINI_API_KEY: string;
  ALLOWED_ORIGINS?: string;
}

const MAX_BODY_BYTES = 32_000;
const MODELS = [
  'gemini-3.5-flash-lite',
  'gemini-3.8-flash',
  'gemini-3.6-flash',
  'gemini-2.5-flash',
];

function buildCorsHeaders(request: Request, env: Env): Record<string, string> {
  const origin = request.headers.get('Origin') ?? '';
  const allowedList = (
    env.ALLOWED_ORIGINS ||
    'https://muqimovdavronbek.github.io,http://localhost:5173,http://127.0.0.1:5173'
  )
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);

  const isAllowed =
    !origin ||
    allowedList.includes(origin) ||
    origin.startsWith('http://localhost:') ||
    origin.startsWith('http://127.0.0.1:');

  return {
    'Access-Control-Allow-Origin': isAllowed ? origin || '*' : allowedList[0],
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Access-Control-Max-Age': '86400',
  };
}

function jsonResponse(
  data: unknown,
  status: number,
  cors: Record<string, string>,
): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...cors,
      'Content-Type': 'application/json; charset=utf-8',
    },
  });
}

async function callGeminiChat(
  apiKey: string,
  systemPrompt: string,
  contents: Array<{ role: 'user' | 'model'; parts: Array<{ text: string }> }>,
): Promise<{ text?: string; model?: string; status?: number; error?: string }> {
  const transcriptText = contents
    .map((t) => `${t.role === 'user' ? 'Student' : 'Tutor'}: ${t.parts?.[0]?.text ?? ''}`)
    .join('\n\n');

  let lastStatus = 502;
  let lastErr = 'Unknown error';

  // 1. Try modern Gemini Interactions API first
  for (const model of ['gemini-3.5-flash-lite', 'gemini-3.8-flash']) {
    try {
      const res = await fetch(
        'https://generativelanguage.googleapis.com/v1beta/interactions',
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: JSON.stringify({
            model,
            system_instruction: systemPrompt,
            input: transcriptText,
            generation_config: { max_output_tokens: 900 },
          }),
        },
      );
      if (res.ok) {
        const data = (await res.json()) as {
          steps?: Array<{
            type?: string;
            content?: Array<{ type?: string; text?: string }>;
          }>;
        };
        const text = (data.steps ?? [])
          .filter((s) => s.type === 'model_output')
          .flatMap((s) => s.content ?? [])
          .filter((c) => c.type === 'text' && c.text)
          .map((c) => c.text ?? '')
          .join('\n')
          .trim();
        if (text) return { text, model };
      } else {
        lastStatus = res.status;
        const j = (await res.json().catch(() => null)) as {
          error?: { message?: string };
        } | null;
        lastErr = j?.error?.message ?? `HTTP ${res.status}`;
        if (res.status === 401 || res.status === 403) break;
      }
    } catch (e) {
      lastErr = e instanceof Error ? e.message : 'Network error';
    }
  }

  // 2. Fallback to v1beta generateContent
  for (const model of MODELS) {
    if (lastStatus === 401 || lastStatus === 403) break;
    try {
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
          candidates?: Array<{
            content?: { parts?: Array<{ text?: string }> };
          }>;
        };
        const text = (data.candidates?.[0]?.content?.parts ?? [])
          .map((p) => p.text ?? '')
          .join('\n')
          .trim();
        if (text) return { text, model };
      } else {
        lastStatus = res.status;
        const j = (await res.json().catch(() => null)) as {
          error?: { message?: string };
        } | null;
        lastErr = j?.error?.message ?? `HTTP ${res.status}`;
        if (res.status === 401 || res.status === 403) break;
      }
    } catch (e) {
      lastErr = e instanceof Error ? e.message : 'Network error';
    }
  }

  return { status: lastStatus, error: lastErr };
}

async function callGeminiVocab(
  apiKey: string,
  prompt: string,
): Promise<{ rawJson?: string; status?: number; error?: string }> {
  let lastStatus = 502;
  let lastErr = 'Vocab generation failed';

  for (const model of MODELS) {
    try {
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
          candidates?: Array<{
            content?: { parts?: Array<{ text?: string }> };
          }>;
        };
        const rawJson = data.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
        if (rawJson.trim()) return { rawJson };
      } else {
        lastStatus = res.status;
        const j = (await res.json().catch(() => null)) as {
          error?: { message?: string };
        } | null;
        lastErr = j?.error?.message ?? `HTTP ${res.status}`;
      }
    } catch (e) {
      lastErr = e instanceof Error ? e.message : 'Network error';
    }
  }

  return { status: lastStatus, error: lastErr };
}

async function callGeminiTts(
  apiKey: string,
  text: string,
  accent: string,
  slow: boolean,
): Promise<{ dataUrl?: string; status?: number; error?: string }> {
  const voice = accent === 'en-GB' ? 'Aoede' : 'Kore';
  const style = slow
    ? 'calm, slow, crystal-clear English teacher pronunciation'
    : 'warm, clear, natural English teacher pronunciation';

  try {
    const res = await fetch(
      'https://generativelanguage.googleapis.com/v1beta/interactions',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey,
        },
        body: JSON.stringify({
          model: 'gemini-3.8-flash-lite-tts',
          input: [
            {
              type: 'user_input',
              content: [
                {
                  type: 'text',
                  text: text.slice(0, 500),
                  annotations: [{ type: 'speech_metadata', style }],
                },
              ],
            },
          ],
          response_format: { type: 'audio' },
          generation_config: { speech_config: [{ voice }] },
        }),
      },
    );
    if (!res.ok) {
      return { status: res.status, error: `HTTP ${res.status}` };
    }
    const data = (await res.json()) as {
      steps?: Array<{
        type?: string;
        content?: Array<{ type?: string; data?: string; mime_type?: string }>;
      }>;
    };
    const steps = data.steps ?? [];
    for (let i = steps.length - 1; i >= 0; i--) {
      if (steps[i].type !== 'model_output') continue;
      const audio = (steps[i].content ?? []).find(
        (c) => c.type === 'audio' && c.data,
      );
      if (audio?.data) {
        return {
          dataUrl: `data:${audio.mime_type || 'audio/wav'};base64,${audio.data}`,
        };
      }
    }
    return { status: 502, error: 'No audio in response' };
  } catch (e) {
    return {
      status: 502,
      error: e instanceof Error ? e.message : 'TTS error',
    };
  }
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const cors = buildCorsHeaders(request, env);
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: cors });
    }

    const url = new URL(request.url);
    if (request.method === 'GET' && (url.pathname === '/' || url.pathname === '/health')) {
      return jsonResponse(
        {
          status: 'ok',
          service: 'headway-mastery-ai-proxy',
          configured: Boolean(env.GEMINI_API_KEY),
        },
        200,
        cors,
      );
    }

    if (request.method !== 'POST') {
      return jsonResponse({ error: 'Method not allowed' }, 405, cors);
    }

    const apiKey = (env.GEMINI_API_KEY || '').trim();
    if (!apiKey) {
      return jsonResponse({ error: 'Server GEMINI_API_KEY not configured' }, 503, cors);
    }

    const rawBody = await request.text();
    if (rawBody.length > MAX_BODY_BYTES) {
      return jsonResponse({ error: 'Payload too large' }, 413, cors);
    }

    let body: Record<string, unknown>;
    try {
      body = JSON.parse(rawBody) as Record<string, unknown>;
    } catch {
      return jsonResponse({ error: 'Invalid JSON body' }, 400, cors);
    }

    if (url.pathname === '/api/chat') {
      const systemPrompt = String(body.systemPrompt ?? '');
      const contents = body.contents as Array<{
        role: 'user' | 'model';
        parts: Array<{ text: string }>;
      }>;
      if (!Array.isArray(contents) || contents.length === 0) {
        return jsonResponse({ error: 'Missing contents' }, 400, cors);
      }
      const result = await callGeminiChat(apiKey, systemPrompt, contents);
      if (result.text) {
        return jsonResponse({ text: result.text, model: result.model }, 200, cors);
      }
      return jsonResponse(
        { error: result.error ?? 'AI error' },
        result.status ?? 502,
        cors,
      );
    }

    if (url.pathname === '/api/vocab') {
      const prompt = String(body.prompt ?? '').trim();
      if (!prompt) {
        return jsonResponse({ error: 'Missing prompt' }, 400, cors);
      }
      const result = await callGeminiVocab(apiKey, prompt);
      if (result.rawJson) {
        return jsonResponse({ rawJson: result.rawJson }, 200, cors);
      }
      return jsonResponse(
        { error: result.error ?? 'Vocab AI error' },
        result.status ?? 502,
        cors,
      );
    }

    if (url.pathname === '/api/tts') {
      const text = String(body.text ?? '').trim();
      const accent = String(body.accent ?? 'en-GB');
      const slow = Boolean(body.slow);
      if (!text) {
        return jsonResponse({ error: 'Missing text' }, 400, cors);
      }
      const result = await callGeminiTts(apiKey, text, accent, slow);
      if (result.dataUrl) {
        return jsonResponse({ dataUrl: result.dataUrl }, 200, cors);
      }
      return jsonResponse(
        { error: result.error ?? 'TTS error' },
        result.status ?? 502,
        cors,
      );
    }

    return jsonResponse({ error: 'Not found' }, 404, cors);
  },
};
