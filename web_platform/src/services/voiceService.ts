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

export interface VoiceConfig {
  accent: 'en-GB' | 'en-US';
  rate: number; // 0.55 .. 1.15 (default 0.80 — calm & clear for learners)
  voiceName: string; // '' = auto select best natural voice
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
};

let cachedVoices: SpeechSynthesisVoice[] = [];
let speakTimer: ReturnType<typeof setTimeout> | null = null;
let activeAudio: HTMLAudioElement | null = null;
const dictionaryAudioCache = new Map<string, string | null>();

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
    const timer = setTimeout(() => controller.abort(), 1600);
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

  // Extra preference for top neural voices
  if (name.includes('natural') || name.includes('neural')) score += 45;
  if (name.includes('google')) score += 35;
  if (name.includes('enhanced') || name.includes('premium')) score += 35;
  if (name.includes('aria') || name.includes('sonia') || name.includes('jenny') || name.includes('samantha') || name.includes('daniel')) {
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
 * Removes markdown, emojis, and Uzbek parenthetical hints so the English TTS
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
    if (typeof window === 'undefined' || !('speechSynthesis' in window)) return;
    const clean = sanitizeEnglishSpeech(text);
    if (!clean) return;

    const opts =
      typeof accentOrOpts === 'string'
        ? { accent: accentOrOpts }
        : (accentOrOpts ?? {});

    const accent = opts.accent ?? currentConfig.accent;
    const voiceName = opts.voiceName ?? currentConfig.voiceName;
    let rate = opts.rate ?? currentConfig.rate;
    if (opts.slow) {
      rate = Math.max(0.55, Number((rate * 0.78).toFixed(2)));
    }

    try {
      this.stopSpeaking();

      const { voice, quality } = pickBestVoice(accent, voiceName);
      // Robotic local synthesizers (like eSpeak) sound much harsher when fast
      const adjustedRate =
        quality === 'robotic' ? Math.min(rate, 0.74) : Math.max(0.55, Math.min(1.15, rate));
      const pitch = quality === 'robotic' ? 0.94 : 1.0;

      const speakWithSynth = () => {
        speakTimer = setTimeout(() => {
          const utterance = new SpeechSynthesisUtterance(clean);
          utterance.lang = voice?.lang || accent;
          utterance.rate = adjustedRate;
          utterance.pitch = pitch;
          utterance.volume = 1.0;
          if (voice) utterance.voice = voice;
          window.speechSynthesis.speak(utterance);
        }, 35);
      };

      // For single English words, try real studio-recorded human pronunciation first
      const isSingleWord = /^[a-zA-Z]+(?:-[a-zA-Z]+)?$/.test(clean);
      if (isSingleWord && typeof Audio !== 'undefined') {
        void fetchHumanWordAudioUrl(clean, accent).then((audioUrl) => {
          if (!audioUrl) {
            speakWithSynth();
            return;
          }
          try {
            const audio = new Audio(audioUrl);
            audio.playbackRate = opts.slow
              ? Math.max(0.68, Math.min(0.85, rate))
              : Math.max(0.82, Math.min(1.1, rate + 0.12));
            activeAudio = audio;
            audio.onended = () => {
              if (activeAudio === audio) activeAudio = null;
            };
            audio.onerror = () => {
              if (activeAudio === audio) activeAudio = null;
              speakWithSynth();
            };
            void audio.play().catch(() => {
              if (activeAudio === audio) activeAudio = null;
              speakWithSynth();
            });
          } catch {
            speakWithSynth();
          }
        });
        return;
      }

      speakWithSynth();
    } catch {
      // Ignore synthesis errors in restricted environments
    }
  },

  stopSpeaking(): void {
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

    // Stop TTS so the microphone doesn't record the app's own voice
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
