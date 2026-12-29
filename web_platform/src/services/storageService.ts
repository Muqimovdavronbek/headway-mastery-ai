import type {
  AiChatMessage,
  MistakeItem,
  UserProgressState,
  VocabCard,
} from '../types';

const KEYS = {
  progress: 'headway_mastery_progress_v1',
  vocab: 'headway_mastery_vocab_v1',
  mistakes: 'headway_mastery_mistakes_v1',
  chat: 'headway_mastery_chat_v1',
} as const;

export const DEFAULT_USER_PROGRESS: UserProgressState = {
  totalXp: 0,
  streakDays: 1,
  activeDates: [],
  topicProgress: {},
  freeExploreMode: false,
  isDarkMode: true,
  geminiApiKey: '',
  ttsAccent: 'en-GB',
  ttsRate: 0.8,
  ttsVoiceName: '',
  reminderSettings: {
    enabled: true,
    persistentNaggingEnabled: true,
    morningTime: '08:00',
    middayTime: '13:00',
    eveningTime: '18:00',
    reviewTime: '20:30',
  },
  lastProactiveDate: '',
  celebratedMissionDay: 0,
  completedReadingIds: [],
  portfolioRatings: {},
};

function safeRead<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    if (!raw) return fallback;
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

function safeWrite<T>(key: string, value: T): void {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch {
    // Ignore quota errors
  }
}

export const storageService = {
  loadProgress(): UserProgressState {
    const loaded = safeRead<Partial<UserProgressState>>(KEYS.progress, {});
    return {
      ...DEFAULT_USER_PROGRESS,
      ...loaded,
      reminderSettings: {
        ...DEFAULT_USER_PROGRESS.reminderSettings,
        ...(loaded.reminderSettings ?? {}),
      },
      topicProgress: loaded.topicProgress ?? {},
      activeDates: loaded.activeDates ?? [],
      completedReadingIds: loaded.completedReadingIds ?? [],
      portfolioRatings: loaded.portfolioRatings ?? {},
    };
  },
  saveProgress(state: UserProgressState): void {
    safeWrite(KEYS.progress, state);
  },

  loadVocab(): VocabCard[] | null {
    return safeRead<VocabCard[] | null>(KEYS.vocab, null);
  },
  saveVocab(cards: VocabCard[]): void {
    safeWrite(KEYS.vocab, cards);
  },

  loadMistakes(): MistakeItem[] {
    return safeRead<MistakeItem[]>(KEYS.mistakes, []);
  },
  saveMistakes(items: MistakeItem[]): void {
    safeWrite(KEYS.mistakes, items);
  },

  loadChat(): AiChatMessage[] {
    return safeRead<AiChatMessage[]>(KEYS.chat, []);
  },
  saveChat(messages: AiChatMessage[]): void {
    safeWrite(KEYS.chat, messages);
  },

  exportAllBackup(): string {
    return JSON.stringify(
      {
        version: 1,
        exportedAt: new Date().toISOString(),
        progress: this.loadProgress(),
        vocab: this.loadVocab(),
        mistakes: this.loadMistakes(),
        chat: this.loadChat(),
      },
      null,
      2,
    );
  },

  importAllBackup(jsonStr: string): boolean {
    try {
      const parsed = JSON.parse(jsonStr);
      if (parsed.progress) this.saveProgress(parsed.progress);
      if (Array.isArray(parsed.vocab)) this.saveVocab(parsed.vocab);
      if (Array.isArray(parsed.mistakes)) this.saveMistakes(parsed.mistakes);
      if (Array.isArray(parsed.chat)) this.saveChat(parsed.chat);
      return true;
    } catch {
      return false;
    }
  },
};
