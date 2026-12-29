import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from 'react';
import {
  TOPICS,
  TOTAL_DAYS,
  TOTAL_TOPICS,
  getTopicById,
  getTopicsByDay,
} from '../data/curriculum';
import { buildInitialVocabDeck } from '../data/vocab';
import {
  ROLEPLAY_SCENARIOS,
  buildProactiveGreeting,
  generateTopicVocabWithAi,
  sendAiTutorMessage,
} from '../services/aiTutorService';
import { storageService } from '../services/storageService';
import { voiceService } from '../services/voiceService';
import type {
  AiChatMessage,
  AiChatMode,
  MistakeCategory,
  MistakeItem,
  ReminderSettings,
  RoadmapMetrics,
  RoleplayScenario,
  TopicModel,
  TopicProgress,
  UserProgressState,
  VocabCard,
} from '../types';
import { reviewSm2, SM2_DEFAULT_EASE_FACTOR } from '../utils/sm2';

export function todayDateKey(d = new Date()): string {
  const y = d.getFullYear().toString().padStart(4, '0');
  const m = (d.getMonth() + 1).toString().padStart(2, '0');
  const day = d.getDate().toString().padStart(2, '0');
  return `${y}-${m}-${day}`;
}

function makeId(): string {
  if (typeof crypto !== 'undefined' && 'randomUUID' in crypto) {
    return crypto.randomUUID();
  }
  return `${Date.now()}_${Math.random().toString(36).slice(2, 10)}`;
}

export function getTopicProgress(
  state: UserProgressState,
  topicId: number,
): TopicProgress {
  return (
    state.topicProgress[topicId] ?? {
      topicId,
      watchedVideoIds: [],
      vocabCleared: false,
      grammarCleared: false,
      sentenceCleared: false,
      notes: '',
      completedAt: null,
    }
  );
}

export function hasWatchedAllVideos(
  tp: TopicProgress,
  topicVideoIds: string[],
): boolean {
  if (topicVideoIds.length === 0) return true;
  return topicVideoIds.every((id) => tp.watchedVideoIds.includes(id));
}

export function getTopicStarCount(tp: TopicProgress): number {
  let stars = 0;
  if (tp.watchedVideoIds.length > 0) stars++;
  if (tp.vocabCleared) stars++;
  if (tp.grammarCleared || tp.sentenceCleared) stars++;
  return stars;
}

export function isTopicCompleted(
  tp: TopicProgress,
  topicVideoIds: string[],
): boolean {
  if (tp.completedAt) return true;
  return (
    hasWatchedAllVideos(tp, topicVideoIds) &&
    (tp.vocabCleared || tp.grammarCleared || tp.sentenceCleared)
  );
}

function calculateStreak(dates: string[]): number {
  const set = new Set(dates);
  if (set.size === 0) return 1;
  let streak = 0;
  const cursor = new Date();
  while (true) {
    const key = todayDateKey(cursor);
    if (set.has(key)) {
      streak++;
      cursor.setDate(cursor.getDate() - 1);
    } else {
      break;
    }
  }
  return streak === 0 ? 1 : streak;
}

export function computeRoadmapMetrics(state: UserProgressState): RoadmapMetrics {
  const completedTopicIds = new Set<number>();
  for (const topic of TOPICS) {
    const tp = getTopicProgress(state, topic.id);
    if (isTopicCompleted(tp, topic.videoIds)) {
      completedTopicIds.add(topic.id);
    }
  }

  let currentDay = TOTAL_DAYS;
  for (let day = 1; day <= TOTAL_DAYS; day++) {
    const dayTopics = getTopicsByDay(day);
    const allDone = dayTopics.every((t) => completedTopicIds.has(t.id));
    if (!allDone) {
      currentDay = day;
      break;
    }
  }

  const todayTopics = getTopicsByDay(currentDay);
  const completedTodayCount = todayTopics.filter((t) =>
    completedTopicIds.has(t.id),
  ).length;
  const isTodayMissionComplete =
    todayTopics.length > 0 && completedTodayCount === todayTopics.length;

  return {
    completedCount: completedTopicIds.size,
    currentDay,
    todayTopics,
    completedTodayCount,
    isTodayMissionComplete,
    completedTopicIds,
  };
}

export interface ToastNotice {
  id: string;
  message: string;
  tone?: 'emerald' | 'amber' | 'rose' | 'indigo';
}

interface AppContextValue {
  progress: UserProgressState;
  metrics: RoadmapMetrics;
  vocab: VocabCard[];
  mistakes: MistakeItem[];
  chatMessages: AiChatMessage[];
  chatMode: AiChatMode;
  roleplayScenario: RoleplayScenario;
  focusedTopicId: number | null;
  isSendingChat: boolean;
  celebrationDay: number | null;
  dismissCelebration: () => void;
  playlistsOpen: boolean;
  setPlaylistsOpen: (open: boolean) => void;
  toasts: ToastNotice[];
  showToast: (message: string, tone?: ToastNotice['tone']) => void;

  // Progress actions
  isTopicUnlocked: (topicId: number) => boolean;
  addXp: (xp: number) => void;
  toggleVideoWatched: (topicId: number, videoId: string) => boolean;
  markPracticeCleared: (opts: {
    topicId: number;
    vocab?: boolean;
    grammar?: boolean;
    sentence?: boolean;
    xpReward?: number;
  }) => void;
  toggleTopicCompleted: (topicId: number) => void;
  saveTopicNote: (topicId: number, note: string) => void;
  markReadingCompleted: (readingId: string, topicId: number) => void;
  ratePortfolioItem: (itemId: string, rating: number) => void;
  setFreeExploreMode: (enabled: boolean) => void;
  setDarkMode: (dark: boolean) => void;
  setGeminiApiKey: (key: string) => void;
  setTtsAccent: (accent: 'en-GB' | 'en-US') => void;
  setTtsRate: (rate: number) => void;
  setTtsVoiceName: (voiceName: string) => void;
  updateReminderSettings: (settings: ReminderSettings) => void;

  // Vocab actions
  reviewVocabCard: (cardId: string, quality: number) => void;
  addCustomWord: (input: {
    word: string;
    translationUz: string;
    exampleEn: string;
    exampleUz: string;
    book: number;
    topicId: number;
    partOfSpeech?: string;
    phonetic?: string;
  }) => void;
  generateAiWordsForTopic: (topic: TopicModel) => Promise<number>;
  deleteCustomWord: (id: string) => void;

  // Mistakes actions
  addMistake: (input: {
    category: MistakeCategory;
    topicId: number;
    prompt: string;
    correctAnswer: string;
    userAnswer: string;
    explanationUz: string;
  }) => void;
  removeMistake: (id: string) => void;
  clearMistakes: () => void;

  // AI Tutor actions
  ensureProactiveCheckIn: () => void;
  setChatMode: (mode: AiChatMode) => void;
  selectRoleplayScenario: (scenario: RoleplayScenario) => void;
  startNewPractice: (opts?: {
    mode?: AiChatMode;
    scenario?: RoleplayScenario;
    topicId?: number | null;
  }) => void;
  sendChatMessage: (text: string) => Promise<void>;
  clearChat: () => void;

  // Backup/Restore
  reloadFromStorage: () => void;
}

const AppContext = createContext<AppContextValue | null>(null);

export const AppProvider: React.FC<{ children: React.ReactNode }> = ({
  children,
}) => {
  const [progress, setProgress] = useState<UserProgressState>(() => {
    const loaded = storageService.loadProgress();
    const today = todayDateKey();
    if (!loaded.activeDates.includes(today)) {
      const updatedDates = [...loaded.activeDates, today];
      const next: UserProgressState = {
        ...loaded,
        activeDates: updatedDates,
        streakDays: calculateStreak(updatedDates),
      };
      storageService.saveProgress(next);
      return next;
    }
    return loaded;
  });

  const [vocab, setVocab] = useState<VocabCard[]>(() => {
    const seeded = buildInitialVocabDeck();
    const saved = storageService.loadVocab();
    if (saved && saved.length > 0) {
      // Auto-merge newly added Headway 5e seed cards without losing SM-2 progress
      const existingIds = new Set(saved.map((c) => c.id));
      const existingWordKeys = new Set(
        saved.map((c) => `${c.word.toLowerCase()}__${c.book}`),
      );
      const additions = seeded.filter(
        (c) =>
          !existingIds.has(c.id) &&
          !existingWordKeys.has(`${c.word.toLowerCase()}__${c.book}`),
      );
      if (additions.length > 0) {
        const merged = [...saved, ...additions];
        storageService.saveVocab(merged);
        return merged;
      }
      return saved;
    }
    storageService.saveVocab(seeded);
    return seeded;
  });

  const [mistakes, setMistakes] = useState<MistakeItem[]>(() =>
    storageService.loadMistakes(),
  );

  const [chatMessages, setChatMessages] = useState<AiChatMessage[]>(() =>
    storageService.loadChat(),
  );
  const [chatMode, setChatModeState] = useState<AiChatMode>('tutor');
  const [roleplayScenario, setRoleplayScenario] = useState<RoleplayScenario>(
    ROLEPLAY_SCENARIOS[0],
  );
  const [focusedTopicId, setFocusedTopicId] = useState<number | null>(null);
  const [isSendingChat, setIsSendingChat] = useState(false);

  const [celebrationDay, setCelebrationDay] = useState<number | null>(null);
  const [playlistsOpen, setPlaylistsOpen] = useState(false);
  const [toasts, setToasts] = useState<ToastNotice[]>([]);

  const metrics = useMemo(() => computeRoadmapMetrics(progress), [progress]);

  // Sync HTML dark class
  useEffect(() => {
    const html = document.documentElement;
    if (progress.isDarkMode) {
      html.classList.add('dark');
      html.classList.remove('light');
    } else {
      html.classList.remove('dark');
      html.classList.add('light');
    }
  }, [progress.isDarkMode]);

  // Sync TTS voice config globally
  useEffect(() => {
    voiceService.setConfig({
      accent: progress.ttsAccent,
      rate: progress.ttsRate ?? 0.8,
      voiceName: progress.ttsVoiceName ?? '',
      geminiApiKey: progress.geminiApiKey ?? '',
    });
  }, [
    progress.ttsAccent,
    progress.ttsRate,
    progress.ttsVoiceName,
    progress.geminiApiKey,
  ]);

  const showToast = useCallback(
    (message: string, tone: ToastNotice['tone'] = 'emerald') => {
      const id = makeId();
      setToasts((prev) => [...prev.slice(-2), { id, message, tone }]);
      setTimeout(() => {
        setToasts((prev) => prev.filter((t) => t.id !== id));
      }, 3400);
    },
    [],
  );

  const updateProgress = useCallback(
    (
      updater: (prev: UserProgressState) => UserProgressState,
      checkMissionCompletion = false,
    ) => {
      setProgress((prev) => {
        const beforeMetrics = checkMissionCompletion
          ? computeRoadmapMetrics(prev)
          : null;
        let next = updater(prev);
        const today = todayDateKey();
        if (!next.activeDates.includes(today)) {
          const updatedDates = [...next.activeDates, today];
          next = {
            ...next,
            activeDates: updatedDates,
            streakDays: calculateStreak(updatedDates),
          };
        }

        if (beforeMetrics) {
          const afterMetrics = computeRoadmapMetrics(next);
          const dayBefore = beforeMetrics.currentDay;
          const beforeTopics = getTopicsByDay(dayBefore);
          const wasDone = beforeTopics.every((t) =>
            beforeMetrics.completedTopicIds.has(t.id),
          );
          const nowDone = beforeTopics.every((t) =>
            afterMetrics.completedTopicIds.has(t.id),
          );
          if (!wasDone && nowDone && next.celebratedMissionDay !== dayBefore) {
            next = {
              ...next,
              celebratedMissionDay: dayBefore,
              totalXp: next.totalXp + 100,
            };
            setTimeout(() => setCelebrationDay(dayBefore), 120);
          }
        }

        storageService.saveProgress(next);
        return next;
      });
    },
    [],
  );

  const isTopicUnlocked = useCallback(
    (topicId: number): boolean => {
      if (progress.freeExploreMode || topicId <= 1) return true;
      if (metrics.completedTopicIds.has(topicId)) return true;
      const topic = getTopicById(topicId);
      if (topic.day <= metrics.currentDay) return true;
      return metrics.completedTopicIds.has(topicId - 1);
    },
    [progress.freeExploreMode, metrics],
  );

  const addXp = useCallback(
    (xp: number) => {
      if (xp <= 0) return;
      updateProgress((prev) => ({ ...prev, totalXp: prev.totalXp + xp }));
    },
    [updateProgress],
  );

  const toggleVideoWatched = useCallback(
    (topicId: number, videoId: string): boolean => {
      let added = false;
      updateProgress((prev) => {
        const topic = getTopicById(topicId);
        const current = getTopicProgress(prev, topicId);
        const exists = current.watchedVideoIds.includes(videoId);
        const watchedVideoIds = exists
          ? current.watchedVideoIds.filter((id) => id !== videoId)
          : [...current.watchedVideoIds, videoId];
        added = !exists;

        let completedAt = current.completedAt;
        if (
          hasWatchedAllVideos(
            { ...current, watchedVideoIds },
            topic.videoIds,
          ) &&
          !completedAt &&
          (current.vocabCleared ||
            current.grammarCleared ||
            current.sentenceCleared)
        ) {
          completedAt = new Date().toISOString();
        }

        return {
          ...prev,
          totalXp: added ? prev.totalXp + 25 : prev.totalXp,
          topicProgress: {
            ...prev.topicProgress,
            [topicId]: { ...current, watchedVideoIds, completedAt },
          },
        };
      }, true);
      return added;
    },
    [updateProgress],
  );

  const markPracticeCleared = useCallback(
    ({
      topicId,
      vocab: vocabDone = false,
      grammar = false,
      sentence = false,
      xpReward = 35,
    }: {
      topicId: number;
      vocab?: boolean;
      grammar?: boolean;
      sentence?: boolean;
      xpReward?: number;
    }) => {
      updateProgress((prev) => {
        const topic = getTopicById(topicId);
        const current = getTopicProgress(prev, topicId);
        const updated: TopicProgress = {
          ...current,
          vocabCleared: vocabDone ? true : current.vocabCleared,
          grammarCleared: grammar ? true : current.grammarCleared,
          sentenceCleared: sentence ? true : current.sentenceCleared,
        };
        if (
          hasWatchedAllVideos(updated, topic.videoIds) &&
          !updated.completedAt
        ) {
          updated.completedAt = new Date().toISOString();
        }
        return {
          ...prev,
          totalXp: prev.totalXp + xpReward,
          topicProgress: {
            ...prev.topicProgress,
            [topicId]: updated,
          },
        };
      }, true);
    },
    [updateProgress],
  );

  const toggleTopicCompleted = useCallback(
    (topicId: number) => {
      updateProgress((prev) => {
        const topic = getTopicById(topicId);
        const current = getTopicProgress(prev, topicId);
        const alreadyDone = isTopicCompleted(current, topic.videoIds);
        const updated: TopicProgress = alreadyDone
          ? { ...current, completedAt: null, watchedVideoIds: [] }
          : {
              ...current,
              watchedVideoIds: [...topic.videoIds],
              completedAt: new Date().toISOString(),
            };
        return {
          ...prev,
          totalXp: alreadyDone ? prev.totalXp : prev.totalXp + 50,
          topicProgress: {
            ...prev.topicProgress,
            [topicId]: updated,
          },
        };
      }, true);
    },
    [updateProgress],
  );

  const saveTopicNote = useCallback(
    (topicId: number, note: string) => {
      updateProgress((prev) => {
        const current = getTopicProgress(prev, topicId);
        if (current.notes === note) return prev;
        return {
          ...prev,
          topicProgress: {
            ...prev.topicProgress,
            [topicId]: { ...current, notes: note },
          },
        };
      });
    },
    [updateProgress],
  );

  const markReadingCompleted = useCallback(
    (readingId: string, topicId: number) => {
      updateProgress((prev) => {
        const existing = prev.completedReadingIds ?? [];
        const alreadyDone = existing.includes(readingId);
        const completedReadingIds = alreadyDone
          ? existing
          : [...existing, readingId];
        const currentTp = getTopicProgress(prev, topicId);
        return {
          ...prev,
          totalXp: alreadyDone ? prev.totalXp : prev.totalXp + 30,
          completedReadingIds,
          topicProgress: {
            ...prev.topicProgress,
            [topicId]: { ...currentTp, vocabCleared: true },
          },
        };
      }, true);
    },
    [updateProgress],
  );

  const ratePortfolioItem = useCallback(
    (itemId: string, rating: number) => {
      const clamped = Math.max(1, Math.min(4, rating));
      updateProgress((prev) => {
        const ratings = prev.portfolioRatings ?? {};
        const isFirst = ratings[itemId] === undefined;
        return {
          ...prev,
          totalXp: isFirst ? prev.totalXp + 5 : prev.totalXp,
          portfolioRatings: { ...ratings, [itemId]: clamped },
        };
      });
    },
    [updateProgress],
  );

  const setFreeExploreMode = useCallback(
    (enabled: boolean) =>
      updateProgress((prev) => ({ ...prev, freeExploreMode: enabled })),
    [updateProgress],
  );
  const setDarkMode = useCallback(
    (dark: boolean) =>
      updateProgress((prev) => ({ ...prev, isDarkMode: dark })),
    [updateProgress],
  );
  const setGeminiApiKey = useCallback(
    (key: string) =>
      updateProgress((prev) => ({ ...prev, geminiApiKey: key.trim() })),
    [updateProgress],
  );
  const setTtsAccent = useCallback(
    (accent: 'en-GB' | 'en-US') =>
      updateProgress((prev) => ({ ...prev, ttsAccent: accent, ttsVoiceName: '' })),
    [updateProgress],
  );
  const setTtsRate = useCallback(
    (ttsRate: number) =>
      updateProgress((prev) => ({
        ...prev,
        ttsRate: Math.max(0.55, Math.min(1.15, Number(ttsRate.toFixed(2)))),
      })),
    [updateProgress],
  );
  const setTtsVoiceName = useCallback(
    (ttsVoiceName: string) =>
      updateProgress((prev) => ({ ...prev, ttsVoiceName })),
    [updateProgress],
  );
  const updateReminderSettings = useCallback(
    (reminderSettings: ReminderSettings) =>
      updateProgress((prev) => ({ ...prev, reminderSettings })),
    [updateProgress],
  );

  // Mistakes
  const addMistake = useCallback(
    (input: {
      category: MistakeCategory;
      topicId: number;
      prompt: string;
      correctAnswer: string;
      userAnswer: string;
      explanationUz: string;
    }) => {
      setMistakes((prev) => {
        const exists = prev.some(
          (m) =>
            m.prompt.toLowerCase() === input.prompt.toLowerCase() &&
            m.correctAnswer.toLowerCase() === input.correctAnswer.toLowerCase(),
        );
        if (exists) return prev;
        const item: MistakeItem = {
          id: makeId(),
          ...input,
          createdAt: new Date().toISOString(),
        };
        const next = [item, ...prev];
        storageService.saveMistakes(next);
        return next;
      });
    },
    [],
  );

  const removeMistake = useCallback((id: string) => {
    setMistakes((prev) => {
      const next = prev.filter((m) => m.id !== id);
      storageService.saveMistakes(next);
      return next;
    });
  }, []);

  const clearMistakes = useCallback(() => {
    setMistakes([]);
    storageService.saveMistakes([]);
  }, []);

  // Vocab SM-2
  const reviewVocabCard = useCallback(
    (cardId: string, quality: number) => {
      setVocab((prev) => {
        const idx = prev.findIndex((c) => c.id === cardId);
        if (idx === -1) return prev;
        const card = prev[idx];
        const sm2 = reviewSm2({
          quality,
          repetitions: card.repetitions,
          intervalDays: card.intervalDays,
          easeFactor: card.easeFactor,
        });
        const updated: VocabCard = {
          ...card,
          repetitions: sm2.repetitions,
          intervalDays: sm2.intervalDays,
          easeFactor: sm2.easeFactor,
          nextReviewAt: sm2.nextReviewDate.toISOString(),
          timesCorrect: quality >= 3 ? card.timesCorrect + 1 : card.timesCorrect,
          timesWrong: quality < 3 ? card.timesWrong + 1 : card.timesWrong,
        };
        const next = [...prev];
        next[idx] = updated;
        storageService.saveVocab(next);

        if (quality >= 3) {
          addXp(8);
        } else {
          addMistake({
            category: 'vocab',
            topicId: card.topicId,
            prompt: `${card.word} — o'zbekcha tarjimasi nima?`,
            correctAnswer: card.translationUz,
            userAnswer: 'Yana takrorlash kerak',
            explanationUz: `Namuna: "${card.exampleEn}" (${card.exampleUz})`,
          });
        }
        return next;
      });
    },
    [addXp, addMistake],
  );

  const addCustomWord = useCallback(
    (input: {
      word: string;
      translationUz: string;
      exampleEn: string;
      exampleUz: string;
      book: number;
      topicId: number;
      partOfSpeech?: string;
      phonetic?: string;
    }) => {
      const card: VocabCard = {
        id: `custom_${makeId()}`,
        word: input.word.trim(),
        translationUz: input.translationUz.trim(),
        exampleEn: input.exampleEn.trim(),
        exampleUz: input.exampleUz.trim(),
        book: input.book,
        topicId: input.topicId,
        partOfSpeech: input.partOfSpeech?.trim() || "so'z",
        phonetic: input.phonetic?.trim() || '',
        isCustom: true,
        repetitions: 0,
        intervalDays: 0,
        easeFactor: SM2_DEFAULT_EASE_FACTOR,
        nextReviewAt: null,
        timesCorrect: 0,
        timesWrong: 0,
      };
      setVocab((prev) => {
        const next = [card, ...prev];
        storageService.saveVocab(next);
        return next;
      });
      addXp(10);
    },
    [addXp],
  );

  const generateAiWordsForTopic = useCallback(
    async (topic: TopicModel): Promise<number> => {
      const existingLower = new Set(vocab.map((c) => c.word.toLowerCase()));
      const generated = await generateTopicVocabWithAi({
        topic,
        savedApiKey: progress.geminiApiKey,
        existingWordsLower: existingLower,
      });
      if (generated.length === 0) return 0;
      setVocab((prev) => {
        const next = [...generated, ...prev];
        storageService.saveVocab(next);
        return next;
      });
      return generated.length;
    },
    [vocab, progress.geminiApiKey],
  );

  const deleteCustomWord = useCallback((id: string) => {
    setVocab((prev) => {
      const next = prev.filter((c) => !(c.id === id && c.isCustom));
      storageService.saveVocab(next);
      return next;
    });
  }, []);

  // AI Tutor
  const buildContext = useCallback(
    (opts?: {
      mode?: AiChatMode;
      scenario?: RoleplayScenario;
      topicId?: number | null;
    }) => {
      const focusId = opts?.topicId !== undefined ? opts.topicId : focusedTopicId;
      const activeTopics = focusId
        ? [getTopicById(focusId), ...metrics.todayTopics]
        : metrics.todayTopics;
      return {
        currentDay: metrics.currentDay,
        activeTopics,
        completedCount: metrics.completedCount,
        totalTopics: TOTAL_TOPICS,
        recentMistakes: mistakes,
        mode: opts?.mode ?? chatMode,
        roleplayScenario: opts?.scenario ?? roleplayScenario,
      };
    },
    [focusedTopicId, metrics, mistakes, chatMode, roleplayScenario],
  );

  const startNewPractice = useCallback(
    (opts?: {
      mode?: AiChatMode;
      scenario?: RoleplayScenario;
      topicId?: number | null;
    }) => {
      const targetMode = opts?.mode ?? chatMode;
      const targetScenario = opts?.scenario ?? roleplayScenario;
      if (opts?.mode) setChatModeState(opts.mode);
      if (opts?.scenario) setRoleplayScenario(opts.scenario);
      if (opts?.topicId !== undefined) setFocusedTopicId(opts.topicId);

      const ctx = buildContext({
        mode: targetMode,
        scenario: targetScenario,
        topicId: opts?.topicId,
      });
      const greeting = buildProactiveGreeting(ctx, makeId());
      setChatMessages((prev) => {
        const next = [...prev, greeting];
        storageService.saveChat(next);
        return next;
      });
    },
    [chatMode, roleplayScenario, buildContext],
  );

  const ensureProactiveCheckIn = useCallback(() => {
    const today = todayDateKey();
    if (chatMessages.length === 0 || progress.lastProactiveDate !== today) {
      const ctx = buildContext();
      const greeting = buildProactiveGreeting(ctx, makeId());
      setChatMessages((prev) => {
        const next = [...prev, greeting];
        storageService.saveChat(next);
        return next;
      });
      updateProgress((prev) => ({ ...prev, lastProactiveDate: today }));
    }
  }, [chatMessages.length, progress.lastProactiveDate, buildContext, updateProgress]);

  const setChatMode = useCallback(
    (mode: AiChatMode) => {
      if (mode === chatMode) return;
      startNewPractice({ mode });
    },
    [chatMode, startNewPractice],
  );

  const selectRoleplayScenario = useCallback(
    (scenario: RoleplayScenario) => {
      startNewPractice({ mode: 'roleplay', scenario });
    },
    [startNewPractice],
  );

  const sendChatMessage = useCallback(
    async (rawText: string) => {
      const text = rawText.trim();
      if (!text || isSendingChat) return;

      const userMsg: AiChatMessage = {
        id: makeId(),
        isUser: true,
        text,
        timestamp: new Date().toISOString(),
        mode: chatMode,
      };
      const historyBefore = [...chatMessages];
      const withUser = [...chatMessages, userMsg];
      setChatMessages(withUser);
      storageService.saveChat(withUser);
      setIsSendingChat(true);

      try {
        const ctx = buildContext();
        const reply = await sendAiTutorMessage({
          userMessage: text,
          context: ctx,
          history: historyBefore,
          savedApiKey: progress.geminiApiKey,
        });
        const aiMsg: AiChatMessage = {
          id: makeId(),
          isUser: false,
          text: reply.text,
          timestamp: new Date().toISOString(),
          mode: chatMode,
          englishSpeechText: reply.englishSpeechText,
        };
        setChatMessages((prev) => {
          const next = [...prev, aiMsg];
          storageService.saveChat(next);
          return next;
        });
        addXp(10);
      } finally {
        setIsSendingChat(false);
      }
    },
    [isSendingChat, chatMode, chatMessages, buildContext, progress.geminiApiKey, addXp],
  );

  const clearChat = useCallback(() => {
    const ctx = buildContext();
    const greeting = buildProactiveGreeting(ctx, makeId());
    const next = [greeting];
    setChatMessages(next);
    storageService.saveChat(next);
  }, [buildContext]);

  const reloadFromStorage = useCallback(() => {
    setProgress(storageService.loadProgress());
    const savedVocab = storageService.loadVocab();
    setVocab(savedVocab && savedVocab.length > 0 ? savedVocab : buildInitialVocabDeck());
    setMistakes(storageService.loadMistakes());
    setChatMessages(storageService.loadChat());
  }, []);

  const value: AppContextValue = {
    progress,
    metrics,
    vocab,
    mistakes,
    chatMessages,
    chatMode,
    roleplayScenario,
    focusedTopicId,
    isSendingChat,
    celebrationDay,
    dismissCelebration: () => setCelebrationDay(null),
    playlistsOpen,
    setPlaylistsOpen,
    toasts,
    showToast,
    isTopicUnlocked,
    addXp,
    toggleVideoWatched,
    markPracticeCleared,
    toggleTopicCompleted,
    saveTopicNote,
    markReadingCompleted,
    ratePortfolioItem,
    setFreeExploreMode,
    setDarkMode,
    setGeminiApiKey,
    setTtsAccent,
    setTtsRate,
    setTtsVoiceName,
    updateReminderSettings,
    reviewVocabCard,
    addCustomWord,
    generateAiWordsForTopic,
    deleteCustomWord,
    addMistake,
    removeMistake,
    clearMistakes,
    ensureProactiveCheckIn,
    setChatMode,
    selectRoleplayScenario,
    startNewPractice,
    sendChatMessage,
    clearChat,
    reloadFromStorage,
  };

  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
};

export function useApp(): AppContextValue {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used inside AppProvider');
  return ctx;
}
