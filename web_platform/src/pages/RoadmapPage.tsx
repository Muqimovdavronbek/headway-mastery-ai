import React, { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  CheckCircle2,
  Compass,
  Library,
  Lock,
  Play,
  Search,
  Sparkles,
  Star,
  Video,
} from 'lucide-react';
import {
  getTopicProgress,
  getTopicStarCount,
  isTopicCompleted,
  useApp,
} from '../context/AppContext';
import {
  BOOKS_META,
  TOPICS,
  TOTAL_DAYS,
  TOTAL_TOPICS,
  formatUnitTag,
  getBookMeta,
} from '../data/curriculum';

export const RoadmapPage: React.FC = () => {
  const navigate = useNavigate();
  const {
    progress,
    metrics,
    isTopicUnlocked,
    setFreeExploreMode,
    setPlaylistsOpen,
    showToast,
  } = useApp();

  const [selectedBook, setSelectedBook] = useState<number>(0); // 0 = all
  const [searchQuery, setSearchQuery] = useState('');

  const filteredTopics = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return TOPICS.filter((t) => {
      if (selectedBook > 0 && t.book !== selectedBook) return false;
      if (!q) return true;
      return (
        t.titleUz.toLowerCase().includes(q) ||
        t.grammarSummaryUz.toLowerCase().includes(q) ||
        `${t.day}-kun`.includes(q) ||
        `${t.id}`.includes(q)
      );
    });
  }, [selectedBook, searchQuery]);

  // Group filtered topics by day
  const groupedByDay = useMemo(() => {
    const map = new Map<number, typeof TOPICS>();
    for (const t of filteredTopics) {
      const list = map.get(t.day) ?? [];
      list.push(t);
      map.set(t.day, list);
    }
    return Array.from(map.entries()).sort((a, b) => a[0] - b[0]);
  }, [filteredTopics]);

  const overallPct = Math.round((metrics.completedCount / TOTAL_TOPICS) * 100);
  const missionPct =
    metrics.todayTopics.length > 0
      ? Math.round((metrics.completedTodayCount / metrics.todayTopics.length) * 100)
      : 0;

  return (
    <div className="space-y-6">
      {/* Hero Mission Banner */}
      <section className="relative overflow-hidden rounded-3xl border border-emerald-500/25 bg-gradient-to-br from-slate-900 via-slate-900 to-emerald-950/80 p-6 text-white shadow-xl sm:p-7">
        <div className="pointer-events-none absolute -right-20 -top-20 h-64 w-64 rounded-full bg-emerald-500/20 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-24 left-1/3 h-64 w-64 rounded-full bg-indigo-500/20 blur-3xl" />

        <div className="relative flex flex-col gap-6 lg:flex-row lg:items-center lg:justify-between">
          <div className="max-w-2xl space-y-3">
            <div className="inline-flex items-center gap-2 rounded-full border border-emerald-400/30 bg-emerald-500/15 px-3 py-1 text-xs font-bold text-emerald-300">
              <Sparkles className="h-3.5 w-3.5" />
              {metrics.currentDay}-kun / {TOTAL_DAYS} • Headway 1–6 (A1 → C1)
            </div>
            <h2 className="text-2xl font-extrabold tracking-tight sm:text-3xl">
              Bugungi missiya: {metrics.completedTodayCount}/
              {metrics.todayTopics.length} mavzu bajarildi
            </h2>
            <p className="text-sm leading-relaxed text-slate-300">
              Har kuni atigi 3 ta mavzuni video dars, SM-2 lug‘at va interaktiv
              o‘yinlar bilan mustahkamlang — 25 kunda C1 darajagacha to‘liq
              tizimli yo‘l xaritasi!
            </p>

            {/* Progress Bars */}
            <div className="grid max-w-xl grid-cols-1 gap-3 pt-1 sm:grid-cols-2">
              <div className="rounded-2xl border border-white/10 bg-white/5 p-3">
                <div className="flex items-center justify-between text-xs font-bold">
                  <span className="text-slate-300">Bugungi missiya</span>
                  <span className="text-emerald-400">{missionPct}%</span>
                </div>
                <div className="mt-2 h-2 overflow-hidden rounded-full bg-white/10">
                  <div
                    className="h-full rounded-full bg-emerald-400 transition-all duration-500"
                    style={{ width: `${missionPct}%` }}
                  />
                </div>
              </div>
              <div className="rounded-2xl border border-white/10 bg-white/5 p-3">
                <div className="flex items-center justify-between text-xs font-bold">
                  <span className="text-slate-300">Umumiy dastur</span>
                  <span className="text-indigo-300">
                    {metrics.completedCount}/{TOTAL_TOPICS} ({overallPct}%)
                  </span>
                </div>
                <div className="mt-2 h-2 overflow-hidden rounded-full bg-white/10">
                  <div
                    className="h-full rounded-full bg-indigo-400 transition-all duration-500"
                    style={{ width: `${overallPct}%` }}
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Today's 3 Topics Quick-Launch */}
          <div className="w-full shrink-0 space-y-2 lg:w-80">
            <p className="text-xs font-bold uppercase tracking-wider text-slate-400">
              Bugungi darslar ({metrics.currentDay}-kun)
            </p>
            {metrics.todayTopics.map((topic) => {
              const tp = getTopicProgress(progress, topic.id);
              const done = isTopicCompleted(tp, topic.videoIds);
              return (
                <button
                  key={topic.id}
                  type="button"
                  onClick={() => navigate(`/classroom/${topic.id}`)}
                  className="flex w-full items-center gap-3 rounded-2xl border border-white/10 bg-white/5 px-3.5 py-2.5 text-left transition hover:border-emerald-400/50 hover:bg-white/10"
                >
                  <span
                    className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-xl text-xs font-extrabold ${
                      done
                        ? 'bg-emerald-500 text-slate-950'
                        : 'bg-indigo-500/30 text-indigo-200'
                    }`}
                  >
                    {done ? <CheckCircle2 className="h-4 w-4" /> : topic.id}
                  </span>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-xs font-bold text-white">
                      {topic.titleUz}
                    </p>
                    <p className="text-[11px] text-slate-400">
                      {formatUnitTag(topic)} • {topic.videoIds.length} video
                    </p>
                  </div>
                  <Play className="h-4 w-4 shrink-0 text-emerald-400" />
                </button>
              );
            })}
          </div>
        </div>
      </section>

      {/* Controls Bar: Book Filter + Search + Free Explore + Library */}
      <section className="space-y-3">
        <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
          {/* Search Input */}
          <div className="relative flex-1 max-w-md">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <input
              type="search"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Mavzu, grammatika yoki kunni qidiring..."
              className="w-full rounded-2xl border border-slate-200 bg-white py-2.5 pl-10 pr-4 text-sm font-medium outline-none transition focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 dark:border-slate-800 dark:bg-slate-900"
            />
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => {
                const next = !progress.freeExploreMode;
                setFreeExploreMode(next);
                showToast(
                  next
                    ? 'Erkin rejim yoqildi — barcha 74 mavzu ochildi! 🔓'
                    : 'Ketma-ket rejim qayta yoqildi.',
                  'indigo',
                );
              }}
              className={`inline-flex items-center gap-2 rounded-2xl border px-3.5 py-2 text-xs font-bold transition ${
                progress.freeExploreMode
                  ? 'border-indigo-500/40 bg-indigo-500/15 text-indigo-500 dark:text-indigo-300'
                  : 'border-slate-200 bg-white text-slate-700 hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300 dark:hover:bg-slate-800'
              }`}
            >
              <Compass className="h-4 w-4" />
              Erkin rejim: {progress.freeExploreMode ? 'Yoqilgan' : "O'chiq"}
            </button>

            <button
              type="button"
              onClick={() => setPlaylistsOpen(true)}
              className="inline-flex items-center gap-2 rounded-2xl border border-emerald-500/35 bg-emerald-500/10 px-3.5 py-2 text-xs font-bold text-emerald-600 transition hover:bg-emerald-500/20 dark:text-emerald-400"
            >
              <Library className="h-4 w-4" />
              Kutubxona
            </button>
          </div>
        </div>

        {/* Book Filter Pills */}
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={() => setSelectedBook(0)}
            className={`rounded-xl px-3.5 py-1.5 text-xs font-bold transition ${
              selectedBook === 0
                ? 'bg-emerald-500 text-slate-950 shadow-xs'
                : 'border border-slate-200 bg-white text-slate-600 hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300 dark:hover:bg-slate-800'
            }`}
          >
            Barcha kitoblar (74)
          </button>
          {BOOKS_META.map((b) => {
            const active = selectedBook === b.book;
            return (
              <button
                key={b.book}
                type="button"
                onClick={() => setSelectedBook(b.book)}
                className={`inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold transition ${
                  active
                    ? 'border-transparent text-white shadow-xs'
                    : 'border-slate-200 bg-white text-slate-700 hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300 dark:hover:bg-slate-800'
                }`}
                style={active ? { backgroundColor: b.color } : undefined}
              >
                <span
                  className="h-2 w-2 rounded-full"
                  style={{ backgroundColor: active ? '#fff' : b.color }}
                />
                {b.book}-kitob ({b.cefr})
              </button>
            );
          })}
        </div>
      </section>

      {/* 25-Day Roadmap Path */}
      {groupedByDay.length === 0 ? (
        <div className="rounded-3xl border border-slate-200 bg-white p-10 text-center dark:border-slate-800 dark:bg-slate-900">
          <p className="text-sm font-bold text-slate-500">
            Qidiruv bo‘yicha mavzu topilmadi.
          </p>
        </div>
      ) : (
        <section className="space-y-6">
          {groupedByDay.map(([day, dayTopics]) => {
            const primaryBook = getBookMeta(dayTopics[0].book);
            const dayCompletedCount = dayTopics.filter((t) =>
              metrics.completedTopicIds.has(t.id),
            ).length;
            const isCurrentDay = day === metrics.currentDay;
            const isDayDone = dayCompletedCount === dayTopics.length;

            return (
              <div
                key={day}
                className={`rounded-3xl border p-4 transition sm:p-5 ${
                  isCurrentDay
                    ? 'border-emerald-500/45 bg-emerald-500/[0.04] shadow-md shadow-emerald-500/5 dark:bg-emerald-500/[0.06]'
                    : 'border-slate-200 bg-white dark:border-slate-800/90 dark:bg-slate-900/70'
                }`}
              >
                {/* Day Header */}
                <div className="mb-4 flex flex-wrap items-center justify-between gap-2">
                  <div className="flex items-center gap-3">
                    <span
                      className="flex h-10 w-10 items-center justify-center rounded-2xl text-sm font-extrabold text-white shadow-sm"
                      style={{ backgroundColor: primaryBook.color }}
                    >
                      {day}
                    </span>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="text-base font-extrabold">
                          {day}-kun
                        </h3>
                        {isCurrentDay && (
                          <span className="rounded-full bg-emerald-500 px-2.5 py-0.5 text-[10px] font-extrabold uppercase tracking-wide text-slate-950">
                            Joriy kun
                          </span>
                        )}
                        {isDayDone && (
                          <span className="inline-flex items-center gap-1 rounded-full bg-emerald-500/15 px-2 py-0.5 text-[11px] font-bold text-emerald-500">
                            <CheckCircle2 className="h-3 w-3" /> Bajarildi
                          </span>
                        )}
                      </div>
                      <p className="text-xs font-semibold text-slate-500 dark:text-slate-400">
                        {primaryBook.titleUz}
                      </p>
                    </div>
                  </div>
                  <span className="rounded-xl border border-slate-200 bg-slate-100 px-3 py-1 text-xs font-extrabold text-slate-600 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300">
                    {dayCompletedCount}/{dayTopics.length} mavzu
                  </span>
                </div>

                {/* Day Topics Grid */}
                <div className="grid grid-cols-1 gap-3 md:grid-cols-3">
                  {dayTopics.map((topic) => {
                    const tp = getTopicProgress(progress, topic.id);
                    const completed = isTopicCompleted(tp, topic.videoIds);
                    const unlocked = isTopicUnlocked(topic.id);
                    const stars = getTopicStarCount(tp);
                    const bookMeta = getBookMeta(topic.book);

                    return (
                      <button
                        key={topic.id}
                        type="button"
                        onClick={() => {
                          if (!unlocked) {
                            showToast(
                              'Avvalgi mavzularni bajaring yoki tepadan "Erkin rejim"ni yoqing!',
                              'amber',
                            );
                            return;
                          }
                          navigate(`/classroom/${topic.id}`);
                        }}
                        className={`group flex flex-col justify-between rounded-2xl border p-4 text-left transition ${
                          completed
                            ? 'border-emerald-500/40 bg-emerald-500/10 hover:border-emerald-400'
                            : unlocked
                              ? 'border-slate-200 bg-slate-50 hover:-translate-y-0.5 hover:border-indigo-400/60 hover:shadow-md dark:border-slate-800 dark:bg-slate-800/50 dark:hover:bg-slate-800'
                              : 'cursor-not-allowed border-slate-200/70 bg-slate-100/70 opacity-65 dark:border-slate-800/60 dark:bg-slate-900/40'
                        }`}
                      >
                        <div>
                          <div className="flex items-center justify-between gap-2">
                            <span
                              className={`rounded-lg border px-2 py-0.5 text-[11px] font-bold ${bookMeta.badgeClass}`}
                            >
                              #{topic.id} • {formatUnitTag(topic)}
                            </span>
                            {completed ? (
                              <CheckCircle2 className="h-5 w-5 text-emerald-500" />
                            ) : unlocked ? (
                              <span className="flex h-7 w-7 items-center justify-center rounded-xl bg-indigo-500/15 text-indigo-500 transition group-hover:bg-indigo-500 group-hover:text-white dark:text-indigo-300">
                                <Play className="h-3.5 w-3.5 fill-current" />
                              </span>
                            ) : (
                              <Lock className="h-4 w-4 text-slate-400" />
                            )}
                          </div>

                          <h4 className="mt-2.5 text-sm font-extrabold leading-snug text-slate-900 dark:text-white">
                            {topic.titleUz}
                          </h4>
                          <p className="mt-1.5 line-clamp-2 text-xs leading-relaxed text-slate-500 dark:text-slate-400">
                            {topic.grammarSummaryUz}
                          </p>
                        </div>

                        <div className="mt-4 flex items-center justify-between border-t border-slate-200/80 pt-3 dark:border-slate-700/60">
                          <span className="inline-flex items-center gap-1 text-[11px] font-semibold text-slate-500 dark:text-slate-400">
                            <Video className="h-3.5 w-3.5" />
                            {tp.watchedVideoIds.length}/{topic.videoIds.length} video
                          </span>

                          {/* 3 Stars */}
                          <div className="flex items-center gap-0.5" aria-label={`${stars} yulduz`}>
                            {[1, 2, 3].map((n) => (
                              <Star
                                key={n}
                                className={`h-3.5 w-3.5 ${
                                  n <= stars
                                    ? 'fill-amber-400 text-amber-400'
                                    : 'text-slate-300 dark:text-slate-700'
                                }`}
                              />
                            ))}
                          </div>
                        </div>
                      </button>
                    );
                  })}
                </div>
              </div>
            );
          })}
        </section>
      )}
    </div>
  );
};
