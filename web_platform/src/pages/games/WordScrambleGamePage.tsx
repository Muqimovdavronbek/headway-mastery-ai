import React, { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  Lightbulb,
  RotateCcw,
  Trophy,
  Volume2,
} from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { voiceService } from '../../services/voiceService';
import type { VocabCard } from '../../types';

function shuffle<T>(arr: T[]): T[] {
  const copy = [...arr];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

interface LetterTile {
  uid: string;
  ch: string;
}

export const WordScrambleGamePage: React.FC = () => {
  const [params] = useSearchParams();
  const bookParam = params.get('book') ? Number(params.get('book')) : 0;
  const { progress, vocab, addXp, addMistake } = useApp();

  const buildDeck = (): VocabCard[] => {
    const pool = (
      bookParam > 0 ? vocab.filter((c) => c.book === bookParam) : vocab
    ).filter((c) => /^[a-zA-Z]{4,12}$/.test(c.word.trim()));
    return shuffle(pool).slice(0, 10);
  };

  const [deck, setDeck] = useState<VocabCard[]>(buildDeck);
  const [index, setIndex] = useState(0);
  const [pool, setPool] = useState<LetterTile[]>([]);
  const [answer, setAnswer] = useState<LetterTile[]>([]);
  const [status, setStatus] = useState<'playing' | 'correct' | 'wrong'>('playing');
  const [score, setScore] = useState(0);
  const [finished, setFinished] = useState(false);

  const card = deck[index];

  useEffect(() => {
    if (!card) return;
    const letters = card.word
      .toLowerCase()
      .split('')
      .map((ch, i) => ({ uid: `${card.id}_${i}_${ch}`, ch }));
    setPool(shuffle(letters));
    setAnswer([]);
    setStatus('playing');
  }, [card]);

  const pickLetter = (tile: LetterTile) => {
    if (status !== 'playing') return;
    setPool((p) => p.filter((t) => t.uid !== tile.uid));
    setAnswer((a) => [...a, tile]);
  };

  const removeLetter = (tile: LetterTile) => {
    if (status !== 'playing') return;
    setAnswer((a) => a.filter((t) => t.uid !== tile.uid));
    setPool((p) => [...p, tile]);
  };

  const handleHint = () => {
    if (!card || status !== 'playing') return;
    const target = card.word.toLowerCase();
    const nextIdx = answer.length;
    if (nextIdx >= target.length) return;
    const neededChar = target[nextIdx];
    const match = pool.find((t) => t.ch === neededChar);
    if (match) pickLetter(match);
  };

  const handleCheck = () => {
    if (!card || status !== 'playing') return;
    const built = answer.map((a) => a.ch).join('').toLowerCase();
    const expected = card.word.toLowerCase();
    if (built === expected) {
      setStatus('correct');
      setScore((s) => s + 1);
      addXp(15);
      voiceService.speak(card.word, progress.ttsAccent);
    } else {
      setStatus('wrong');
      addMistake({
        category: 'vocab',
        topicId: card.topicId,
        prompt: `"${card.translationUz}" — inglizcha yozilishi`,
        correctAnswer: card.word,
        userAnswer: built || '(bo‘sh)',
        explanationUz: `Namuna: "${card.exampleEn}"`,
      });
    }
  };

  const handleNext = () => {
    if (index + 1 >= deck.length) {
      setFinished(true);
    } else {
      setIndex((i) => i + 1);
    }
  };

  if (finished || !card) {
    return (
      <div className="mx-auto max-w-xl rounded-3xl border border-rose-500/35 bg-white p-8 text-center shadow-lg dark:bg-slate-900">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-3xl bg-rose-500/15 text-rose-500">
          <Trophy className="h-9 w-9" />
        </div>
        <h1 className="mt-4 text-2xl font-extrabold">
          Harflarni Yig‘ yakunlandi!
        </h1>
        <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
          Natija: <strong className="text-emerald-500">{score}</strong> /{' '}
          <strong>{deck.length}</strong> so‘z to‘g‘ri yig‘ildi!
        </p>
        <div className="mt-6 flex justify-center gap-3">
          <button
            type="button"
            onClick={() => {
              setDeck(buildDeck());
              setIndex(0);
              setScore(0);
              setFinished(false);
            }}
            className="rounded-2xl bg-rose-500 px-6 py-3 text-xs font-extrabold text-white"
          >
            Qayta o‘ynash
          </button>
          <Link
            to="/games"
            className="rounded-2xl border border-slate-200 px-5 py-3 text-xs font-extrabold dark:border-slate-700"
          >
            O‘yinlar
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-xl space-y-6">
      <div className="flex items-center justify-between gap-3">
        <Link
          to="/games"
          className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold dark:border-slate-800 dark:bg-slate-900"
        >
          <ArrowLeft className="h-4 w-4" /> O‘yinlar
        </Link>
        <span className="text-xs font-extrabold text-slate-500">
          {index + 1} / {deck.length}
        </span>
      </div>

      <div className="rounded-3xl border border-slate-200 bg-white p-6 text-center dark:border-slate-800 dark:bg-slate-900">
        <span className="rounded-lg bg-rose-500/15 px-2.5 py-1 text-[11px] font-extrabold text-rose-500">
          {card.book}-kitob • {card.partOfSpeech}
        </span>

        <h1 className="mt-4 text-2xl font-extrabold">
          🇺🇿 {card.translationUz}
        </h1>
        <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
          Aralash harflardan inglizcha so‘zni yig‘ing
        </p>

        <div className="mt-3 flex justify-center gap-2">
          <button
            type="button"
            onClick={() => voiceService.speak(card.word, progress.ttsAccent)}
            className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-500/15 px-3 py-1.5 text-xs font-bold text-emerald-500 hover:bg-emerald-500 hover:text-slate-950"
          >
            <Volume2 className="h-3.5 w-3.5" /> Audio yordam
          </button>
          <button
            type="button"
            onClick={handleHint}
            disabled={status !== 'playing'}
            className="inline-flex items-center gap-1.5 rounded-xl bg-amber-500/15 px-3 py-1.5 text-xs font-bold text-amber-500 hover:bg-amber-500 hover:text-slate-950 disabled:opacity-40"
          >
            <Lightbulb className="h-3.5 w-3.5" /> 1 harf yordam
          </button>
        </div>

        {/* Built Word Slots */}
        <div className="mt-5 flex min-h-16 flex-wrap items-center justify-center gap-2 rounded-2xl border-2 border-dashed border-slate-300 bg-slate-50 p-3 dark:border-slate-700 dark:bg-slate-800/40">
          {answer.length === 0 ? (
            <span className="text-xs font-semibold text-slate-400">
              Harflarni tanlang...
            </span>
          ) : (
            answer.map((t) => (
              <button
                key={t.uid}
                type="button"
                onClick={() => removeLetter(t)}
                className="flex h-11 w-11 items-center justify-center rounded-xl bg-rose-500 text-lg font-extrabold uppercase text-white shadow-xs"
              >
                {t.ch}
              </button>
            ))
          )}
        </div>

        {/* Scrambled Letters Pool */}
        <div className="mt-4 flex flex-wrap justify-center gap-2">
          {pool.map((t) => (
            <button
              key={t.uid}
              type="button"
              onClick={() => pickLetter(t)}
              className="flex h-11 w-11 items-center justify-center rounded-xl border border-slate-200 bg-white text-lg font-extrabold uppercase shadow-2xs transition hover:-translate-y-0.5 hover:border-rose-400 dark:border-slate-700 dark:bg-slate-800"
            >
              {t.ch}
            </button>
          ))}
        </div>

        {status !== 'playing' && (
          <div
            className={`mt-5 rounded-2xl border p-4 text-xs font-bold ${
              status === 'correct'
                ? 'border-emerald-500/40 bg-emerald-500/15 text-emerald-500'
                : 'border-rose-500/40 bg-rose-500/15 text-rose-500'
            }`}
          >
            {status === 'correct'
              ? `✅ Barakalla! "${card.word}" to‘g‘ri yig‘ildi (+15 XP)`
              : `❌ To‘g‘ri so‘z: "${card.word}"`}
          </div>
        )}

        <div className="mt-6 flex items-center justify-between gap-3">
          {status === 'playing' ? (
            <>
              <button
                type="button"
                onClick={() => {
                  setPool((p) => [...p, ...answer]);
                  setAnswer([]);
                }}
                disabled={answer.length === 0}
                className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 px-4 py-2.5 text-xs font-bold disabled:opacity-40 dark:border-slate-700"
              >
                <RotateCcw className="h-4 w-4" /> Tozalash
              </button>
              <button
                type="button"
                onClick={handleCheck}
                disabled={pool.length > 0}
                className="rounded-2xl bg-emerald-500 px-6 py-3 text-xs font-extrabold text-slate-950 disabled:opacity-40"
              >
                Tekshirish
              </button>
            </>
          ) : (
            <button
              type="button"
              onClick={handleNext}
              className="ml-auto inline-flex items-center gap-2 rounded-2xl bg-rose-500 px-6 py-3 text-xs font-extrabold text-white"
            >
              {index + 1 >= deck.length ? 'Yakunlash' : 'Keyingi so‘z'}
              <ArrowRight className="h-4 w-4" />
            </button>
          )}
        </div>
      </div>
    </div>
  );
};
