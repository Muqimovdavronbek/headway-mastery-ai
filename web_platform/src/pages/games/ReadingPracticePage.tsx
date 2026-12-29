import React, { useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ArrowLeft, BookOpen, CheckCircle2 } from 'lucide-react';
import { ReadingPassageCard } from '../../components/ReadingPassageCard';
import { useApp } from '../../context/AppContext';
import { READINGS } from '../../data/headway5e';

export const ReadingPracticePage: React.FC = () => {
  const [searchParams] = useSearchParams();
  const initialBook = Number(searchParams.get('book') || '0');
  const [bookFilter, setBookFilter] = useState<number>(
    initialBook === 1 || initialBook === 2 ? initialBook : 0,
  );
  const { progress } = useApp();

  const completedIds = progress.completedReadingIds ?? [];
  const filtered = useMemo(
    () =>
      bookFilter === 0
        ? READINGS
        : READINGS.filter((r) => r.book === bookFilter),
    [bookFilter],
  );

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
            <h1 className="flex items-center gap-2 text-xl font-extrabold">
              <BookOpen className="h-5 w-5 text-emerald-500" />
              Headway 5e O‘qish va Tushunish ({READINGS.length} matn)
            </h1>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Dyslexic-friendly rejim, UK/US audio tinglash va interaktiv savol-javob testlari
            </p>
          </div>
        </div>
        <span className="inline-flex items-center gap-1.5 rounded-2xl border border-emerald-500/30 bg-emerald-500/15 px-3.5 py-2 text-xs font-extrabold text-emerald-500">
          <CheckCircle2 className="h-4 w-4" />
          {completedIds.length}/{READINGS.length} yakunlandi
        </span>
      </div>

      <div className="flex flex-wrap gap-2">
        {[
          { val: 0, label: `Barchasi (${READINGS.length})` },
          { val: 1, label: '1-kitob • Beginner A1 (21 matn)' },
          { val: 2, label: '2-kitob • Elementary A2 (12 matn)' },
        ].map((chip) => (
          <button
            key={chip.val}
            type="button"
            onClick={() => setBookFilter(chip.val)}
            className={`rounded-xl px-3.5 py-2 text-xs font-bold transition ${
              bookFilter === chip.val
                ? 'bg-emerald-500 text-slate-950'
                : 'border border-slate-200 bg-white text-slate-600 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300'
            }`}
          >
            {chip.label}
          </button>
        ))}
      </div>

      <div className="space-y-5">
        {filtered.map((passage) => (
          <ReadingPassageCard key={passage.id} passage={passage} />
        ))}
      </div>
    </div>
  );
};
