import React from 'react';
import { NavLink, Outlet, useLocation } from 'react-router-dom';
import {
  BookOpen,
  Bot,
  Download,
  Flame,
  Gamepad2,
  Library,
  Map,
  Moon,
  Sun,
  User,
  Zap,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { TOTAL_TOPICS } from '../data/curriculum';
import { CelebrationDialog } from './CelebrationDialog';
import { PlaylistsDialog } from './PlaylistsDialog';

const NAV_ITEMS = [
  { to: '/', label: "Yo'l xaritasi", shortLabel: 'Xarita', icon: Map, end: true },
  { to: '/games', label: "O'yinlar", shortLabel: "O'yinlar", icon: Gamepad2, end: false },
  { to: '/tutor', label: 'AI Ustoz', shortLabel: 'AI Ustoz', icon: Bot, end: false },
  { to: '/vocabulary', label: "Lug'at (SM-2)", shortLabel: "Lug'at", icon: BookOpen, end: false },
  { to: '/profile', label: 'Profil', shortLabel: 'Profil', icon: User, end: false },
];

const APK_RELEASE_URL =
  'https://github.com/Muqimovdavronbek/headway-mastery-ai/releases/tag/v1.0.0';

export const AppShell: React.FC = () => {
  const {
    progress,
    metrics,
    mistakes,
    setDarkMode,
    playlistsOpen,
    setPlaylistsOpen,
    celebrationDay,
    dismissCelebration,
    toasts,
  } = useApp();
  const location = useLocation();

  const progressPct = Math.round((metrics.completedCount / TOTAL_TOPICS) * 100);
  const missionPct =
    metrics.todayTopics.length > 0
      ? Math.round((metrics.completedTodayCount / metrics.todayTopics.length) * 100)
      : 0;

  return (
    <div className="flex min-h-[100dvh] bg-slate-50 text-slate-900 transition-colors dark:bg-slate-950 dark:text-slate-100">
      {/* Desktop Sidebar */}
      <aside className="sticky top-0 hidden h-[100dvh] w-72 shrink-0 flex-col border-r border-slate-200 bg-white/90 px-4 py-5 backdrop-blur-xl dark:border-slate-800/80 dark:bg-slate-900/90 lg:flex">
        {/* Brand */}
        <div className="flex items-center gap-3 px-2">
          <img
            src="./app_logo.png"
            alt="Headway Mastery AI"
            className="h-11 w-11 rounded-2xl object-cover shadow-md ring-1 ring-emerald-500/30"
          />
          <div className="min-w-0">
            <h1 className="truncate text-base font-extrabold tracking-tight">
              Headway Mastery <span className="text-emerald-500">AI</span>
            </h1>
            <p className="text-[11px] font-semibold text-slate-500 dark:text-slate-400">
              25 kun • 74 mavzu (A1 → C1)
            </p>
          </div>
        </div>

        {/* Live Stats Pill Row */}
        <div className="mt-5 grid grid-cols-2 gap-2">
          <div className="flex items-center gap-2 rounded-2xl border border-amber-500/25 bg-amber-500/10 px-3 py-2">
            <Flame className="h-4 w-4 shrink-0 text-amber-500" />
            <div>
              <p className="text-sm font-extrabold leading-none">
                {progress.streakDays} kun
              </p>
              <p className="mt-0.5 text-[10px] font-semibold text-slate-500 dark:text-slate-400">
                Streak
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2 rounded-2xl border border-indigo-500/25 bg-indigo-500/10 px-3 py-2">
            <Zap className="h-4 w-4 shrink-0 text-indigo-400" />
            <div>
              <p className="text-sm font-extrabold leading-none">
                {progress.totalXp} XP
              </p>
              <p className="mt-0.5 text-[10px] font-semibold text-slate-500 dark:text-slate-400">
                Ballar
              </p>
            </div>
          </div>
        </div>

        {/* Navigation Links */}
        <nav aria-label="Asosiy menyu" className="mt-5 flex-1 space-y-1">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const isGamesWithMistakes = item.to === '/games' && mistakes.length > 0;
            return (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.end}
                className={({ isActive }) =>
                  `group flex items-center justify-between rounded-2xl px-3.5 py-2.5 text-sm font-bold transition ${
                    isActive
                      ? 'bg-emerald-500/15 text-emerald-600 shadow-xs ring-1 ring-emerald-500/30 dark:text-emerald-400'
                      : 'text-slate-600 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-400 dark:hover:bg-slate-800/70 dark:hover:text-slate-100'
                  }`
                }
              >
                <span className="flex items-center gap-3">
                  <Icon className="h-5 w-5" />
                  {item.label}
                </span>
                {isGamesWithMistakes && (
                  <span className="rounded-full bg-rose-500/20 px-2 py-0.5 text-[11px] font-extrabold text-rose-500">
                    {mistakes.length}
                  </span>
                )}
              </NavLink>
            );
          })}
        </nav>

        {/* Daily Mission Mini Card */}
        <div className="mt-4 rounded-2xl border border-slate-200 bg-slate-50 p-3.5 dark:border-slate-800 dark:bg-slate-800/50">
          <div className="flex items-center justify-between text-xs font-bold">
            <span className="text-slate-600 dark:text-slate-300">
              {metrics.currentDay}-kun missiyasi
            </span>
            <span className="text-emerald-500">
              {metrics.completedTodayCount}/{metrics.todayTopics.length}
            </span>
          </div>
          <div className="mt-2 h-2 overflow-hidden rounded-full bg-slate-200 dark:bg-slate-700">
            <div
              className="h-full rounded-full bg-gradient-to-r from-emerald-500 to-teal-400 transition-all duration-500"
              style={{ width: `${missionPct}%` }}
            />
          </div>
          <p className="mt-2 text-[11px] font-medium text-slate-500 dark:text-slate-400">
            Umumiy progress: <strong>{metrics.completedCount}/74</strong> ({progressPct}%)
          </p>
        </div>

        {/* Bottom Action Buttons */}
        <div className="mt-3 space-y-2">
          <button
            type="button"
            onClick={() => setPlaylistsOpen(true)}
            className="flex w-full items-center justify-center gap-2 rounded-2xl border border-slate-200 bg-slate-100 px-3 py-2.5 text-xs font-bold text-slate-700 transition hover:bg-slate-200 dark:border-slate-700/80 dark:bg-slate-800 dark:text-slate-200 dark:hover:bg-slate-700"
          >
            <Library className="h-4 w-4 text-emerald-500" />
            Kitoblar & Playlistlar (15)
          </button>

          <div className="flex items-center gap-2">
            <a
              href={APK_RELEASE_URL}
              target="_blank"
              rel="noreferrer"
              className="flex flex-1 items-center justify-center gap-1.5 rounded-2xl border border-emerald-500/30 bg-emerald-500/10 px-3 py-2 text-xs font-bold text-emerald-600 transition hover:bg-emerald-500/20 dark:text-emerald-400"
            >
              <Download className="h-3.5 w-3.5" />
              Android APK
            </a>
            <button
              type="button"
              onClick={() => setDarkMode(!progress.isDarkMode)}
              aria-label="Temani almashtirish"
              className="flex h-9 w-9 shrink-0 items-center justify-center rounded-2xl border border-slate-200 bg-slate-100 text-slate-600 transition hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:bg-slate-700"
            >
              {progress.isDarkMode ? (
                <Sun className="h-4 w-4 text-amber-400" />
              ) : (
                <Moon className="h-4 w-4 text-indigo-500" />
              )}
            </button>
          </div>
        </div>
      </aside>

      {/* Main Content Area */}
      <div className="flex min-w-0 flex-1 flex-col">
        {/* Mobile Top Header */}
        <header className="sticky top-0 z-30 flex items-center justify-between border-b border-slate-200/80 bg-white/85 px-4 py-3 backdrop-blur-xl dark:border-slate-800/80 dark:bg-slate-900/85 lg:hidden">
          <div className="flex items-center gap-2.5">
            <img
              src="./app_logo.png"
              alt="Headway Mastery AI"
              className="h-9 w-9 rounded-xl object-cover ring-1 ring-emerald-500/30"
            />
            <div>
              <p className="text-sm font-extrabold leading-tight">
                Headway <span className="text-emerald-500">AI</span>
              </p>
              <p className="text-[11px] font-semibold text-slate-500 dark:text-slate-400">
                {metrics.currentDay}-kun • {metrics.completedCount}/74
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <span className="inline-flex items-center gap-1 rounded-xl bg-amber-500/15 px-2.5 py-1 text-xs font-extrabold text-amber-500">
              <Flame className="h-3.5 w-3.5" />
              {progress.streakDays}
            </span>
            <span className="inline-flex items-center gap-1 rounded-xl bg-indigo-500/15 px-2.5 py-1 text-xs font-extrabold text-indigo-400">
              <Zap className="h-3.5 w-3.5" />
              {progress.totalXp}
            </span>
            <button
              type="button"
              onClick={() => setPlaylistsOpen(true)}
              aria-label="Kutubxona"
              className="flex h-8 w-8 items-center justify-center rounded-xl border border-slate-200 bg-slate-100 text-emerald-500 dark:border-slate-700 dark:bg-slate-800"
            >
              <Library className="h-4 w-4" />
            </button>
            <button
              type="button"
              onClick={() => setDarkMode(!progress.isDarkMode)}
              aria-label="Temani almashtirish"
              className="flex h-8 w-8 items-center justify-center rounded-xl border border-slate-200 bg-slate-100 text-slate-600 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300"
            >
              {progress.isDarkMode ? (
                <Sun className="h-4 w-4 text-amber-400" />
              ) : (
                <Moon className="h-4 w-4 text-indigo-500" />
              )}
            </button>
          </div>
        </header>

        {/* Route Content */}
        <main
          key={location.pathname}
          className="mx-auto w-full max-w-6xl flex-1 px-4 pb-24 pt-5 sm:px-6 lg:px-8 lg:pb-10 lg:pt-7"
        >
          <Outlet />
        </main>

        {/* Mobile Bottom Navigation */}
        <nav
          aria-label="Mobil menyu"
          className="fixed inset-x-0 bottom-0 z-30 flex items-center justify-around border-t border-slate-200 bg-white/95 px-2 py-2 backdrop-blur-xl dark:border-slate-800 dark:bg-slate-900/95 lg:hidden"
        >
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            return (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.end}
                className={({ isActive }) =>
                  `flex flex-col items-center gap-0.5 rounded-xl px-3 py-1.5 text-[11px] font-bold transition ${
                    isActive
                      ? 'bg-emerald-500/15 text-emerald-600 dark:text-emerald-400'
                      : 'text-slate-500 dark:text-slate-400'
                  }`
                }
              >
                <Icon className="h-5 w-5" />
                <span>{item.shortLabel}</span>
              </NavLink>
            );
          })}
        </nav>
      </div>

      {/* Floating Toasts */}
      {toasts.length > 0 && (
        <div
          aria-live="polite"
          className="pointer-events-none fixed bottom-20 right-4 z-50 flex flex-col gap-2 lg:bottom-6 lg:right-6"
        >
          {toasts.map((t) => {
            const toneStyles =
              t.tone === 'rose'
                ? 'border-rose-500/40 bg-rose-950/95 text-rose-100'
                : t.tone === 'amber'
                  ? 'border-amber-500/40 bg-amber-950/95 text-amber-100'
                  : t.tone === 'indigo'
                    ? 'border-indigo-500/40 bg-indigo-950/95 text-indigo-100'
                    : 'border-emerald-500/40 bg-slate-900/95 text-emerald-100';
            return (
              <div
                key={t.id}
                className={`max-w-sm rounded-2xl border px-4 py-3 text-xs font-bold shadow-xl backdrop-blur-md ${toneStyles}`}
              >
                {t.message}
              </div>
            );
          })}
        </div>
      )}

      {/* Global Native Modals */}
      <PlaylistsDialog
        open={playlistsOpen}
        onClose={() => setPlaylistsOpen(false)}
      />
      <CelebrationDialog
        day={celebrationDay}
        streakDays={progress.streakDays}
        totalXp={progress.totalXp}
        onClose={dismissCelebration}
      />
    </div>
  );
};
