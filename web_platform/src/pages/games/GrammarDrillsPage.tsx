import React, { useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  Trophy,
  XCircle,
} from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { grammarFor, grammarTypeLabelUz } from '../../data/exercises';

export const GrammarDrillsPage: React.FC = () => {
  const [params] = useSearchParams();
  const topicParam = params.get('topic') ? Number(params.get('topic')) : undefined;
  const bookParam = params.get('book') ? Number(params.get('book')) : undefined;

  const { addXp, addMistake, markPracticeCleared } = useApp();

  const drills = useMemo(
    () => grammarFor({ topicId: topicParam, book: bookParam }).slice(0, 12),
    [topicParam, bookParam],
  );

  const [index, setIndex] = useState(0);
  const [pickedIndex, setPickedIndex] = useState<number | null>(null);
  const [correctCount, setCorrectCount] = useState(0);
  const [finished, setFinished] = useState(false);

  const current = drills[index];

  const handleSelect = (optIdx: number) => {
    if (pickedIndex !== null || !current) return;
    setPickedIndex(optIdx);
    const isCorrect = optIdx === current.correctIndex;
    if (isCorrect) {
      setCorrectCount((c) => c + 1);
      addXp(12);
    } else {
      addMistake({
        category: 'grammar',
        topicId: current.topicId,
        prompt: current.question,
        correctAnswer: current.options[current.correctIndex],
        userAnswer: current.options[optIdx],
        explanationUz: current.explanationUz,
      });
    }
  };

  const handleNext = () => {
    if (index + 1 >= drills.length) {
      setFinished(true);
      if (topicParam) {
        markPracticeCleared({
          topicId: topicParam,
          grammar: true,
          xpReward: 35,
        });
      } else {
        addXp(25);
      }
    } else {
      setIndex((i) => i + 1);
      setPickedIndex(null);
    }
  };

  if (finished || !current) {
    return (
      <div className="mx-auto max-w-xl rounded-3xl border border-amber-500/30 bg-white p-8 text-center shadow-lg dark:bg-slate-900">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-3xl bg-amber-500/15 text-amber-500">
          <Trophy className="h-9 w-9" />
        </div>
        <h1 className="mt-4 text-2xl font-extrabold">
          Grammatika Mashqlari yakunlandi!
        </h1>
        <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
          Natija: <strong className="text-emerald-500">{correctCount}</strong> /{' '}
          <strong>{drills.length}</strong> to‘g‘ri javob!
        </p>
        <div className="mt-6 flex justify-center gap-3">
          <button
            type="button"
            onClick={() => {
              setIndex(0);
              setPickedIndex(null);
              setCorrectCount(0);
              setFinished(false);
            }}
            className="rounded-2xl bg-amber-500 px-5 py-3 text-xs font-extrabold text-slate-950"
          >
            Qayta yechish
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

  const pct = Math.round(((index + 1) / drills.length) * 100);
  const answered = pickedIndex !== null;

  return (
    <div className="mx-auto max-w-2xl space-y-6">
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
              className="h-full rounded-full bg-amber-500 transition-all"
              style={{ width: `${pct}%` }}
            />
          </div>
        </div>
        <span className="text-xs font-extrabold text-slate-500">
          {index + 1} / {drills.length}
        </span>
      </div>

      <div className="rounded-3xl border border-slate-200 bg-white p-6 dark:border-slate-800 dark:bg-slate-900">
        <div className="flex items-center justify-between gap-2">
          <span className="rounded-lg bg-amber-500/15 px-2.5 py-1 text-[11px] font-extrabold text-amber-500">
            {grammarTypeLabelUz(current.type)}
          </span>
          <span className="text-xs font-bold text-slate-400">
            {current.book}-kitob • Mavzu #{current.topicId}
          </span>
        </div>

        <h1 className="mt-4 text-lg font-extrabold leading-relaxed sm:text-xl">
          {current.question}
        </h1>

        <div className="mt-5 space-y-2.5">
          {current.options.map((opt, idx) => {
            let btnClass =
              'border-slate-200 bg-slate-50 text-slate-800 hover:border-amber-400 dark:border-slate-700 dark:bg-slate-800/60 dark:text-slate-100';
            if (answered) {
              if (idx === current.correctIndex) {
                btnClass =
                  'border-emerald-500 bg-emerald-500/15 text-emerald-600 dark:text-emerald-300';
              } else if (idx === pickedIndex) {
                btnClass =
                  'border-rose-500 bg-rose-500/15 text-rose-600 dark:text-rose-300';
              } else {
                btnClass = 'border-slate-200/60 opacity-50 dark:border-slate-800';
              }
            }

            return (
              <button
                key={idx}
                type="button"
                disabled={answered}
                onClick={() => handleSelect(idx)}
                className={`flex w-full items-center justify-between rounded-2xl border px-4 py-3.5 text-left text-sm font-bold transition ${btnClass}`}
              >
                <span>
                  <span className="mr-2.5 inline-flex h-6 w-6 items-center justify-center rounded-lg bg-black/10 text-xs font-extrabold dark:bg-white/10">
                    {String.fromCharCode(65 + idx)}
                  </span>
                  {opt}
                </span>
                {answered && idx === current.correctIndex && (
                  <CheckCircle2 className="h-5 w-5 text-emerald-500" />
                )}
                {answered &&
                  idx === pickedIndex &&
                  idx !== current.correctIndex && (
                    <XCircle className="h-5 w-5 text-rose-500" />
                  )}
              </button>
            );
          })}
        </div>

        {answered && (
          <div className="mt-5 rounded-2xl border border-indigo-500/30 bg-indigo-500/10 p-4 text-xs leading-relaxed text-indigo-700 dark:text-indigo-200">
            <strong>💡 Grammatik izoh:</strong> {current.explanationUz}
          </div>
        )}

        {answered && (
          <div className="mt-5 flex justify-end">
            <button
              type="button"
              onClick={handleNext}
              className="inline-flex items-center gap-2 rounded-2xl bg-emerald-500 px-6 py-3 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400"
            >
              {index + 1 >= drills.length ? 'Yakunlash' : 'Keyingi savol'}
              <ArrowRight className="h-4 w-4" />
            </button>
          </div>
        )}
      </div>
    </div>
  );
};
