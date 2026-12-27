import React from 'react';
import { Link } from 'react-router-dom';
import {
  ArrowLeft,
  CheckCircle2,
  Sparkles,
  Trash2,
  Volume2,
} from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { voiceService } from '../../services/voiceService';

export const MistakeVaultPage: React.FC = () => {
  const { progress, mistakes, removeMistake, clearMistakes, addXp, showToast } =
    useApp();

  const categoryLabel = (cat: string) => {
    if (cat === 'vocab') return "Lug'at";
    if (cat === 'sentence') return 'Gap tuzish';
    return 'Grammatika';
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <Link
            to="/games"
            className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold text-slate-700 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200"
          >
            <ArrowLeft className="h-4 w-4" /> O‘yinlar
          </Link>
          <div>
            <h1 className="text-xl font-extrabold">
              Xatolar Banki ({mistakes.length})
            </h1>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Xatolaringizni ko‘rib chiqib, o‘zlashtirganingizdan so‘ng tozalang
            </p>
          </div>
        </div>

        {mistakes.length > 0 && (
          <button
            type="button"
            onClick={() => {
              clearMistakes();
              showToast('Barcha xatolar tozalandi!');
            }}
            className="inline-flex items-center gap-1.5 rounded-xl border border-rose-500/30 bg-rose-500/10 px-3.5 py-2 text-xs font-bold text-rose-500 hover:bg-rose-500/20"
          >
            <Trash2 className="h-4 w-4" />
            Barchasini tozalash
          </button>
        )}
      </div>

      {mistakes.length === 0 ? (
        <div className="flex flex-col items-center rounded-3xl border border-emerald-500/30 bg-emerald-500/5 p-12 text-center">
          <Sparkles className="h-12 w-12 text-emerald-500" />
          <h2 className="mt-3 text-lg font-extrabold">
            Xatolar Banki bo‘sh!
          </h2>
          <p className="mt-1 max-w-md text-xs text-slate-500 dark:text-slate-400">
            Ajoyib natija! O‘yinlar yoki lug‘at mashqlarida xato qilsangiz, ular
            shu yerda avtomatik jamlanadi.
          </p>
          <Link
            to="/games"
            className="mt-5 rounded-2xl bg-emerald-500 px-5 py-2.5 text-xs font-extrabold text-slate-950"
          >
            O‘yinlarga o‘tish
          </Link>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {mistakes.map((m) => (
            <div
              key={m.id}
              className="flex flex-col justify-between rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900"
            >
              <div>
                <div className="flex items-center justify-between gap-2">
                  <span className="rounded-lg bg-rose-500/15 px-2.5 py-0.5 text-[11px] font-extrabold text-rose-500">
                    {categoryLabel(m.category)} • Mavzu #{m.topicId}
                  </span>
                  <button
                    type="button"
                    onClick={() => {
                      const speakText =
                        m.category === 'vocab'
                          ? m.prompt.split('—')[0].replace(/["']/g, '').trim()
                          : m.correctAnswer;
                      voiceService.speak(speakText, progress.ttsAccent);
                    }}
                    className="flex h-8 w-8 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-500 hover:bg-emerald-500 hover:text-slate-950"
                  >
                    <Volume2 className="h-4 w-4" />
                  </button>
                </div>

                <p className="mt-3 text-sm font-bold">{m.prompt}</p>

                <div className="mt-3 space-y-1.5 rounded-2xl bg-slate-50 p-3 text-xs dark:bg-slate-800/60">
                  <p className="text-rose-500">
                    ❌ Sizning javob: <strong>{m.userAnswer}</strong>
                  </p>
                  <p className="text-emerald-600 dark:text-emerald-400">
                    ✅ To‘g‘ri javob: <strong>{m.correctAnswer}</strong>
                  </p>
                  <p className="pt-1 text-slate-500 dark:text-slate-400">
                    💡 {m.explanationUz}
                  </p>
                </div>
              </div>

              <button
                type="button"
                onClick={() => {
                  removeMistake(m.id);
                  addXp(10);
                  showToast('Xato o‘zlashtirildi! +10 XP ✨');
                }}
                className="mt-4 inline-flex w-full items-center justify-center gap-2 rounded-xl bg-emerald-500/15 py-2.5 text-xs font-extrabold text-emerald-600 transition hover:bg-emerald-500 hover:text-slate-950 dark:text-emerald-400"
              >
                <CheckCircle2 className="h-4 w-4" />
                O‘rgandim, tozalash (+10 XP)
              </button>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};
