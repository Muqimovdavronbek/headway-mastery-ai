export interface TopicExample {
  en: string;
  uz: string;
}

export interface TopicModel {
  id: number; // 1..74
  day: number; // 1..25
  book: number; // 1..6
  unit: number; // 1..14
  titleUz: string;
  videoIds: string[];
  grammarSummaryUz: string;
  formulas: string[];
  examples: TopicExample[];
}

export interface VocabCard {
  id: string;
  word: string;
  translationUz: string;
  exampleEn: string;
  exampleUz: string;
  book: number;
  topicId: number;
  partOfSpeech: string;
  phonetic: string;
  isCustom?: boolean;
  repetitions: number;
  intervalDays: number;
  easeFactor: number;
  nextReviewAt: string | null;
  timesCorrect: number;
  timesWrong: number;
}

export interface SentenceExercise {
  id: string;
  topicId: number;
  book: number;
  promptUz: string;
  expectedEn: string;
  explanationUz: string;
  acceptedAlternatives: string[];
  extraDistractors: string[];
}

export type GrammarDrillType = 'fillInBlank' | 'multipleChoice' | 'spotTheError';

export interface GrammarExercise {
  id: string;
  topicId: number;
  book: number;
  type: GrammarDrillType;
  question: string;
  options: string[];
  correctIndex: number;
  explanationUz: string;
}

export type MistakeCategory = 'vocab' | 'sentence' | 'grammar';

export interface MistakeItem {
  id: string;
  category: MistakeCategory;
  topicId: number;
  prompt: string;
  correctAnswer: string;
  userAnswer: string;
  explanationUz: string;
  createdAt: string;
}

export interface ResourcePlaylist {
  id: string;
  titleUz: string;
  categoryUz: string;
  book: number; // 0 for general bonus, 1..6 for Headway books
  youtubeId: string;
  isSingleVideo: boolean;
  descriptionUz: string;
}

export type AiChatMode = 'tutor' | 'roleplay' | 'quickTranslate';

export interface RoleplayScenario {
  id: string;
  titleUz: string;
  subtitleUz: string;
  openingEn: string;
  openingUz: string;
  iconName: 'coffee' | 'map' | 'work' | 'flight' | 'code';
}

export interface AiChatMessage {
  id: string;
  isUser: boolean;
  text: string;
  timestamp: string;
  mode: AiChatMode;
  englishSpeechText?: string;
  isProactive?: boolean;
}

export interface TopicProgress {
  topicId: number;
  watchedVideoIds: string[];
  vocabCleared: boolean;
  grammarCleared: boolean;
  sentenceCleared: boolean;
  notes: string;
  completedAt: string | null;
}

export interface ReminderSettings {
  enabled: boolean;
  persistentNaggingEnabled: boolean;
  morningTime: string; // HH:mm
  middayTime: string;
  eveningTime: string;
  reviewTime: string;
}

export interface UserProgressState {
  totalXp: number;
  streakDays: number;
  activeDates: string[]; // yyyy-MM-dd
  topicProgress: Record<number, TopicProgress>;
  freeExploreMode: boolean;
  isDarkMode: boolean;
  geminiApiKey: string;
  ttsAccent: 'en-GB' | 'en-US';
  ttsRate: number;
  ttsVoiceName: string;
  reminderSettings: ReminderSettings;
  lastProactiveDate: string;
  celebratedMissionDay: number;
  completedReadingIds?: string[];
  portfolioRatings?: Record<string, number>;
}

export interface ReadingKeyWord {
  en: string;
  uz: string;
}

export interface ReadingQuestion {
  question: string;
  options: string[];
  correctIndex: number;
  explanationUz: string;
}

export interface ReadingPassage {
  id: string;
  book: number;
  unit: number;
  topicId: number;
  pageRef: string;
  titleEn: string;
  titleUz: string;
  categoryUz: string;
  textEn: string;
  summaryUz: string;
  keyWords: ReadingKeyWord[];
  questions: ReadingQuestion[];
}

export interface PortfolioCanDoItem {
  id: string;
  book: number;
  unit: number;
  topicId: number;
  cefr: string;
  skillUz: string;
  statementEn: string;
  statementUz: string;
}

export interface OfficialWordlistEntry {
  id: string;
  word: string;
  pos: string;
  phonetic: string;
  exampleEn: string;
  unit: number;
  topicId: number;
  book: number;
}

export interface LibraryResource {
  id: string;
  book: number; // 1 = Beginner, 2 = Elementary
  kind: 'pdf' | 'audio' | 'video' | 'archive';
  titleUz: string;
  subtitleUz: string;
  sizeLabel: string;
  detailsUz: string;
  url: string;
}

export type HeadwayMediaKind =
  | 'book_pdf'
  | 'reading_pdf'
  | 'video'
  | 'sb_audio'
  | 'wb_audio';

export interface HeadwayMediaItem {
  id: string;
  book: number;
  unit: number;
  topicId: number;
  kind: HeadwayMediaKind;
  titleUz: string;
  subtitleUz: string;
  relativePath: string;
  sizeLabel: string;
}

export interface LessonVideoEntry {
  youtubeId: string;
  book: number;
  title: string;
  durationSec: number;
  width: number;
  height: number;
  sizeBytes: number;
  sizeLabel: string;
  mp4Url: string;
  partUrls?: string[];
}

export interface RoadmapMetrics {
  completedCount: number;
  currentDay: number;
  todayTopics: TopicModel[];
  completedTodayCount: number;
  isTodayMissionComplete: boolean;
  completedTopicIds: Set<number>;
}
