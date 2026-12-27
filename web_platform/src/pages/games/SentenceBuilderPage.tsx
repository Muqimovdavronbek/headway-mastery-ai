import React, { useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  RotateCcw,
  Trophy,
  Volume2,
  XCircle,
} from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { sentencesFor } from '../../data/exercises';
import { voiceService } from '../../services/voiceService';
import {
  tokenizeSentence,
  validateSentence,
  type SentenceValidationResult,
} from '../../utils/sentenceValidator';

function shuffle<T>(arr: T[]): T[] {
  const copy = [...arr];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

interface TileItem {
  uid: string;
  word: string;
}

export const SentenceBuilderPage: React.FC = () => {
  const [params] = useSearchParams();
  const topicParam = params.get('topic') ? Number(params.get('topic')) : undefined;
  const bookParam = params.get('book') ? Number(params.get('book')) : undefined;

  const { progress, addXp, addMistake, markPracticeCleared } = useApp();

  const exercises = useMemo(
    () =>
      sentencesFor({ topicId: topicParam, book: bookParam }).slice(0, 10),
    [topicParam, bookParam],
  );

  const [index, setIndex] = useState(0);
  const [bank, setBank] = useState<TileItem[]>([]);
  const [selected, setSelected] = useState<TileItem[]>([]);
  const [result, setResult] = useState<SentenceValidationResult | null>(null);
  const [correctCount, setCorrectCount] = useState(0);
  const [finished, setFinished] = useState(false);

  const current = exercises[index];

  useEffect(() => {
    if (!current) return;
    const words = [
      ...tokenizeSentence(current.expectedEn),
      ...(current.extraDistractors ?? []),
    ];
    const items = shuffle(
      words.map((w, i) => ({ uid: `${current.id}_${i}_${w}`, word: w })),
    );
    setBank(items);
    setSelected([]);
    setResult(null);
  }, [current]);

  const pickTile = (tile: TileItem) => {
    if (result) return;
    setBank((prev) => prev.filter((t) => t.uid !== tile.uid));
    setSelected((prev) => [...prev, tile]);
  };

  const removeTile = (tile: TileItem) => {
    if (result) return;
    setSelected((prev) => prev.filter((t) => t.uid !== tile.uid));
    setBank((prev) => [...prev, tile]);
  };

  const handleReset = () => {
    if (result) return;
    setBank((prev) => [...prev, ...selected]);
    setSelected([]);
  };

  const handleCheck = () => {
    if (!current || selected.length === 0 || result) return;
    const res = validateSentence({
      selectedTiles: selected.map((t) => t.word),
      expectedSentence: current.expectedEn,
      acceptedAlternatives: current.acceptedAlternatives,
    });
    setResult(res);
    if (res.isCorrect) {
      setCorrectCount((c) => c + 1);
      addXp(15);
      voiceService.speak(current.expectedEn, progress.ttsAccent);
    } else {
      addMistake({
        category: 'sentence',
        topicId: current.topicId,
        prompt: current.promptUz,
        correctAnswer: current.expectedEn,
        userAnswer: res.assembledSentence,
        explanationUz: current.explanationUz,
      });
    }
  };

  const handleNext = () => {
    if (index + 1 >= exercises.length) {
      setFinished(true);
      if (topicParam) {
        markPracticeCleared({
          topicId: topicParam,
          sentence: true,
          xpReward: 35,
        });
      } else {
        addXp(25);
      }
    } else {
      setIndex((i) => i + 1);
    }
  };

  if (finished || !current) {
    return (
      <div className="mx-auto max-w-xl rounded-3xl border border-emerald-500/30 bg-white p-8 text-center shadow-lg dark:bg-slate-900">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-3xl bg-emerald-500/15 text-emerald-500">
          <Trophy className="h-9 w-9" />
        </div>
        <h1 className="mt-4 text-2xl font-extrabold">
          Gap Tuzish yakunlandi!
        </h1>
        <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
          Siz <strong>{exercises.length}</strong> ta gapdan{' '}
          <strong className="text-emerald-500">{correctCount}</strong> tasini
          to‘g‘ri tuzdingiz!
        </p>
        <div className="mt-6 flex flex-wrap justify-center gap-3">
          <button
            type="button"
            onClick={() => {
              setIndex(0);
              setCorrectCount(0);
              setFinished(false);
            }}
            className="rounded-2xl bg-emerald-500 px-5 py-3 text-xs font-extrabold text-slate-950"
          >
            Qayta o‘ynash
          </button>
          <Link
            to={topicParam ? `/classroom/${topicParam}` : '/games'}
            className="rounded-2xl border border-slate-200 px-5 py-3 text-xs font-extrabold dark:border-slate-700"
          >
            Orqaga qaytish
          </Link>
        </div>
      </div>
    );
  }

  const pct = Math.round(((index + 1) / exercises.length) * 100);

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      {/* Top Bar */}
      <div className="flex items-center justify-between gap-3">
        <Link
          to={topicParam ? `/classroom/${topicParam}` : '/games'}
          className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold dark:border-slate-800 dark:bg-slate-900"
        >
          <ArrowLeft className="h-4 w-4" /> Orqaga
        </Link>
        <div className="flex-1 max-w-xs">
          <div className="h-2.5 overflow-hidden rounded-full bg-slate-200 dark:bg-slate-800">
            <div
              className="h-full rounded-full bg-indigo-500 transition-all"
              style={{ width: `${pct}%` }}
            />
          </div>
        </div>
        <span className="text-xs font-extrabold text-slate-500">
          {index + 1} / {exercises.length}
        </span>
      </div>

      {/* Prompt Card */}
      <div className="rounded-3xl border border-slate-200 bg-white p-6 dark:border-slate-800 dark:bg-slate-900">
        <span className="rounded-lg bg-indigo-500/15 px-2.5 py-1 text-[11px] font-extrabold text-indigo-500">
          {current.book}-kitob • Mavzu #{current.topicId}
        </span>
        <h1 className="mt-3 text-lg font-extrabold sm:text-xl">
          🇺🇿 {current.promptUz}
        </h1>
        <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
          Pastdagi so‘zlarni to‘g‘ri tartibda bosib inglizcha gap tuzing
        </p>

        {/* Answer Tray */}
        <div className="mt-5 min-h-24 rounded-2xl border-2 border-dashed border-slate-300 bg-slate-50 p-4 dark:border-slate-700 dark:bg-slate-800/40">
          {selected.length === 0 ? (
            <p className="py-3 text-center text-xs font-semibold text-slate-400">
              So‘zlarni bu yerga joylashtiring...
            </p>
          ) : (
            <div className="flex flex-wrap gap-2">
              {selected.map((tile) => (
                <button
                  key={tile.uid}
                  type="button"
                  onClick={() => removeTile(tile)}
                  className="rounded-xl bg-indigo-500 px-3.5 py-2 text-sm font-bold text-white shadow-xs transition hover:bg-indigo-400"
                >
                  {tile.word}
                </button>
              ))}
            </div>
          )}
        </div>

        {/* Word Bank */}
        <div className="mt-4 flex flex-wrap gap-2">
          {bank.map((tile) => (
            <button
              key={tile.uid}
              type="button"
              onClick={() => pickTile(tile)}
              className="rounded-xl border border-slate-200 bg-white px-3.5 py-2 text-sm font-bold text-slate-800 shadow-2xs transition hover:-translate-y-0.5 hover:border-indigo-400 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-100"
            >
              {tile.word}
            </button>
          ))}
        </div>

        {/* Feedback Box */}
        {result && (
          <div
            className={`mt-5 rounded-2xl border p-4 ${
              result.isCorrect
                ? 'border-emerald-500/40 bg-emerald-500/10 text-emerald-700 dark:text-emerald-300'
                : 'border-rose-500/40 bg-rose-500/10 text-rose-700 dark:text-rose-300'
            }`}
          >
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-start gap-2.5">
                {result.isCorrect ? (
                  <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-emerald-500" />
                ) : (
                  <XCircle className="mt-0.5 h-5 w-5 shrink-0 text-rose-500" />
                )}
                <div className="space-y-1 text-xs">
                  <p className="text-sm font-extrabold">{result.feedbackUz}</p>
                  {!result.isCorrect && (
                    <p className="font-bold">
                      ✅ To‘g‘ri gap: {result.expectedSentence}
                    </p>
                  )}
                  <p className="opacity-90">💡 {current.explanationUz}</p>
                </div>
              </div>
              <button
                type="button"
                onClick={() =>
                  voiceService.speak(current.expectedEn, progress.ttsAccent)
                }
                className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-white/20 text-current hover:bg-white/30"
              >
                <Volume2 className="h-4 w-4" />
              </button>
            </div>
          </div>
        )}

        {/* Controls */}
        <div className="mt-6 flex items-center justify-between gap-3">
          {!result ? (
            <>
              <button
                type="button"
                onClick={handleReset}
                disabled={selected.length === 0}
                className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 px-4 py-2.5 text-xs font-bold text-slate-600 disabled:opacity-40 dark:border-slate-700 dark:text-slate-300"
              >
                <RotateCcw className="h-4 w-4" /> Tozalash
              </button>
              <button
                type="button"
                onClick={handleCheck}
                disabled={selected.length === 0}
                className="rounded-2xl bg-emerald-500 px-6 py-3 text-xs font-extrabold text-slate-950 shadow-md transition hover:bg-emerald-400 disabled:opacity-40"
              >
                Tekshirish
              </button>
            </>
          ) : (
            <button
              type="button"
              onClick={handleNext}
              className="ml-auto inline-flex items-center gap-2 rounded-2xl bg-indigo-500 px-6 py-3 text-xs font-extrabold text-white transition hover:bg-indigo-400"
            >
              {index + 1 >= exercises.length ? 'Yakunlash' : 'Keyingi gap'}
              <ArrowRight className="h-4 w-4" />
            </button>
          )}
        </div>
      </div>
    </div>
  );
};
