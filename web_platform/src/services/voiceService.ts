import audioManifestRaw from '../data/generated/audio_manifest.json';

type SpeechRecognitionResultEvent = {
  resultIndex: number;
  results: ArrayLike<{
    isFinal: boolean;
    0: { transcript: string };
  }>;
};

type SpeechRecognitionCtor = new () => {
  lang: string;
  continuous: boolean;
  interimResults: boolean;
  maxAlternatives: number;
  onresult: ((ev: SpeechRecognitionResultEvent) => void) | null;
  onerror: ((ev: { error: string }) => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
};

declare global {
  interface Window {
    SpeechRecognition?: SpeechRecognitionCtor;
    webkitSpeechRecognition?: SpeechRecognitionCtor;
  }
}

interface AudioManifest {
  uk: Record<string, string>;
  us: Record<string, string>;
}

const AUDIO_MANIFEST = audioManifestRaw as AudioManifest;

export interface VoiceConfig {
  accent: 'en-GB' | 'en-US';
  rate: number; // 0.55 .. 1.15 (default 0.80 — calm & clear for learners)
  voiceName: string; // '' = auto Studio Neural Female voice
  geminiApiKey: string;
  proxyUrl?: string;
}

export interface EnglishVoiceOption {
  name: string;
  lang: string;
  quality: 'natural' | 'standard' | 'robotic';
}

const NATURAL_VOICE_KEYWORDS = [
  'natural',
  'neural',
  'online',
  'google uk english',
  'google us english',
  'enhanced',
  'premium',
  'siri',
  'aria',
  'jenny',
  'guy',
  'sonia',
  'libby',
  'ryan',
  'samantha',
  'daniel',
  'serena',
  'karen',
  'moira',
  'ava',
  'allison',
  'zoe',
];

const ROBOTIC_VOICE_KEYWORDS = [
  'espeak',
  'mbrola',
  'festival',
  'speech-dispatcher',
  'eloquence',
  'compact',
  'fred',
  'albert',
  'bad news',
  'bahh',
  'bells',
  'boing',
  'bubbles',
  'cellos',
  'whisper',
  'zarvox',
  'trinoids',
];

let currentConfig: VoiceConfig = {
  accent: 'en-GB',
  rate: 0.8,
  voiceName: '',
  geminiApiKey: '',
  proxyUrl: '',
};

let cachedVoices: SpeechSynthesisVoice[] = [];
let speakTimer: ReturnType<typeof setTimeout> | null = null;
let activeAudio: HTMLAudioElement | null = null;
let playbackGeneration = 0;

const dictionaryAudioCache = new Map<string, string | null>();
const geminiAudioCache = new Map<string, string>();

function refreshVoices(): SpeechSynthesisVoice[] {
  if (typeof window === 'undefined' || !('speechSynthesis' in window)) return [];
  const list = window.speechSynthesis.getVoices();
  if (list.length > 0) cachedVoices = list;
  return cachedVoices;
}

if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
  refreshVoices();
  window.speechSynthesis.addEventListener?.('voiceschanged', refreshVoices);
}

function classifyVoice(v: SpeechSynthesisVoice): 'natural' | 'standard' | 'robotic' {
  const n = v.name.toLowerCase();
  if (ROBOTIC_VOICE_KEYWORDS.some((k) => n.includes(k))) return 'robotic';
  if (NATURAL_VOICE_KEYWORDS.some((k) => n.includes(k)) || !v.localService) {
    return 'natural';
  }
  return 'standard';
}

function scoreVoice(v: SpeechSynthesisVoice, accent: 'en-GB' | 'en-US'): number {
  const lang = v.lang.toLowerCase().replace('_', '-');
  const target = accent.toLowerCase();
  const name = v.name.toLowerCase();

  if (!lang.startsWith('en')) return -1000;

  let score = 0;
  if (lang === target) score += 60;
  else if (lang.startsWith('en-gb') || lang.startsWith('en-us')) score += 30;
  else score += 10;

  const quality = classifyVoice(v);
  if (quality === 'natural') score += 90;
  else if (quality === 'standard') score += 25;
  else score -= 120;

  if (name.includes('natural') || name.includes('neural')) score += 45;
  if (name.includes('google')) score += 35;
  if (name.includes('enhanced') || name.includes('premium')) score += 35;
  if (
    name.includes('aria') ||
    name.includes('sonia') ||
    name.includes('jenny') ||
    name.includes('samantha') ||
    name.includes('daniel')
  ) {
    score += 20;
  }

  return score;
}

function pickBestVoice(
  accent: 'en-GB' | 'en-US',
  preferredName: string,
): { voice: SpeechSynthesisVoice | null; quality: 'natural' | 'standard' | 'robotic' } {
  const voices = refreshVoices();
  if (voices.length === 0) return { voice: null, quality: 'standard' };

  if (preferredName) {
    const exact = voices.find((v) => v.name === preferredName);
    if (exact) return { voice: exact, quality: classifyVoice(exact) };
  }

  const englishVoices = voices.filter((v) => v.lang.toLowerCase().startsWith('en'));
  if (englishVoices.length === 0) return { voice: null, quality: 'standard' };

  englishVoices.sort((a, b) => scoreVoice(b, accent) - scoreVoice(a, accent));
  const best = englishVoices[0];
  return { voice: best, quality: classifyVoice(best) };
}

/**
 * Removes markdown, emojis, and Uzbek parenthetical hints so English TTS
 * reads only crisp, natural English.
 */
export function sanitizeEnglishSpeech(raw: string): string {
  return raw
    .replace(/\((?:O['‘’]zbekcha|Uzbek|Tarjima)[^)]*\)/gi, ' ')
    .replace(/[*_`#~^|]/g, '')
    .replace(/[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]/gu, ' ')
    .replace(/\s*→\s*/g, ', ')
    .replace(/\s+/g, ' ')
    .trim();
}

export function normalizeAudioKey(text: string): string {
  return text
    .trim()
    .toLowerCase()
    .replace(/[’‘`]/g, "'")
    .replace(/[.,!?;:"()[\]*_`#~^|]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function lookupStudioMp3Paths(
  cleanText: string,
  accent: 'en-GB' | 'en-US',
): string[] {
  const bucket = accent === 'en-US' ? AUDIO_MANIFEST.us : AUDIO_MANIFEST.uk;
  const fallbackBucket = accent === 'en-US' ? AUDIO_MANIFEST.uk : AUDIO_MANIFEST.us;

  const fullKey = normalizeAudioKey(cleanText);
  const direct = bucket[fullKey] ?? fallbackBucket[fullKey];
  if (direct) return [`./audio/${direct}`];

  // Try matching multi-sentence strings sentence-by-sentence
  const sentences = cleanText
    .split(/(?<=[.!?])\s+/)
    .map((s) => s.trim())
    .filter(Boolean);
  if (sentences.length > 1) {
    const matchedPaths: string[] = [];
    for (const s of sentences) {
      const k = normalizeAudioKey(s);
      const hit = bucket[k] ?? fallbackBucket[k];
      if (!hit) return [];
      matchedPaths.push(`./audio/${hit}`);
    }
    return matchedPaths;
  }

  return [];
}

/**
 * Maps learner speed setting (0.65 / 0.80 / 0.95) to smooth playbackRate
 * on MP3s that were already synthesized at a calm -10% studio learner pace.
 */
function computeStudioPlaybackRate(rate: number, slow: boolean): number {
  if (slow) return 0.78;
  // 0.65 -> 0.82, 0.80 -> 0.98, 0.95 -> 1.12
  return Math.max(0.7, Math.min(1.25, Number((rate + 0.18).toFixed(2))));
}

function playAudioSequential(
  urls: string[],
  playbackRate: number,
  gen: number,
  onAllFailed: () => void,
): void {
  if (typeof Audio === 'undefined' || urls.length === 0) {
    onAllFailed();
    return;
  }

  let idx = 0;
  const playNext = () => {
    if (gen !== playbackGeneration || idx >= urls.length) return;
    const url = urls[idx++];
    const audio = new Audio(url);
    audio.playbackRate = playbackRate;
    activeAudio = audio;
    audio.onended = () => {
      if (activeAudio === audio) activeAudio = null;
      if (gen === playbackGeneration && idx < urls.length) {
        playNext();
      }
    };
    audio.onerror = () => {
      if (activeAudio === audio) activeAudio = null;
      if (gen === playbackGeneration) onAllFailed();
    };
    void audio.play().catch(() => {
      if (activeAudio === audio) activeAudio = null;
      if (gen === playbackGeneration) onAllFailed();
    });
  };

  playNext();
}

async function fetchProxyStudioAudioUrl(
  text: string,
  accent: 'en-GB' | 'en-US',
  proxyUrl: string,
  slow: boolean,
): Promise<string | null> {
  const base = proxyUrl.replace(/\/+$/, '');
  if (!base) return null;
  const cacheKey = `proxy|${accent}|${slow ? 'slow' : 'norm'}|${text}`;
  const cached = geminiAudioCache.get(cacheKey);
  if (cached) return cached;

  try {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 9000);
    const res = await fetch(`${base}/api/tts`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      signal: controller.signal,
      body: JSON.stringify({ text, accent, slow }),
    });
    clearTimeout(timer);
    if (!res.ok) return null;
    const data = (await res.json()) as { dataUrl?: string };
    if (data.dataUrl) {
      geminiAudioCache.set(cacheKey, data.dataUrl);
      return data.dataUrl;
    }
    return null;
  } catch {
    return null;
  }
}

async function fetchGeminiStudioAudioUrl(
  text: string,
  accent: 'en-GB' | 'en-US',
  apiKey: string,
  slow: boolean,
): Promise<string | null> {
  const key = apiKey.trim();
  if (!key) return null;
  const voice = accent === 'en-GB' ? 'Aoede' : 'Kore';
  const style = slow
    ? 'calm, slow, crystal-clear English teacher pronunciation'
    : 'warm, clear, natural English teacher pronunciation';
  const cacheKey = `${voice}|${slow ? 'slow' : 'norm'}|${text}`;
  const cached = geminiAudioCache.get(cacheKey);
  if (cached) return cached;

  try {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 9000);
    const res = await fetch(
      'https://generativelanguage.googleapis.com/v1beta/interactions',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': key,
        },
        signal: controller.signal,
        body: JSON.stringify({
          model: 'gemini-3.8-flash-lite-tts',
          input: [
            {
              type: 'user_input',
              content: [
                {
                  type: 'text',
                  text,
                  annotations: [{ type: 'speech_metadata', style }],
                },
              ],
            },
          ],
          response_format: { type: 'audio' },
          generation_config: {
            speech_config: [{ voice }],
          },
        }),
      },
    );
    clearTimeout(timer);
    if (!res.ok) return null;
    const data = await res.json();
    const steps: Array<{
      type?: string;
      content?: Array<{ type?: string; data?: string; mime_type?: string }>;
    }> = data?.steps ?? [];
    for (let i = steps.length - 1; i >= 0; i--) {
      if (steps[i].type !== 'model_output') continue;
      const audioPart = (steps[i].content ?? []).find((c) => c.type === 'audio' && c.data);
      if (audioPart?.data) {
        const mime = audioPart.mime_type || 'audio/wav';
        const dataUrl = `data:${mime};base64,${audioPart.data}`;
        geminiAudioCache.set(cacheKey, dataUrl);
        return dataUrl;
      }
    }
    return null;
  } catch {
    return null;
  }
}

async function fetchHumanWordAudioUrl(
  word: string,
  accent: 'en-GB' | 'en-US',
): Promise<string | null> {
  const cleanWord = word.trim().toLowerCase();
  if (!/^[a-z]+(?:-[a-z]+)?$/.test(cleanWord)) return null;
  const cacheKey = `${accent}:${cleanWord}`;
  if (dictionaryAudioCache.has(cacheKey)) {
    return dictionaryAudioCache.get(cacheKey) ?? null;
  }
  try {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 1800);
    const res = await fetch(
      `https://api.dictionaryapi.dev/api/v2/entries/en/${encodeURIComponent(cleanWord)}`,
      { signal: controller.signal },
    );
    clearTimeout(timer);
    if (!res.ok) {
      dictionaryAudioCache.set(cacheKey, null);
      return null;
    }
    const data = (await res.json()) as Array<{
      phonetics?: Array<{ audio?: string }>;
    }>;
    const audios = (data ?? [])
      .flatMap((entry) => entry.phonetics ?? [])
      .map((p) => (p.audio ?? '').trim())
      .filter((u) => u.startsWith('http'));

    if (audios.length === 0) {
      dictionaryAudioCache.set(cacheKey, null);
      return null;
    }

    const preferTag = accent === 'en-GB' ? '-uk' : '-us';
    const picked =
      audios.find((u) => u.toLowerCase().includes(preferTag)) ?? audios[0];
    dictionaryAudioCache.set(cacheKey, picked);
    return picked;
  } catch {
    return null;
  }
}

export const voiceService = {
  setConfig(partial: Partial<VoiceConfig>): void {
    currentConfig = {
      ...currentConfig,
      ...partial,
      rate:
        partial.rate !== undefined
          ? Math.max(0.5, Math.min(1.2, partial.rate))
          : currentConfig.rate,
    };
  },

  getConfig(): VoiceConfig {
    return { ...currentConfig };
  },

  listEnglishVoices(accent: 'en-GB' | 'en-US' = currentConfig.accent): EnglishVoiceOption[] {
    const voices = refreshVoices()
      .filter((v) => v.lang.toLowerCase().startsWith('en'))
      .sort((a, b) => scoreVoice(b, accent) - scoreVoice(a, accent));

    const seen = new Set<string>();
    const options: EnglishVoiceOption[] = [];
    for (const v of voices) {
      if (seen.has(v.name)) continue;
      seen.add(v.name);
      options.push({
        name: v.name,
        lang: v.lang,
        quality: classifyVoice(v),
      });
    }
    return options;
  },

  speak(
    text: string,
    accentOrOpts?:
      | 'en-GB'
      | 'en-US'
      | {
          accent?: 'en-GB' | 'en-US';
          rate?: number;
          voiceName?: string;
          slow?: boolean;
        },
  ): void {
    if (typeof window === 'undefined') return;
    const clean = sanitizeEnglishSpeech(text);
    if (!clean) return;

    const opts =
      typeof accentOrOpts === 'string'
        ? { accent: accentOrOpts }
        : (accentOrOpts ?? {});

    const accent = opts.accent ?? currentConfig.accent;
    const voiceName = opts.voiceName ?? currentConfig.voiceName;
    const baseRate = opts.rate ?? currentConfig.rate;
    const slow = Boolean(opts.slow);
    const studioPlaybackRate = computeStudioPlaybackRate(baseRate, slow);

    this.stopSpeaking();
    const gen = ++playbackGeneration;

    const speakWithBrowserSynth = () => {
      if (gen !== playbackGeneration || !('speechSynthesis' in window)) return;
      try {
        const { voice, quality } = pickBestVoice(accent, voiceName);
        const targetRate = slow ? Math.max(0.55, baseRate * 0.78) : baseRate;
        const adjustedRate =
          quality === 'robotic'
            ? Math.min(targetRate, 0.72)
            : Math.max(0.55, Math.min(1.15, targetRate));
        const pitch = quality === 'robotic' ? 0.94 : 1.0;

        speakTimer = setTimeout(() => {
          if (gen !== playbackGeneration) return;
          const utterance = new SpeechSynthesisUtterance(clean);
          utterance.lang = voice?.lang || accent;
          utterance.rate = adjustedRate;
          utterance.pitch = pitch;
          utterance.volume = 1.0;
          if (voice) utterance.voice = voice;
          window.speechSynthesis.speak(utterance);
        }, 35);
      } catch {
        // Ignore synthesis errors
      }
    };

    // 1. ALWAYS prefer Instant Studio Neural Female MP3 (en-GB-SoniaNeural / en-US-JennyNeural)
    // unless the user explicitly selected a NON-robotic custom browser voice.
    const customVoiceQuality = voiceName
      ? pickBestVoice(accent, voiceName).quality
      : 'robotic';
    const useCustomBrowserVoice = Boolean(voiceName && customVoiceQuality !== 'robotic');

    if (useCustomBrowserVoice) {
      speakWithBrowserSynth();
      return;
    }

    const studioUrls = lookupStudioMp3Paths(clean, accent);
    if (studioUrls.length > 0 && typeof Audio !== 'undefined') {
      playAudioSequential(studioUrls, studioPlaybackRate, gen, () => {
        speakWithBrowserSynth();
      });
      return;
    }

    // 2. Dynamic text with Studio Neural Female TTS (via Gemini API key or secure AI Proxy)
    const activeKey = currentConfig.geminiApiKey.trim();
    const activeProxy = (currentConfig.proxyUrl ?? '').trim();
    if ((activeKey || activeProxy) && typeof Audio !== 'undefined') {
      const fetchAudio = activeKey
        ? fetchGeminiStudioAudioUrl(clean, accent, activeKey, slow)
        : fetchProxyStudioAudioUrl(clean, accent, activeProxy, slow);
      void fetchAudio.then((dataUrl) => {
        if (gen !== playbackGeneration) return;
        if (dataUrl) {
          playAudioSequential([dataUrl], 1.0, gen, () => speakWithBrowserSynth());
          return;
        }
        // Fallback to Dictionary API for single words or browser synth
        if (/^[a-zA-Z]+(?:-[a-zA-Z]+)?$/.test(clean)) {
          void fetchHumanWordAudioUrl(clean, accent).then((dictUrl) => {
            if (gen !== playbackGeneration) return;
            if (dictUrl) {
              playAudioSequential([dictUrl], studioPlaybackRate, gen, speakWithBrowserSynth);
            } else {
              speakWithBrowserSynth();
            }
          });
        } else {
          speakWithBrowserSynth();
        }
      });
      return;
    }

    // 3. Single custom word -> Free Dictionary API real human studio MP3
    if (/^[a-zA-Z]+(?:-[a-zA-Z]+)?$/.test(clean) && typeof Audio !== 'undefined') {
      void fetchHumanWordAudioUrl(clean, accent).then((dictUrl) => {
        if (gen !== playbackGeneration) return;
        if (dictUrl) {
          playAudioSequential([dictUrl], studioPlaybackRate, gen, speakWithBrowserSynth);
        } else {
          speakWithBrowserSynth();
        }
      });
      return;
    }

    // 4. Final offline fallback
    speakWithBrowserSynth();
  },

  stopSpeaking(): void {
    playbackGeneration++;
    if (speakTimer) {
      clearTimeout(speakTimer);
      speakTimer = null;
    }
    if (activeAudio) {
      try {
        activeAudio.pause();
        activeAudio.currentTime = 0;
      } catch {
        // no-op
      }
      activeAudio = null;
    }
    if (typeof window === 'undefined' || !('speechSynthesis' in window)) return;
    try {
      window.speechSynthesis.cancel();
    } catch {
      // no-op
    }
  },

  isSttSupported(): boolean {
    if (typeof window === 'undefined') return false;
    return Boolean(window.SpeechRecognition || window.webkitSpeechRecognition);
  },

  listenOnce(
    accent: 'en-GB' | 'en-US',
    callbacks: {
      onResult: (transcript: string) => void;
      onInterim?: (transcript: string) => void;
      onError?: (err: string) => void;
      onEnd?: () => void;
    },
  ): (() => void) | null {
    if (typeof window === 'undefined') return null;
    const Ctor = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!Ctor) {
      callbacks.onError?.("Brauzeringiz ovozli kiritishni (STT) qo'llab-quvvatlamaydi.");
      return null;
    }

    this.stopSpeaking();

    const recognition = new Ctor();
    recognition.lang = accent;
    recognition.continuous = false;
    recognition.interimResults = true;
    recognition.maxAlternatives = 1;

    let finalTranscript = '';

    recognition.onresult = (event) => {
      let interim = '';
      for (let i = event.resultIndex; i < event.results.length; i++) {
        const res = event.results[i];
        const piece = res[0]?.transcript ?? '';
        if (res.isFinal) {
          finalTranscript += (finalTranscript ? ' ' : '') + piece.trim();
        } else {
          interim += piece;
        }
      }
      if (interim.trim()) {
        callbacks.onInterim?.(
          finalTranscript ? `${finalTranscript} ${interim.trim()}` : interim.trim(),
        );
      }
      if (finalTranscript.trim()) {
        callbacks.onResult(finalTranscript.trim());
        finalTranscript = '';
      }
    };

    recognition.onerror = (event) => {
      const code = event.error;
      const friendly =
        code === 'not-allowed'
          ? 'Mikrofon ruxsati berilmagan. Brauzer sozlamasidan ruxsat bering.'
          : code === 'no-speech'
            ? 'Ovoz eshitilmadi. Mikrofonga yaqinroq va aniqroq gapirib ko‘ring.'
            : code === 'audio-capture'
              ? 'Mikrofon topilmadi.'
              : code === 'aborted'
                ? ''
                : `Ovoz tanish xatoligi (${code})`;
      if (friendly) callbacks.onError?.(friendly);
    };

    recognition.onend = () => {
      callbacks.onEnd?.();
    };

    recognition.start();
    return () => {
      try {
        recognition.stop();
      } catch {
        // no-op
      }
    };
  },
};
