import React, { useState } from 'react';
import {
  BookOpen,
  CheckCircle2,
  Eye,
  Volume2,
  XCircle,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { voiceService } from '../services/voiceService';
import type { ReadingPassage } from '../types';

interface ReadingPassageCardProps {
  passage: ReadingPassage;
  compact?: boolean;
}

export const ReadingPassageCard: React.FC<ReadingPassageCardProps> = ({
  passage,
  compact = false,
}) => {
  const { progress, markReadingCompleted, addMistake, showToast } = useApp();
  const [dyslexicMode, setDyslexicMode] = useState(false);
  const [answers, setAnswers] = useState<Record<number, number>>({});
  const [showQuiz, setShowQuiz] = useState(!compact);

  const isCompleted = (progress.completedReadingIds ?? []).includes(passage.id);
  const answeredCount = Object.keys(answers).length;
  const correctCount = passage.questions.filter(
    (q, idx) => answers[idx] === q.correctIndex,
  ).length;

  const handleSelectOption = (qIdx: number, optIdx: number) => {
    if (answers[qIdx] !== undefined) return;
    const q = passage.questions[qIdx];
    const next = { ...answers, [qIdx]: optIdx };
    setAnswers(next);

    if (optIdx !== q.correctIndex) {
      addMistake({
        category: 'grammar',
        topicId: passage.topicId,
        prompt: `[O'qish: ${passage.titleEn}] ${q.question}`,
        correctAnswer: q.options[q.correctIndex],
        userAnswer: q.options[optIdx],
        explanationUz: q.explanationUz,
      });
    }

    if (Object.keys(next).length === passage.questions.length) {
      const score = passage.questions.filter(
        (item, i) => next[i] === item.correctIndex,
      ).length;
      if (!isCompleted) {
        markReadingCompleted(passage.id, passage.topicId);
        showToast(
          `Matn testi yakunlandi (${score}/${passage.questions.length})! +30 XP 🎉`,
          'emerald',
        );
      } else {
        showToast(
          `Natija: ${score}/${passage.questions.length} to'g'ri!`,
          'indigo',
        );
      }
    }
  };

  return (
    <div className="space-y-4 rounded-3xl border border-slate-200 bg-white p-4 sm:p-5 dark:border-slate-800 dark:bg-slate-900">
      {/* Header */}
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-1.5">
            <span className="rounded-lg bg-emerald-500/15 px-2 py-0.5 text-[11px] font-extrabold text-emerald-600 dark:text-emerald-400">
              {passage.book}-kitob • Unit {passage.unit} • {passage.pageRef}
            </span>
            <span className="rounded-lg bg-slate-100 px-2 py-0.5 text-[11px] font-bold text-slate-600 dark:bg-slate-800 dark:text-slate-300">
              {passage.categoryUz}
            </span>
            {isCompleted && (
              <span className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/20 px-2 py-0.5 text-[11px] font-extrabold text-emerald-500">
                <CheckCircle2 className="h-3 w-3" /> O‘qilgan
              </span>
            )}
          </div>
          <h3 className="mt-2 text-base font-extrabold text-slate-900 dark:text-white">
            {passage.titleEn}
          </h3>
          <p className="text-xs font-semibold text-slate-500 dark:text-slate-400">
            🇺🇿 {passage.titleUz}
          </p>
        </div>

        {/* Controls */}
        <div className="flex flex-wrap items-center gap-1.5">
          <button
            type="button"
            onClick={() =>
              voiceService.speak(passage.textEn, progress.ttsAccent)
            }
            className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-500/15 px-3 py-1.5 text-xs font-bold text-emerald-600 transition hover:bg-emerald-500 hover:text-slate-950 dark:text-emerald-400"
          >
            <Volume2 className="h-3.5 w-3.5" />
            Tinglash
          </button>
          <button
            type="button"
            onClick={() =>
              voiceService.speak(passage.textEn, {
                accent: progress.ttsAccent,
                slow: true,
              })
            }
            title="Sekinroq tinglash"
            className="rounded-xl bg-sky-500/15 px-2.5 py-1.5 text-xs font-bold text-sky-500 transition hover:bg-sky-500 hover:text-slate-950"
          >
            🐢 Sekin
          </button>
          <button
            type="button"
            onClick={() => setDyslexicMode((v) => !v)}
            className={`inline-flex items-center gap-1 rounded-xl px-2.5 py-1.5 text-xs font-bold transition ${
              dyslexicMode
                ? 'bg-amber-400 text-slate-950'
                : 'border border-slate-200 bg-slate-100 text-slate-600 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
            }`}
          >
            <Eye className="h-3.5 w-3.5" />
            Qulay shrift
          </button>
        </div>
      </div>

      {/* Reading Body */}
      <div
        className={`whitespace-pre-line rounded-2xl border p-4 transition ${
          dyslexicMode
            ? 'border-amber-300 bg-amber-50 text-[16px] leading-[1.95] tracking-[0.03em] text-slate-900 dark:border-amber-500/40 dark:bg-amber-950/30 dark:text-amber-50'
            : 'border-slate-200 bg-slate-50 text-sm leading-relaxed text-slate-800 dark:border-slate-800 dark:bg-slate-800/50 dark:text-slate-200'
        }`}
      >
        {passage.textEn}
      </div>

      {/* Uzbek Summary */}
      <div className="rounded-2xl border border-indigo-500/20 bg-indigo-500/5 px-4 py-3 text-xs leading-relaxed text-slate-700 dark:text-slate-300">
        <span className="font-extrabold text-indigo-500">Mazmuni: </span>
        {passage.summaryUz}
      </div>

      {/* Key Words */}
      {passage.keyWords.length > 0 && (
        <div className="flex flex-wrap gap-1.5">
          {passage.keyWords.map((kw, i) => (
            <button
              key={i}
              type="button"
              onClick={() => voiceService.speak(kw.en, progress.ttsAccent)}
              className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-slate-50 px-2.5 py-1 text-xs transition hover:border-emerald-500/50 dark:border-slate-700 dark:bg-slate-800"
            >
              <span className="font-bold text-slate-900 dark:text-white">
                {kw.en}
              </span>
              <span className="text-slate-400">—</span>
              <span className="text-slate-600 dark:text-slate-300">
                {kw.uz}
              </span>
            </button>
          ))}
        </div>
      )}

      {/* Comprehension Quiz Toggle & Questions */}
      <div className="border-t border-slate-200 pt-3 dark:border-slate-800">
        <div className="flex items-center justify-between">
          <button
            type="button"
            onClick={() => setShowQuiz((v) => !v)}
            className="inline-flex items-center gap-2 text-xs font-extrabold text-emerald-600 dark:text-emerald-400"
          >
            <BookOpen className="h-4 w-4" />
            Matn bo‘yicha savollar ({passage.questions.length} ta)
            {answeredCount > 0 && (
              <span className="rounded-lg bg-emerald-500/15 px-2 py-0.5">
                {correctCount}/{passage.questions.length}
              </span>
            )}
          </button>
          {answeredCount === passage.questions.length && (
            <button
              type="button"
              onClick={() => setAnswers({})}
              className="text-[11px] font-bold text-slate-400 hover:text-emerald-500"
            >
              Qayta yechish
            </button>
          )}
        </div>

        {showQuiz && (
          <div className="mt-3 space-y-3">
            {passage.questions.map((q, qIdx) => {
              const picked = answers[qIdx];
              const isAnswered = picked !== undefined;
              return (
                <div
                  key={qIdx}
                  className="rounded-2xl border border-slate-200 bg-slate-50/70 p-3.5 dark:border-slate-800 dark:bg-slate-800/40"
                >
                  <p className="text-xs font-extrabold text-slate-900 dark:text-white">
                    {qIdx + 1}. {q.question}
                  </p>
                  <div className="mt-2.5 grid grid-cols-1 gap-1.5 sm:grid-cols-2">
                    {q.options.map((opt, optIdx) => {
                      const isCorrectOpt = optIdx === q.correctIndex;
                      const isPicked = picked === optIdx;
                      let cls =
                        'border-slate-200 bg-white text-slate-700 hover:border-emerald-500/50 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200';
                      if (isAnswered) {
                        if (isCorrectOpt) {
                          cls =
                            'border-emerald-500 bg-emerald-500/15 text-emerald-700 dark:text-emerald-300';
                        } else if (isPicked) {
                          cls =
                            'border-rose-500 bg-rose-500/15 text-rose-600 dark:text-rose-300';
                        } else {
                          cls =
                            'border-slate-200 bg-white/50 text-slate-400 dark:border-slate-800 dark:bg-slate-900/50';
                        }
                      }
                      return (
                        <button
                          key={optIdx}
                          type="button"
                          disabled={isAnswered}
                          onClick={() => handleSelectOption(qIdx, optIdx)}
                          className={`flex items-center justify-between rounded-xl border px-3 py-2 text-left text-xs font-bold transition ${cls}`}
                        >
                          <span>{opt}</span>
                          {isAnswered && isCorrectOpt && (
                            <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-500" />
                          )}
                          {isAnswered && isPicked && !isCorrectOpt && (
                            <XCircle className="h-4 w-4 shrink-0 text-rose-500" />
                          )}
                        </button>
                      );
                    })}
                  </div>
                  {isAnswered && (
                    <p className="mt-2 text-[11px] font-medium text-slate-600 dark:text-slate-400">
                      💡 {q.explanationUz}
                    </p>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};
