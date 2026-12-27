import React, { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ArrowLeft, Flame, Timer, Trophy, Volume2 } from 'lucide-react';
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

interface QuizQuestion {
  card: VocabCard;
  options: string[];
  correctAnswer: string;
}

export const SpeedQuizGamePage: React.FC = () => {
  const [params] = useSearchParams();
  const bookParam = params.get('book') ? Number(params.get('book')) : 0;
  const { progress, vocab, addXp, addMistake } = useApp();

  const buildQuestions = (): QuizQuestion[] => {
    const pool = bookParam > 0 ? vocab.filter((c) => c.book === bookParam) : vocab;
    const picked = shuffle(pool).slice(0, 10);
    return picked.map((card) => {
      const distractors = shuffle(vocab.filter((v) => v.id !== card.id))
        .slice(0, 3)
        .map((v) => v.translationUz);
      return {
        card,
        correctAnswer: card.translationUz,
        options: shuffle([card.translationUz, ...distractors]),
      };
    });
  };

  const [questions, setQuestions] = useState<QuizQuestion[]>(buildQuestions);
  const [index, setIndex] = useState(0);
  const [timeLeft, setTimeLeft] = useState(12);
  const [picked, setPicked] = useState<string | null>(null);
  const [score, setScore] = useState(0);
  const [streak, setStreak] = useState(0);
  const [finished, setFinished] = useState(false);

  const q = questions[index];

  const advance = () => {
    if (index + 1 >= questions.length) {
      setFinished(true);
    } else {
      setIndex((i) => i + 1);
      setPicked(null);
      setTimeLeft(12);
    }
  };

  useEffect(() => {
    if (finished || picked !== null || !q) return;
    if (timeLeft <= 0) {
      setPicked('__TIMEOUT__');
      setStreak(0);
      addMistake({
        category: 'vocab',
        topicId: q.card.topicId,
        prompt: `${q.card.word} — tarjimasi nima?`,
        correctAnswer: q.correctAnswer,
        userAnswer: 'Vaqt tugadi',
        explanationUz: `Namuna: "${q.card.exampleEn}"`,
      });
      const t = setTimeout(advance, 900);
      return () => clearTimeout(t);
    }
    const timer = setTimeout(() => setTimeLeft((s) => s - 1), 1000);
    return () => clearTimeout(timer);
  }, [timeLeft, finished, picked, index]);

  const handlePick = (opt: string) => {
    if (picked !== null || !q) return;
    setPicked(opt);
    if (opt === q.correctAnswer) {
      const nextStreak = streak + 1;
      setStreak(nextStreak);
      setScore((s) => s + 1);
      addXp(10 + nextStreak * 2);
    } else {
      setStreak(0);
      addMistake({
        category: 'vocab',
        topicId: q.card.topicId,
        prompt: `${q.card.word} — tarjimasi nima?`,
        correctAnswer: q.correctAnswer,
        userAnswer: opt,
        explanationUz: `Namuna: "${q.card.exampleEn}"`,
      });
    }
    setTimeout(advance, 850);
  };

  if (finished || !q) {
    return (
      <div className="mx-auto max-w-xl rounded-3xl border border-violet-500/35 bg-white p-8 text-center shadow-lg dark:bg-slate-900">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-3xl bg-violet-500/15 text-violet-500">
          <Trophy className="h-9 w-9" />
        </div>
        <h1 className="mt-4 text-2xl font-extrabold">Tezkor Test yakunlandi!</h1>
        <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
          Natija: <strong className="text-emerald-500">{score}</strong> /{' '}
          <strong>{questions.length}</strong> to‘g‘ri javob!
        </p>
        <div className="mt-6 flex justify-center gap-3">
          <button
            type="button"
            onClick={() => {
              setQuestions(buildQuestions());
              setIndex(0);
              setPicked(null);
              setScore(0);
              setStreak(0);
              setTimeLeft(12);
              setFinished(false);
            }}
            className="rounded-2xl bg-violet-500 px-6 py-3 text-xs font-extrabold text-white"
          >
            Qayta boshlash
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
        <div className="flex items-center gap-2">
          <span className="inline-flex items-center gap-1 rounded-xl bg-amber-500/15 px-3 py-1.5 text-xs font-extrabold text-amber-500">
            <Flame className="h-4 w-4" /> {streak}
          </span>
          <span
            className={`inline-flex items-center gap-1 rounded-xl px-3 py-1.5 text-xs font-extrabold ${
              timeLeft <= 4
                ? 'animate-pulse bg-rose-500/20 text-rose-500'
                : 'bg-violet-500/15 text-violet-400'
            }`}
          >
            <Timer className="h-4 w-4" /> {timeLeft}s
          </span>
        </div>
      </div>

      <div className="rounded-3xl border border-slate-200 bg-white p-6 text-center dark:border-slate-800 dark:bg-slate-900">
        <span className="text-xs font-bold text-slate-400">
          Savol {index + 1} / {questions.length}
        </span>

        <div className="mt-4 flex items-center justify-center gap-3">
          <h1 className="text-3xl font-extrabold">{q.card.word}</h1>
          <button
            type="button"
            onClick={() => voiceService.speak(q.card.word, progress.ttsAccent)}
            className="flex h-10 w-10 items-center justify-center rounded-xl bg-violet-500/15 text-violet-400 hover:bg-violet-500 hover:text-white"
          >
            <Volume2 className="h-5 w-5" />
          </button>
        </div>
        {q.card.phonetic && (
          <p className="mt-1 text-xs text-slate-400">{q.card.phonetic}</p>
        )}

        <div className="mt-6 grid grid-cols-1 gap-2.5 sm:grid-cols-2">
          {q.options.map((opt) => {
            let cls =
              'border-slate-200 bg-slate-50 hover:border-violet-400 dark:border-slate-700 dark:bg-slate-800/60';
            if (picked !== null) {
              if (opt === q.correctAnswer) {
                cls = 'border-emerald-500 bg-emerald-500/20 text-emerald-500';
              } else if (opt === picked) {
                cls = 'border-rose-500 bg-rose-500/20 text-rose-500';
              } else {
                cls = 'opacity-45 border-slate-200 dark:border-slate-800';
              }
            }
            return (
              <button
                key={opt}
                type="button"
                disabled={picked !== null}
                onClick={() => handlePick(opt)}
                className={`rounded-2xl border p-4 text-sm font-extrabold transition ${cls}`}
              >
                {opt}
              </button>
            );
          })}
        </div>
      </div>
    </div>
  );
};
