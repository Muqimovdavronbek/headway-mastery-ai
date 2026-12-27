import rawVocab from './generated/vocab.json';
import type { VocabCard } from '../types';
import { SM2_DEFAULT_EASE_FACTOR } from '../utils/sm2';

interface RawVocabSeed {
  id: string;
  word: string;
  translationUz: string;
  exampleEn: string;
  exampleUz: string;
  book: number;
  topicId: number;
  partOfSpeech: string;
  phonetic: string;
}

export function buildInitialVocabDeck(): VocabCard[] {
  return (rawVocab as RawVocabSeed[]).map((item) => ({
    ...item,
    isCustom: false,
    repetitions: 0,
    intervalDays: 0,
    easeFactor: SM2_DEFAULT_EASE_FACTOR,
    nextReviewAt: null,
    timesCorrect: 0,
    timesWrong: 0,
  }));
}
