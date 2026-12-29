import { describe, expect, it } from 'vitest';
import { TOPICS, TOTAL_DAYS, TOTAL_TOPICS } from '../../data/curriculum';
import { ALL_GRAMMAR_DRILLS, ALL_SENTENCES } from '../../data/exercises';
import {
  AUDIO_TRACKS,
  BOOK_PDFS,
  LIBRARY_RESOURCES,
  MEDIA_CATALOG,
  OFFICIAL_WORDLIST,
  PORTFOLIO_ITEMS,
  READING_PDFS,
  READINGS,
  UNIT_VIDEOS,
} from '../../data/headway5e';
import { PLAYLISTS } from '../../data/playlists';
import { buildInitialVocabDeck } from '../../data/vocab';
import audioManifest from '../../data/generated/audio_manifest.json';
import { validateSentence } from '../sentenceValidator';
import { normalizeAudioKey, sanitizeEnglishSpeech } from '../../services/voiceService';
import {
  buildValidGeminiContents,
  sendAiTutorMessage,
} from '../../services/aiTutorService';
import {
  SM2_DEFAULT_EASE_FACTOR,
  SM2_MIN_EASE_FACTOR,
  masteryLabelUz,
  reviewSm2,
} from '../sm2';

describe('SM-2 Spaced Repetition Engine', () => {
  it('advances intervals correctly for quality >= 3', () => {
    const r1 = reviewSm2({
      quality: 5,
      repetitions: 0,
      intervalDays: 0,
      easeFactor: SM2_DEFAULT_EASE_FACTOR,
    });
    expect(r1.repetitions).toBe(1);
    expect(r1.intervalDays).toBe(1);

    const r2 = reviewSm2({
      quality: 4,
      repetitions: r1.repetitions,
      intervalDays: r1.intervalDays,
      easeFactor: r1.easeFactor,
    });
    expect(r2.repetitions).toBe(2);
    expect(r2.intervalDays).toBe(6);

    const r3 = reviewSm2({
      quality: 5,
      repetitions: r2.repetitions,
      intervalDays: r2.intervalDays,
      easeFactor: r2.easeFactor,
    });
    expect(r3.repetitions).toBe(3);
    expect(r3.intervalDays).toBeGreaterThan(10);
  });

  it('resets repetitions on failure and clamps min ease factor', () => {
    const failed = reviewSm2({
      quality: 0,
      repetitions: 4,
      intervalDays: 20,
      easeFactor: 1.35,
    });
    expect(failed.repetitions).toBe(0);
    expect(failed.intervalDays).toBe(1);
    expect(failed.easeFactor).toBeGreaterThanOrEqual(SM2_MIN_EASE_FACTOR);
  });

  it('derives correct Uzbek mastery labels', () => {
    expect(masteryLabelUz(0, 0)).toBe('Yangi');
    expect(masteryLabelUz(1, 1)).toBe("O'rganilmoqda");
    expect(masteryLabelUz(3, 12)).toBe('Mustahkam');
    expect(masteryLabelUz(5, 30)).toBe('Yodlangan');
  });
});

describe('Sentence Validator', () => {
  it('accepts exact and punctuation/case normalized matches', () => {
    const res = validateSentence({
      selectedTiles: ['My', 'name', 'is', 'Aziz'],
      expectedSentence: 'my name is aziz.',
    });
    expect(res.isCorrect).toBe(true);
  });

  it('accepts alternative variants and returns Uzbek feedback on mismatch', () => {
    const alt = validateSentence({
      selectedTiles: ['I', 'have', 'got', 'a', 'car'],
      expectedSentence: 'I have a car',
      acceptedAlternatives: ['I have got a car'],
    });
    expect(alt.isCorrect).toBe(true);

    const wrong = validateSentence({
      selectedTiles: ['I', 'car', 'have', 'a'],
      expectedSentence: 'I have a car',
    });
    expect(wrong.isCorrect).toBe(false);
    expect(wrong.matchedPrefixCount).toBe(1);
    expect(wrong.feedbackUz).toContain('1 ta');
  });
});

describe('Curriculum & Seed Integrity', () => {
  it('contains exact 74 sequential topics across 25 days and 6 books', () => {
    expect(TOPICS.length).toBe(TOTAL_TOPICS);
    const days = new Set(TOPICS.map((t) => t.day));
    expect(days.size).toBe(TOTAL_DAYS);
    TOPICS.forEach((topic, idx) => {
      expect(topic.id).toBe(idx + 1);
      expect(topic.videoIds.length).toBeGreaterThan(0);
      expect(topic.book).toBeGreaterThanOrEqual(1);
      expect(topic.book).toBeLessThanOrEqual(6);
    });
  });

  it('contains rich vocab, sentences, grammar drills, and playlists', () => {
    expect(buildInitialVocabDeck().length).toBeGreaterThanOrEqual(300);
    expect(ALL_SENTENCES.length).toBeGreaterThanOrEqual(140);
    expect(ALL_GRAMMAR_DRILLS.length).toBeGreaterThanOrEqual(200);
    expect(PLAYLISTS.length).toBe(15);
  });

  it('includes complete Headway 5e readings, wordlist, portfolio, and library', () => {
    expect(READINGS.length).toBe(33);
    expect(READINGS.filter((r) => r.book === 1).length).toBe(21);
    expect(READINGS.filter((r) => r.book === 2).length).toBe(12);
    expect(OFFICIAL_WORDLIST.length).toBeGreaterThanOrEqual(950);
    expect(PORTFOLIO_ITEMS.length).toBe(311);
    expect(LIBRARY_RESOURCES.length).toBe(12);
    expect(MEDIA_CATALOG.length).toBe(405);
    expect(BOOK_PDFS.length).toBe(7);
    expect(READING_PDFS.length).toBe(21);
    expect(UNIT_VIDEOS.length).toBe(28);
    expect(AUDIO_TRACKS.length).toBe(349);
    for (const res of LIBRARY_RESOURCES) {
      expect(res.url.startsWith('https://drive.google.com/')).toBe(true);
    }
  });

  it('sanitizes English TTS speech by removing Uzbek hints, markdown, and emojis', () => {
    const raw =
      '✅ **Hello!** How are you? *(O‘zbekcha: Salom! Qalaysiz?)* 🚀';
    const cleaned = sanitizeEnglishSpeech(raw);
    expect(cleaned).toBe('Hello! How are you?');
  });

  it('includes studio neural MP3 audio entries for UK and US across curriculum and vocab', () => {
    const uk = (audioManifest as { uk: Record<string, string>; us: Record<string, string> }).uk;
    const us = (audioManifest as { uk: Record<string, string>; us: Record<string, string> }).us;
    expect(Object.keys(uk).length).toBeGreaterThanOrEqual(400);
    expect(Object.keys(us).length).toBeGreaterThanOrEqual(400);
    expect(uk[normalizeAudioKey('My name is Aziz and I am a student.')]).toMatch(/^uk\/.+\.mp3$/);
    expect(us[normalizeAudioKey('morning')]).toMatch(/^us\/.+\.mp3$/);
  });

  it('builds strictly alternating Gemini contents starting with user turn', () => {
    const history = [
      { id: '1', isUser: false, text: 'Proactive greeting', timestamp: '', mode: 'tutor' as const },
      { id: '2', isUser: false, text: 'Mode switch greeting', timestamp: '', mode: 'tutor' as const },
      { id: '3', isUser: true, text: 'Hello', timestamp: '', mode: 'tutor' as const },
      { id: '4', isUser: false, text: 'Hi there!', timestamp: '', mode: 'tutor' as const },
    ];
    const contents = buildValidGeminiContents(history, 'Check my sentence');
    expect(contents[0].role).toBe('user');
    expect(contents.map((c) => c.role)).toEqual(['user', 'model', 'user']);
  });

  it('provides intelligent offline grammar corrections and topic explanations', async () => {
    const ctx = {
      currentDay: 1,
      activeTopics: [TOPICS[0]],
      completedCount: 0,
      totalTopics: TOTAL_TOPICS,
      recentMistakes: [],
      mode: 'tutor' as const,
    };
    const grammarReply = await sendAiTutorMessage({
      userMessage: 'He have a apple and I going to home',
      context: ctx,
      history: [],
      savedApiKey: '',
    });
    expect(grammarReply.text).toContain('He has');
    expect(grammarReply.text).toContain('an apple');

    const topicReply = await sendAiTutorMessage({
      userMessage: 'Past Simple qoidasini tushuntir',
      context: ctx,
      history: [],
      savedApiKey: '',
    });
    expect(topicReply.text.toLowerCase()).toContain('past simple');

    // Regression tests: "yordam kerak" must give help (NOT Present Simple yordamchi fe'llari!),
    // and "nima" must ask a clarifying question (NOT dump Topic 1!)
    const helpReply = await sendAiTutorMessage({
      userMessage: 'yordam kerak',
      context: ctx,
      history: [],
      savedApiKey: '',
    });
    expect(helpReply.text).toContain('yordam beraman');
    expect(helpReply.text).not.toContain('Present Simple');

    const vagueReply = await sendAiTutorMessage({
      userMessage: 'nima',
      context: ctx,
      history: [],
      savedApiKey: '',
    });
    expect(vagueReply.text).toContain('nimada qiynalyapsiz');
    expect(vagueReply.text).not.toContain('Formulalar:');
  });
});
