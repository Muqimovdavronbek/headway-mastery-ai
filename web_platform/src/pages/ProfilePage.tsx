import React, { useEffect, useRef, useState } from 'react';
import {
  Bell,
  Calendar,
  Compass,
  Download,
  Eye,
  EyeOff,
  KeyRound,
  Library,
  Moon,
  Save,
  Upload,
  Volume2,
} from 'lucide-react';
import { todayDateKey, useApp } from '../context/AppContext';
import { BOOKS_META, getTopicsByBook } from '../data/curriculum';
import { storageService } from '../services/storageService';
import { voiceService } from '../services/voiceService';

const APK_RELEASE_URL =
  'https://github.com/Muqimovdavronbek/headway-mastery-ai/releases/tag/v1.0.0';

export const ProfilePage: React.FC = () => {
  const {
    progress,
    metrics,
    vocab,
    setDarkMode,
    setFreeExploreMode,
    setGeminiApiKey,
    setTtsAccent,
    setTtsRate,
    setTtsVoiceName,
    updateReminderSettings,
    setPlaylistsOpen,
    reloadFromStorage,
    showToast,
  } = useApp();

  const [apiKeyDraft, setApiKeyDraft] = useState(progress.geminiApiKey);
  const [showKey, setShowKey] = useState(false);
  const [availableVoices, setAvailableVoices] = useState(() =>
    voiceService.listEnglishVoices(progress.ttsAccent),
  );
  const fileInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    const update = () =>
      setAvailableVoices(voiceService.listEnglishVoices(progress.ttsAccent));
    update();
    window.speechSynthesis?.addEventListener?.('voiceschanged', update);
    return () => {
      window.speechSynthesis?.removeEventListener?.('voiceschanged', update);
    };
  }, [progress.ttsAccent]);

  const learnedWords = vocab.filter((c) => c.repetitions >= 2).length;
  const reminders = progress.reminderSettings;

  // Build last 14 days
  const last14Days = Array.from({ length: 14 }, (_, idx) => {
    const d = new Date();
    d.setDate(d.getDate() - (13 - idx));
    const key = todayDateKey(d);
    return {
      key,
      dayNum: d.getDate(),
      active: progress.activeDates.includes(key),
    };
  });

  const handleSaveApiKey = (e: React.FormEvent) => {
    e.preventDefault();
    setGeminiApiKey(apiKeyDraft);
    showToast(
      apiKeyDraft.trim()
        ? 'Gemini API kaliti saqlandi! Jonli AI Ustoz faol ✨'
        : 'API kalit o‘chirildi. Oflayn AI Ustoz faol.',
    );
  };

  const handleTestBrowserNotification = async () => {
    if (typeof window === 'undefined' || !('Notification' in window)) {
      showToast('Brauzeringiz bildirishnomalarni qo‘llab-quvvatlamaydi.', 'amber');
      return;
    }
    let perm = Notification.permission;
    if (perm === 'default') {
      perm = await Notification.requestPermission();
    }
    if (perm !== 'granted') {
      showToast('Bildirishnoma ruxsati berilmadi.', 'amber');
      return;
    }
    new Notification('Headway Mastery AI — Kunlik Eslatma 🔔', {
      body: `${metrics.currentDay}-kun missiyasi: ${metrics.completedTodayCount}/${metrics.todayTopics.length} mavzu bajarildi. Davom eting!`,
      icon: './app_logo.png',
    });
    showToast('Sinov bildirishnomasi yuborildi! 🔔');
  };

  const handleExportBackup = () => {
    const data = storageService.exportAllBackup();
    const blob = new Blob([data], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `headway-mastery-backup-${todayDateKey()}.json`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('Progress zaxira fayli yuklab olindi! 💾');
  };

  const handleImportBackup = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      const ok = storageService.importAllBackup(String(reader.result ?? ''));
      if (ok) {
        reloadFromStorage();
        showToast('Zaxira fayli muvaffaqiyatli tiklandi! ✨');
      } else {
        showToast('Fayl formati noto‘g‘ri.', 'rose');
      }
    };
    reader.readAsText(file);
    e.target.value = '';
  };

  return (
    <div className="space-y-6">
      {/* Stats Hero */}
      <section className="rounded-3xl bg-gradient-to-br from-indigo-600 via-indigo-600 to-violet-600 p-6 text-white shadow-xl">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3.5">
            <img
              src="./app_logo.png"
              alt="Headway Mastery AI"
              className="h-14 w-14 rounded-2xl object-cover ring-2 ring-white/30"
            />
            <div>
              <h1 className="text-xl font-extrabold">Headway Mastery AI</h1>
              <p className="text-xs font-medium text-indigo-100">
                25 kunlik ingliz tili o‘rganish statistikangiz
              </p>
            </div>
          </div>

          <a
            href={APK_RELEASE_URL}
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-2 rounded-2xl bg-white/15 px-4 py-2.5 text-xs font-extrabold text-white backdrop-blur-md transition hover:bg-white/25"
          >
            <Download className="h-4 w-4" />
            Android APK (v1.0.0)
          </a>
        </div>

        <div className="mt-5 grid grid-cols-2 gap-3 sm:grid-cols-4">
          {[
            { emoji: '🔥', value: `${progress.streakDays}`, label: 'Kun Streak' },
            { emoji: '⚡', value: `${progress.totalXp}`, label: 'Jami XP' },
            { emoji: '📘', value: `${metrics.completedCount}/74`, label: 'Mavzu' },
            { emoji: '🧠', value: `${learnedWords}`, label: 'So‘zlar' },
          ].map((stat) => (
            <div
              key={stat.label}
              className="rounded-2xl bg-black/20 px-4 py-3 text-center backdrop-blur-sm"
            >
              <p className="text-lg">{stat.emoji}</p>
              <p className="mt-1 text-xl font-extrabold">{stat.value}</p>
              <p className="text-[11px] font-medium text-indigo-100">
                {stat.label}
              </p>
            </div>
          ))}
        </div>
      </section>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        {/* 14-Day Streak Calendar + Book Breakdown */}
        <div className="space-y-6">
          <section className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <h2 className="flex items-center gap-2 text-sm font-extrabold">
              <Calendar className="h-4 w-4 text-emerald-500" />
              Faollik taqvimi (So‘nggi 14 kun)
            </h2>
            <div className="mt-4 grid grid-cols-7 gap-2 sm:grid-cols-14">
              {last14Days.map((d) => (
                <div key={d.key} className="flex flex-col items-center gap-1.5">
                  <div
                    title={d.key}
                    className={`h-7 w-7 rounded-lg transition ${
                      d.active
                        ? 'bg-emerald-500 shadow-xs shadow-emerald-500/30'
                        : 'bg-slate-200 dark:bg-slate-800'
                    }`}
                  />
                  <span className="text-[10px] font-bold text-slate-400">
                    {d.dayNum}
                  </span>
                </div>
              ))}
            </div>
          </section>

          <section className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <h2 className="text-sm font-extrabold">Kitoblar bo‘yicha natija</h2>
            <div className="mt-4 space-y-3.5">
              {BOOKS_META.map((b) => {
                const bookTopics = getTopicsByBook(b.book);
                const done = bookTopics.filter((t) =>
                  metrics.completedTopicIds.has(t.id),
                ).length;
                const pct =
                  bookTopics.length > 0
                    ? Math.round((done / bookTopics.length) * 100)
                    : 0;
                return (
                  <div key={b.book}>
                    <div className="flex items-center justify-between text-xs font-bold">
                      <span>{b.titleUz}</span>
                      <span style={{ color: b.color }}>
                        {done} / {bookTopics.length} ({pct}%)
                      </span>
                    </div>
                    <div className="mt-1.5 h-2 overflow-hidden rounded-full bg-slate-200 dark:bg-slate-800">
                      <div
                        className="h-full rounded-full transition-all duration-500"
                        style={{ width: `${pct}%`, backgroundColor: b.color }}
                      />
                    </div>
                  </div>
                );
              })}
            </div>
          </section>
        </div>

        {/* Right Column: Gemini API Key + Reminders + Preferences + Backup */}
        <div className="space-y-6">
          {/* Gemini API Key */}
          <section className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <h2 className="flex items-center gap-2 text-sm font-extrabold">
              <KeyRound className="h-4 w-4 text-indigo-400" />
              Gemini AI API Kaliti
            </h2>
            <p className="mt-1.5 text-xs leading-relaxed text-slate-500 dark:text-slate-400">
              Jonli Gemini AI Ustoz va AI lug‘at generatorini yoqish uchun API
              kalitingizni kiriting (kalit faqat sizning brauzeringizda
              saqlanadi; kalitsiz ham oflayn AI Ustoz ishlaydi).
            </p>
            <form onSubmit={handleSaveApiKey} className="mt-3 space-y-3">
              <div className="relative">
                <input
                  type={showKey ? 'text' : 'password'}
                  value={apiKeyDraft}
                  onChange={(e) => setApiKeyDraft(e.target.value)}
                  placeholder="AIzaSy..."
                  className="w-full rounded-xl border border-slate-200 bg-slate-50 py-2.5 pl-3.5 pr-10 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
                />
                <button
                  type="button"
                  onClick={() => setShowKey((s) => !s)}
                  aria-label="Kalitni ko'rsatish"
                  className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
                >
                  {showKey ? (
                    <EyeOff className="h-4 w-4" />
                  ) : (
                    <Eye className="h-4 w-4" />
                  )}
                </button>
              </div>
              <button
                type="submit"
                className="inline-flex w-full items-center justify-center gap-2 rounded-xl bg-emerald-500 px-4 py-2.5 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400"
              >
                <Save className="h-4 w-4" />
                API kalitni saqlash
              </button>
            </form>
          </section>

          {/* Reminder Scheduler */}
          <section className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <h2 className="flex items-center gap-2 text-sm font-extrabold">
              <Bell className="h-4 w-4 text-amber-400" />
              Eslatmalar (“Bajarmaguncha to‘xtamang”)
            </h2>
            <div className="mt-3 space-y-3">
              <label className="flex cursor-pointer items-center justify-between gap-3">
                <div>
                  <p className="text-xs font-bold">Kundalik eslatmalar</p>
                  <p className="text-[11px] text-slate-500">
                    08:00, 13:00, 18:00, 20:30 jadvali
                  </p>
                </div>
                <input
                  type="checkbox"
                  checked={reminders.enabled}
                  onChange={(e) =>
                    updateReminderSettings({
                      ...reminders,
                      enabled: e.target.checked,
                    })
                  }
                  className="h-5 w-5 accent-emerald-500"
                />
              </label>

              <label className="flex cursor-pointer items-center justify-between gap-3">
                <div>
                  <p className="text-xs font-bold">
                    Bajarmaguncha har 2 soatda eslatish
                  </p>
                  <p className="text-[11px] text-slate-500">
                    Bugungi 3 mavzu tugashi bilan avtomatik o‘chadi
                  </p>
                </div>
                <input
                  type="checkbox"
                  checked={reminders.persistentNaggingEnabled}
                  disabled={!reminders.enabled}
                  onChange={(e) =>
                    updateReminderSettings({
                      ...reminders,
                      persistentNaggingEnabled: e.target.checked,
                    })
                  }
                  className="h-5 w-5 accent-emerald-500"
                />
              </label>

              <div className="grid grid-cols-2 gap-2 pt-1">
                {[
                  { label: '1-mavzu', key: 'morningTime' as const },
                  { label: '2-mavzu', key: 'middayTime' as const },
                  { label: '3-mavzu', key: 'eveningTime' as const },
                  { label: 'Takrorlash', key: 'reviewTime' as const },
                ].map((slot) => (
                  <div
                    key={slot.key}
                    className="flex items-center justify-between rounded-xl border border-slate-200 bg-slate-50 px-3 py-2 dark:border-slate-800 dark:bg-slate-800/50"
                  >
                    <span className="text-xs font-semibold">{slot.label}</span>
                    <input
                      type="time"
                      value={reminders[slot.key]}
                      onChange={(e) =>
                        updateReminderSettings({
                          ...reminders,
                          [slot.key]: e.target.value,
                        })
                      }
                      className="bg-transparent text-xs font-extrabold outline-none"
                    />
                  </div>
                ))}
              </div>

              <button
                type="button"
                onClick={handleTestBrowserNotification}
                className="inline-flex w-full items-center justify-center gap-2 rounded-xl border border-slate-200 bg-slate-100 px-4 py-2.5 text-xs font-bold text-slate-700 transition hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200 dark:hover:bg-slate-700"
              >
                <Bell className="h-4 w-4 text-amber-400" />
                Brauzer eslatmasini sinash
              </button>
            </div>
          </section>

          {/* Preferences + Export/Import */}
          <section className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <h2 className="text-sm font-extrabold">Umumiy sozlamalar</h2>
            <div className="mt-3 divide-y divide-slate-100 dark:divide-slate-800">
              <button
                type="button"
                onClick={() => setPlaylistsOpen(true)}
                className="flex w-full items-center justify-between py-3 text-left text-xs font-bold hover:text-emerald-500"
              >
                <span className="flex items-center gap-2.5">
                  <Library className="h-4 w-4 text-emerald-500" />
                  Kitoblar va Playlistlar (Kutubxona)
                </span>
                <span className="text-slate-400">15 ta →</span>
              </button>

              <label className="flex cursor-pointer items-center justify-between py-3 text-xs font-bold">
                <span className="flex items-center gap-2.5">
                  <Moon className="h-4 w-4 text-indigo-400" />
                  Tungi rejim (Dark Mode)
                </span>
                <input
                  type="checkbox"
                  checked={progress.isDarkMode}
                  onChange={(e) => setDarkMode(e.target.checked)}
                  className="h-5 w-5 accent-emerald-500"
                />
              </label>

              <label className="flex cursor-pointer items-center justify-between py-3 text-xs font-bold">
                <span className="flex items-center gap-2.5">
                  <Compass className="h-4 w-4 text-emerald-500" />
                  Erkin rejim (Barcha 74 mavzuni ochish)
                </span>
                <input
                  type="checkbox"
                  checked={progress.freeExploreMode}
                  onChange={(e) => setFreeExploreMode(e.target.checked)}
                  className="h-5 w-5 accent-emerald-500"
                />
              </label>

              <div className="space-y-3 py-3 text-xs font-bold">
                <div className="flex items-center justify-between">
                  <span className="flex items-center gap-2.5">
                    <Volume2 className="h-4 w-4 text-sky-400" />
                    Talaffuz aksenti (TTS)
                  </span>
                  <div className="flex rounded-xl bg-slate-100 p-1 dark:bg-slate-800">
                    {(['en-GB', 'en-US'] as const).map((acc) => (
                      <button
                        key={acc}
                        type="button"
                        onClick={() => {
                          setTtsAccent(acc);
                          voiceService.speak(
                            'Hello! Welcome to Headway Mastery AI. Let us practice English clearly.',
                            { accent: acc, voiceName: '' },
                          );
                        }}
                        className={`rounded-lg px-3 py-1 text-[11px] font-extrabold transition ${
                          progress.ttsAccent === acc
                            ? 'bg-emerald-500 text-slate-950'
                            : 'text-slate-500'
                        }`}
                      >
                        {acc === 'en-GB' ? 'UK' : 'US'}
                      </button>
                    ))}
                  </div>
                </div>

                {/* Speech Speed Presets */}
                <div className="space-y-2 rounded-2xl border border-slate-200 bg-slate-50 p-3 dark:border-slate-800 dark:bg-slate-800/40">
                  <div className="flex items-center justify-between gap-2 rounded-xl border border-emerald-500/30 bg-emerald-500/10 px-2.5 py-1.5 text-[11px] font-bold text-emerald-600 dark:text-emerald-300">
                    <span>
                      ✨ Studiya Neyron Ovoz:{' '}
                      {progress.ttsAccent === 'en-GB'
                        ? 'Sonia (UK)'
                        : 'Jenny (US)'}
                    </span>
                    <span className="rounded-md bg-emerald-500/20 px-1.5 py-0.5 text-[10px] font-extrabold">
                      HD MP3
                    </span>
                  </div>
                  <div className="flex items-center justify-between">
                    <span className="text-[11px] font-bold text-slate-500 dark:text-slate-400">
                      Nutq tezligi
                    </span>
                    <span className="text-[11px] font-extrabold text-emerald-500">
                      {(progress.ttsRate ?? 0.8).toFixed(2)}x
                    </span>
                  </div>
                  <div className="grid grid-cols-3 gap-1.5">
                    {[
                      { label: '🐢 Sekin', rate: 0.65 },
                      { label: '🎯 O‘rtacha', rate: 0.8 },
                      { label: '⚡ Tabiiy', rate: 0.95 },
                    ].map((preset) => {
                      const active =
                        Math.abs((progress.ttsRate ?? 0.8) - preset.rate) < 0.04;
                      return (
                        <button
                          key={preset.label}
                          type="button"
                          onClick={() => {
                            setTtsRate(preset.rate);
                            voiceService.speak(
                              'Good morning! Practice English every day.',
                              { accent: progress.ttsAccent, rate: preset.rate },
                            );
                          }}
                          className={`rounded-xl py-1.5 text-[11px] font-extrabold transition ${
                            active
                              ? 'bg-emerald-500 text-slate-950'
                              : 'bg-white text-slate-600 hover:bg-slate-200 dark:bg-slate-800 dark:text-slate-300'
                          }`}
                        >
                          {preset.label}
                        </button>
                      );
                    })}
                  </div>
                  <input
                    type="range"
                    min={0.55}
                    max={1.1}
                    step={0.05}
                    value={progress.ttsRate ?? 0.8}
                    onChange={(e) => setTtsRate(Number(e.target.value))}
                    className="w-full accent-emerald-500"
                  />

                  {/* Voice Picker */}
                  {availableVoices.length > 0 && (
                    <div className="space-y-1 pt-1">
                      <label className="block text-[11px] font-bold text-slate-500 dark:text-slate-400">
                        Ovoz turi (brauzer ovozlari)
                      </label>
                      <select
                        value={progress.ttsVoiceName ?? ''}
                        onChange={(e) => {
                          const v = e.target.value;
                          setTtsVoiceName(v);
                          voiceService.speak(
                            'Hello! This voice sounds clear and calm.',
                            { accent: progress.ttsAccent, voiceName: v },
                          );
                        }}
                        className="w-full rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-semibold outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-900"
                      >
                        <option value="">
                          ✨ Avtomatik (Eng tabiiy inglizcha ovoz)
                        </option>
                        {availableVoices.map((v) => (
                          <option key={v.name} value={v.name}>
                            {v.quality === 'natural'
                              ? '⭐ '
                              : v.quality === 'robotic'
                                ? '🤖 '
                                : '🎙️ '}
                            {v.name} ({v.lang})
                          </option>
                        ))}
                      </select>
                    </div>
                  )}

                  <button
                    type="button"
                    onClick={() =>
                      voiceService.speak(
                        'Hello! Welcome to Headway Mastery AI. Let us learn English together at a comfortable pace.',
                      )
                    }
                    className="mt-1 inline-flex w-full items-center justify-center gap-1.5 rounded-xl bg-sky-500/15 py-2 text-[11px] font-extrabold text-sky-500 transition hover:bg-sky-500 hover:text-slate-950"
                  >
                    <Volume2 className="h-3.5 w-3.5" />
                    Ovozni sinab ko‘rish
                  </button>
                </div>
              </div>

              <div className="flex flex-wrap gap-2 pt-3">
                <button
                  type="button"
                  onClick={handleExportBackup}
                  className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl border border-slate-200 bg-slate-50 px-3 py-2 text-xs font-bold transition hover:bg-slate-100 dark:border-slate-700 dark:bg-slate-800 dark:hover:bg-slate-700"
                >
                  <Download className="h-3.5 w-3.5" />
                  Zaxiralash (JSON)
                </button>
                <button
                  type="button"
                  onClick={() => fileInputRef.current?.click()}
                  className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl border border-slate-200 bg-slate-50 px-3 py-2 text-xs font-bold transition hover:bg-slate-100 dark:border-slate-700 dark:bg-slate-800 dark:hover:bg-slate-700"
                >
                  <Upload className="h-3.5 w-3.5" />
                  Tiklash (JSON)
                </button>
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="application/json"
                  onChange={handleImportBackup}
                  className="hidden"
                />
              </div>
            </div>
          </section>
        </div>
      </div>
    </div>
  );
};
