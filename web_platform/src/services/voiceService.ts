type SpeechRecognitionCtor = new () => {
  lang: string;
  interimResults: boolean;
  maxAlternatives: number;
  onresult: ((ev: { results: ArrayLike<ArrayLike<{ transcript: string }>> }) => void) | null;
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

export const voiceService = {
  speak(text: string, accent: 'en-GB' | 'en-US' = 'en-GB'): void {
    if (typeof window === 'undefined' || !('speechSynthesis' in window)) return;
    const clean = text.trim();
    if (!clean) return;
    try {
      window.speechSynthesis.cancel();
      const utterance = new SpeechSynthesisUtterance(clean);
      utterance.lang = accent;
      utterance.rate = 0.94;
      const voices = window.speechSynthesis.getVoices();
      const matched =
        voices.find((v) => v.lang.toLowerCase() === accent.toLowerCase()) ||
        voices.find((v) => v.lang.toLowerCase().startsWith('en'));
      if (matched) utterance.voice = matched;
      window.speechSynthesis.speak(utterance);
    } catch {
      // Ignore synthesis errors in restricted environments
    }
  },

  stopSpeaking(): void {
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
    const recognition = new Ctor();
    recognition.lang = accent;
    recognition.interimResults = false;
    recognition.maxAlternatives = 1;
    recognition.onresult = (event) => {
      const transcript = event.results?.[0]?.[0]?.transcript ?? '';
      if (transcript.trim()) callbacks.onResult(transcript.trim());
    };
    recognition.onerror = (event) => {
      callbacks.onError?.(event.error || 'Ovoz tanishda xatolik');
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
