import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowRight,
  CheckSquare,
  Grid2x2,
  Layers,
  Puzzle,
  SpellCheck,
  Zap,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { BOOKS_META } from '../data/curriculum';

export const GamesHubPage: React.FC = () => {
  const navigate = useNavigate();
  const { progress, mistakes } = useApp();
  const [selectedBook, setSelectedBook] = useState<number>(0);

  const query = selectedBook > 0 ? `?book=${selectedBook}` : '';

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-extrabold tracking-tight">
            O‘yinlar va Mashqlar
          </h1>
          <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
            O‘ynab o‘rganing — XP, kombo va streak yig‘ing
          </p>
        </div>
        <div className="inline-flex items-center gap-2 rounded-2xl border border-indigo-500/30 bg-indigo-500/15 px-4 py-2 text-sm font-extrabold text-indigo-500 dark:text-indigo-300">
          <Zap className="h-4 w-4" />
          {progress.totalXp} XP
        </div>
      </div>

      {/* Book Filter */}
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          onClick={() => setSelectedBook(0)}
          className={`rounded-xl px-3.5 py-1.5 text-xs font-bold transition ${
            selectedBook === 0
              ? 'bg-emerald-500 text-slate-950'
              : 'border border-slate-200 bg-white text-slate-600 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300'
          }`}
        >
          Barcha kitoblar
        </button>
        {BOOKS_META.map((b) => (
          <button
            key={b.book}
            type="button"
            onClick={() => setSelectedBook(b.book)}
            className={`rounded-xl border px-3 py-1.5 text-xs font-bold transition ${
              selectedBook === b.book
                ? 'border-transparent text-white'
                : 'border-slate-200 bg-white text-slate-600 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300'
            }`}
            style={
              selectedBook === b.book ? { backgroundColor: b.color } : undefined
            }
          >
            {b.book}-kitob ({b.cefr})
          </button>
        ))}
      </div>

      {/* Mistake Review Vault Banner */}
      <button
        type="button"
        onClick={() => navigate('/games/mistakes')}
        className="flex w-full items-center justify-between gap-4 rounded-3xl border border-rose-500/35 bg-rose-500/10 p-5 text-left transition hover:bg-rose-500/15"
      >
        <div className="flex items-center gap-4">
          <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-rose-500/20 text-rose-500">
            <AlertTriangle className="h-6 w-6" />
          </div>
          <div>
            <h2 className="text-base font-extrabold text-rose-500">
              Xatolar Banki ({mistakes.length} ta)
            </h2>
            <p className="mt-0.5 text-xs text-slate-600 dark:text-slate-300">
              {mistakes.length === 0
                ? 'Hozircha xatolar yo‘q! Barcha mashqlarni a’lo bajaryapsiz.'
                : 'O‘tkazib yuborilgan so‘z, gap va grammatika xatolarini qayta yechib tozalang.'}
            </p>
          </div>
        </div>
        <ArrowRight className="h-5 w-5 shrink-0 text-rose-500" />
      </button>

      {/* Grammar & Sentence Section */}
      <section className="space-y-3">
        <h2 className="text-base font-extrabold">Grammatika va Gap Tuzish</h2>
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          <button
            type="button"
            onClick={() => navigate(`/games/sentence-builder${query}`)}
            className="group flex items-center justify-between gap-4 rounded-3xl border border-slate-200 bg-white p-5 text-left transition hover:-translate-y-0.5 hover:border-indigo-500/50 hover:shadow-lg dark:border-slate-800 dark:bg-slate-900"
          >
            <div className="flex items-start gap-4">
              <div className="flex h-13 w-13 shrink-0 items-center justify-center rounded-2xl bg-indigo-500/15 text-indigo-500">
                <Puzzle className="h-7 w-7" />
              </div>
              <div>
                <span className="rounded-lg bg-indigo-500/15 px-2 py-0.5 text-[11px] font-extrabold text-indigo-500">
                  Sentence Builder
                </span>
                <h3 className="mt-1.5 text-base font-extrabold">
                  Gap Tuzish O‘yini
                </h3>
                <p className="mt-1 text-xs leading-relaxed text-slate-500 dark:text-slate-400">
                  O‘zbekcha gapdan aralashtirilgan inglizcha so‘zlarni to‘g‘ri
                  tartibda yig‘ing + TTS talaffuz
                </p>
              </div>
            </div>
            <ArrowRight className="h-5 w-5 shrink-0 text-slate-400 transition group-hover:translate-x-1 group-hover:text-indigo-500" />
          </button>

          <button
            type="button"
            onClick={() => navigate(`/games/grammar-drills${query}`)}
            className="group flex items-center justify-between gap-4 rounded-3xl border border-slate-200 bg-white p-5 text-left transition hover:-translate-y-0.5 hover:border-amber-500/50 hover:shadow-lg dark:border-slate-800 dark:bg-slate-900"
          >
            <div className="flex items-start gap-4">
              <div className="flex h-13 w-13 shrink-0 items-center justify-center rounded-2xl bg-amber-500/15 text-amber-500">
                <CheckSquare className="h-7 w-7" />
              </div>
              <div>
                <span className="rounded-lg bg-amber-500/15 px-2 py-0.5 text-[11px] font-extrabold text-amber-500">
                  Grammar Drills
                </span>
                <h3 className="mt-1.5 text-base font-extrabold">
                  Grammatika Mashqlari
                </h3>
                <p className="mt-1 text-xs leading-relaxed text-slate-500 dark:text-slate-400">
                  Bo‘sh joyni to‘ldirish, test va xatoni topish (74 mavzu
                  qoidalari asosida)
                </p>
              </div>
            </div>
            <ArrowRight className="h-5 w-5 shrink-0 text-slate-400 transition group-hover:translate-x-1 group-hover:text-amber-500" />
          </button>
        </div>
      </section>

      {/* 4 Vocabulary Mini-Games */}
      <section className="space-y-3">
        <h2 className="text-base font-extrabold">
          Lug‘at Mini-O‘yinlari (4 tur)
        </h2>
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
          {[
            {
              title: 'Kartochkalar',
              subtitle: '3D aylantirish + SM-2 oraliq takrorlash + UK/US TTS',
              path: `/games/flashcards${query}`,
              icon: Layers,
              iconBg: 'bg-emerald-500/15 text-emerald-500',
              hoverBorder: 'hover:border-emerald-500/50',
            },
            {
              title: 'Juftini Top',
              subtitle: 'Vaqtli 6-juftlik moslash o‘yini + Combo XP bonusi',
              path: `/games/match-pairs${query}`,
              icon: Grid2x2,
              iconBg: 'bg-sky-500/15 text-sky-500',
              hoverBorder: 'hover:border-sky-500/50',
            },
            {
              title: 'Tezkor Test',
              subtitle: '4 variantli 12 soniyali taymerli test + streak',
              path: `/games/speed-quiz${query}`,
              icon: Zap,
              iconBg: 'bg-violet-500/15 text-violet-500',
              hoverBorder: 'hover:border-violet-500/50',
            },
            {
              title: "Harflarni Yig'",
              subtitle: 'Aralash harflardan inglizcha so‘z yasash + audio yordam',
              path: `/games/word-scramble${query}`,
              icon: SpellCheck,
              iconBg: 'bg-rose-500/15 text-rose-500',
              hoverBorder: 'hover:border-rose-500/50',
            },
          ].map((g) => {
            const Icon = g.icon;
            return (
              <button
                key={g.title}
                type="button"
                onClick={() => navigate(g.path)}
                className={`group flex flex-col justify-between rounded-3xl border border-slate-200 bg-white p-5 text-left transition hover:-translate-y-0.5 hover:shadow-lg dark:border-slate-800 dark:bg-slate-900 ${g.hoverBorder}`}
              >
                <div
                  className={`flex h-12 w-12 items-center justify-center rounded-2xl ${g.iconBg}`}
                >
                  <Icon className="h-6 w-6" />
                </div>
                <div className="mt-5">
                  <h3 className="text-base font-extrabold">{g.title}</h3>
                  <p className="mt-1 text-xs leading-relaxed text-slate-500 dark:text-slate-400">
                    {g.subtitle}
                  </p>
                </div>
              </button>
            );
          })}
        </div>
      </section>
    </div>
  );
};
