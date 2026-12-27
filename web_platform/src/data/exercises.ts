import rawExercises from './generated/exercises.json';
import { TOPICS, getTopicById } from './curriculum';
import type { GrammarExercise, SentenceExercise } from '../types';

interface RawExercisesData {
  curatedSentences: SentenceExercise[];
  grammarDrills: GrammarExercise[];
}

const parsed = rawExercises as RawExercisesData;

export const CURATED_SENTENCES: SentenceExercise[] = parsed.curatedSentences;
export const ALL_GRAMMAR_DRILLS: GrammarExercise[] = parsed.grammarDrills;

export const ALL_SENTENCES: SentenceExercise[] = (() => {
  const result: SentenceExercise[] = [...CURATED_SENTENCES];
  const covered = new Set(CURATED_SENTENCES.map((s) => s.topicId));

  for (const topic of TOPICS) {
    if (!covered.has(topic.id) && topic.examples.length > 0) {
      const ex = topic.examples[0];
      const cleanedEn = ex.en
        .replace(/[.?!,;:"—]/g, '')
        .replace(/\s+/g, ' ')
        .trim();
      result.push({
        id: `s_auto_${topic.id}`,
        topicId: topic.id,
        book: topic.book,
        promptUz: ex.uz,
        expectedEn: cleanedEn,
        explanationUz: topic.grammarSummaryUz,
        acceptedAlternatives: [],
        extraDistractors: [],
      });
    }
  }
  return result;
})();

export function sentencesFor({
  topicId,
  book,
}: {
  topicId?: number;
  book?: number;
} = {}): SentenceExercise[] {
  if (topicId) {
    const exact = ALL_SENTENCES.filter((e) => e.topicId === topicId);
    const topic = getTopicById(topicId);
    const sameBook = ALL_SENTENCES.filter(
      (e) => e.book === topic.book && e.topicId !== topicId,
    ).slice(0, 5);
    return [...exact, ...sameBook];
  }
  if (book && book > 0) {
    return ALL_SENTENCES.filter((e) => e.book === book);
  }
  return ALL_SENTENCES;
}

export function grammarFor({
  topicId,
  book,
}: {
  topicId?: number;
  book?: number;
} = {}): GrammarExercise[] {
  if (topicId) {
    const exact = ALL_GRAMMAR_DRILLS.filter((g) => g.topicId === topicId);
    const topic = getTopicById(topicId);
    const sameBook = ALL_GRAMMAR_DRILLS.filter(
      (g) => g.book === topic.book && g.topicId !== topicId,
    );
    const combined = [...exact, ...sameBook];
    if (combined.length < 5) {
      for (const extra of ALL_GRAMMAR_DRILLS) {
        if (!combined.includes(extra)) combined.push(extra);
        if (combined.length >= 8) break;
      }
    }
    return combined;
  }
  if (book && book > 0) {
    return ALL_GRAMMAR_DRILLS.filter((g) => g.book === book);
  }
  return ALL_GRAMMAR_DRILLS;
}

export function grammarTypeLabelUz(type: GrammarExercise['type']): string {
  switch (type) {
    case 'fillInBlank':
      return "Bo'sh joyni to'ldiring";
    case 'multipleChoice':
      return "To'g'ri javobni tanlang";
    case 'spotTheError':
      return 'Xatoni toping';
  }
}
