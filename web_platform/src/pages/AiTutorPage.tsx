import React, { useEffect, useRef, useState } from 'react';
import {
  Bot,
  Briefcase,
  Code2,
  Coffee,
  ExternalLink,
  KeyRound,
  MapPin,
  Mic,
  MicOff,
  Plane,
  RefreshCw,
  Send,
  Sparkles,
  Trash2,
  Volume2,
} from 'lucide-react';
import { MarkdownText } from '../components/MarkdownText';
import { useApp } from '../context/AppContext';
import {
  AI_MODES,
  ROLEPLAY_SCENARIOS,
  testGeminiApiKey,
} from '../services/aiTutorService';
import { voiceService } from '../services/voiceService';
import type { RoleplayScenario } from '../types';

const SCENARIO_ICONS: Record<RoleplayScenario['iconName'], React.ReactNode> = {
  coffee: <Coffee className="h-4 w-4" />,
  map: <MapPin className="h-4 w-4" />,
  work: <Briefcase className="h-4 w-4" />,
  flight: <Plane className="h-4 w-4" />,
  code: <Code2 className="h-4 w-4" />,
};

export const AiTutorPage: React.FC = () => {
  const {
    progress,
    metrics,
    chatMessages,
    chatMode,
    roleplayScenario,
    isSendingChat,
    ensureProactiveCheckIn,
    setChatMode,
    selectRoleplayScenario,
    startNewPractice,
    sendChatMessage,
    clearChat,
    setGeminiApiKey,
    showToast,
  } = useApp();

  const [input, setInput] = useState('');
  const [interimText, setInterimText] = useState('');
  const [isListening, setIsListening] = useState(false);
  const [showKeyBox, setShowKeyBox] = useState(false);
  const [keyDraft, setKeyDraft] = useState('');
  const [isTestingKey, setIsTestingKey] = useState(false);
  const stopListeningRef = useRef<(() => void) | null>(null);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    ensureProactiveCheckIn();
  }, [ensureProactiveCheckIn]);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [chatMessages, isSendingChat]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const text = input.trim();
    if (!text || isSendingChat) return;
    setInput('');
    await sendChatMessage(text);
  };

  const handleVoiceToggle = () => {
    if (isListening) {
      stopListeningRef.current?.();
      stopListeningRef.current = null;
      setIsListening(false);
      return;
    }
    if (!voiceService.isSttSupported()) {
      showToast(
        'Ovozli kiritish (STT) Chrome/Edge brauzerlarida ishlaydi.',
        'amber',
      );
      return;
    }
    setIsListening(true);
    setInterimText('');
    stopListeningRef.current = voiceService.listenOnce(progress.ttsAccent, {
      onInterim: (partial) => {
        setInterimText(partial);
      },
      onResult: (transcript) => {
        setInterimText('');
        setInput((prev) => (prev ? `${prev} ${transcript}` : transcript));
      },
      onError: (err) => {
        setInterimText('');
        showToast(err, 'rose');
      },
      onEnd: () => {
        setInterimText('');
        setIsListening(false);
        stopListeningRef.current = null;
      },
    });
  };

  const hasLiveKey = Boolean(progress.geminiApiKey.trim());

  const quickChips =
    chatMode === 'tutor'
      ? [
          'I am a student and I study English every day.',
          'Yesterday I went to Tashkent with my friends.',
          'Bugungi mavzuni oddiy misollar bilan tushuntiring.',
        ]
      : chatMode === 'roleplay'
        ? [
            "Hello! I'd like a cappuccino and a croissant, please.",
            'Excuse me, how can I get to the nearest metro station?',
            'I am a developer building an AI learning platform.',
          ]
        : [
            'My name is Aziz and I am a student.',
            'I study English every morning.',
          ];

  return (
    <div className="flex h-[calc(100dvh-10.5rem)] flex-col gap-4 lg:h-[calc(100dvh-3.5rem)]">
      {/* Header & Mode Switcher */}
      <div className="flex flex-col gap-3 rounded-3xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-gradient-to-br from-emerald-500 to-indigo-600 text-white shadow-md">
              <Bot className="h-6 w-6" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <h1 className="text-lg font-extrabold tracking-tight">
                  Proaktiv AI Ustoz
                </h1>
                <span
                  className={`rounded-full px-2.5 py-0.5 text-[10px] font-extrabold ${
                    hasLiveKey
                      ? 'bg-emerald-500/15 text-emerald-500'
                      : 'bg-amber-500/15 text-amber-500'
                  }`}
                >
                  {hasLiveKey ? 'Gemini Live' : 'Oflayn Ustoz'}
                </span>
              </div>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                {metrics.currentDay}-kun konteksti • Xatolar Banki bilan bog‘langan
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2">
            {!hasLiveKey && (
              <button
                type="button"
                onClick={() => setShowKeyBox((v) => !v)}
                className="inline-flex items-center gap-1.5 rounded-xl border border-indigo-500/35 bg-indigo-500/15 px-3 py-2 text-xs font-extrabold text-indigo-500 transition hover:bg-indigo-500 hover:text-white dark:text-indigo-300"
              >
                <KeyRound className="h-3.5 w-3.5" />
                Gemini AI ulash
              </button>
            )}
            <button
              type="button"
              onClick={() => startNewPractice()}
              className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-slate-100 px-3 py-2 text-xs font-bold text-slate-700 transition hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200 dark:hover:bg-slate-700"
            >
              <RefreshCw className="h-3.5 w-3.5" />
              Yangi mashq
            </button>
            <button
              type="button"
              onClick={clearChat}
              aria-label="Suhbatni tozalash"
              className="inline-flex items-center gap-1.5 rounded-xl border border-rose-500/25 bg-rose-500/10 px-3 py-2 text-xs font-bold text-rose-500 transition hover:bg-rose-500/20"
            >
              <Trash2 className="h-3.5 w-3.5" />
            </button>
          </div>
        </div>

        {/* Always-visible compact banner when Gemini API key is not connected yet */}
        {!hasLiveKey && !showKeyBox && (
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-amber-500/30 bg-amber-500/10 px-3.5 py-2.5 text-xs">
            <p className="font-semibold text-amber-700 dark:text-amber-200">
              ⚡ Hozir <strong>Oflayn Ustoz</strong> faol. Jonli <strong>Gemini AI</strong> bilan erkin suhbatlashish uchun bepul API kalitni ulang!
            </p>
            <button
              type="button"
              onClick={() => setShowKeyBox(true)}
              className="inline-flex shrink-0 items-center gap-1 rounded-xl bg-amber-500 px-3 py-1.5 text-[11px] font-extrabold text-slate-950 transition hover:bg-amber-400"
            >
              <KeyRound className="h-3 w-3" />
              Kalitni ulash
            </button>
          </div>
        )}

        {/* Inline Gemini API Key Quick-Connect with live verification */}
        {!hasLiveKey && showKeyBox && (
          <div className="rounded-2xl border border-indigo-500/35 bg-indigo-500/10 p-3.5">
            <div className="flex flex-wrap items-center justify-between gap-2 text-xs">
              <span className="font-extrabold text-indigo-600 dark:text-indigo-300">
                ✨ Jonli Gemini 3.5/3.8 AI Ustozni ulash (bepul kalit)
              </span>
              <a
                href="https://aistudio.google.com/apikey"
                target="_blank"
                rel="noreferrer"
                className="inline-flex items-center gap-1 font-bold text-emerald-600 underline dark:text-emerald-400"
              >
                Bepul kalit olish (AI Studio)
                <ExternalLink className="h-3 w-3" />
              </a>
            </div>
            <div className="mt-2.5 flex gap-2">
              <input
                type="password"
                value={keyDraft}
                onChange={(e) => setKeyDraft(e.target.value)}
                placeholder="AIzaSy... kalitingizni shu yerga qo‘ying"
                className="min-w-0 flex-1 rounded-xl border border-slate-300 bg-white px-3 py-2 text-xs font-medium outline-none focus:border-indigo-500 dark:border-slate-700 dark:bg-slate-900"
              />
              <button
                type="button"
                disabled={isTestingKey || !keyDraft.trim()}
                onClick={async () => {
                  const candidate = keyDraft.trim();
                  if (!candidate) return;
                  setIsTestingKey(true);
                  const res = await testGeminiApiKey(candidate);
                  setIsTestingKey(false);
                  if (res.ok) {
                    setGeminiApiKey(candidate);
                    setKeyDraft('');
                    setShowKeyBox(false);
                    showToast(
                      `Gemini AI (${res.model}) muvaffaqiyatli ulandi! ✨`,
                    );
                  } else {
                    showToast(res.errorUz || 'API kalit tekshiruvdan o‘tmadi.', 'rose');
                  }
                }}
                className="rounded-xl bg-emerald-500 px-4 py-2 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400 disabled:opacity-50"
              >
                {isTestingKey ? 'Tekshirilmoqda...' : 'Tekshirish va Ulash'}
              </button>
            </div>
          </div>
        )}

        {/* 3 Modes */}
        <div className="grid grid-cols-3 gap-2">
          {AI_MODES.map((m) => {
            const active = chatMode === m.mode;
            return (
              <button
                key={m.mode}
                type="button"
                onClick={() => setChatMode(m.mode)}
                className={`rounded-2xl border px-3 py-2 text-left transition ${
                  active
                    ? 'border-emerald-500/50 bg-emerald-500/15 text-emerald-600 dark:text-emerald-300'
                    : 'border-slate-200 bg-slate-50 text-slate-600 hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-800/50 dark:text-slate-400 dark:hover:bg-slate-800'
                }`}
              >
                <p className="text-xs font-extrabold sm:text-sm">{m.labelUz}</p>
                <p className="hidden text-[11px] opacity-80 sm:block">
                  {m.subtitleUz}
                </p>
              </button>
            );
          })}
        </div>

        {/* Roleplay Scenarios Strip */}
        {chatMode === 'roleplay' && (
          <div className="flex flex-wrap gap-2 pt-1">
            {ROLEPLAY_SCENARIOS.map((sc) => {
              const active = roleplayScenario.id === sc.id;
              return (
                <button
                  key={sc.id}
                  type="button"
                  onClick={() => selectRoleplayScenario(sc)}
                  className={`inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold transition ${
                    active
                      ? 'border-indigo-500 bg-indigo-500 text-white shadow-xs'
                      : 'border-slate-200 bg-slate-50 text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                  }`}
                >
                  {SCENARIO_ICONS[sc.iconName]}
                  {sc.titleUz}
                </button>
              );
            })}
          </div>
        )}
      </div>

      {/* Chat Messages Feed */}
      <div className="custom-scroll flex-1 space-y-4 rounded-3xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900 sm:p-6">
        {chatMessages.map((msg) => (
          <div
            key={msg.id}
            className={`flex ${msg.isUser ? 'justify-end' : 'justify-start'}`}
          >
            <div
              className={`max-w-[88%] rounded-3xl px-4 py-3.5 text-sm shadow-xs sm:max-w-[78%] ${
                msg.isUser
                  ? 'rounded-br-md bg-gradient-to-br from-indigo-500 to-indigo-600 text-white'
                  : 'rounded-bl-md border border-slate-200 bg-slate-50 text-slate-800 dark:border-slate-700/80 dark:bg-slate-800/80 dark:text-slate-100'
              }`}
            >
              {!msg.isUser && (
                <div className="mb-1.5 flex items-center justify-between gap-3">
                  <span className="inline-flex items-center gap-1 text-[11px] font-extrabold text-emerald-600 dark:text-emerald-400">
                    <Sparkles className="h-3 w-3" />
                    AI Ustoz
                  </span>
                  {msg.englishSpeechText && (
                    <div className="flex items-center gap-1">
                      <button
                        type="button"
                        onClick={() =>
                          voiceService.speak(msg.englishSpeechText!, {
                            accent: progress.ttsAccent,
                          })
                        }
                        className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/15 px-2 py-0.5 text-[11px] font-bold text-emerald-600 transition hover:bg-emerald-500 hover:text-slate-950 dark:text-emerald-300"
                      >
                        <Volume2 className="h-3 w-3" />
                        Tinglash
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          voiceService.speak(msg.englishSpeechText!, {
                            accent: progress.ttsAccent,
                            slow: true,
                          })
                        }
                        title="Sekinroq tinglash"
                        className="inline-flex items-center gap-1 rounded-lg bg-sky-500/15 px-2 py-0.5 text-[11px] font-bold text-sky-600 transition hover:bg-sky-500 hover:text-slate-950 dark:text-sky-300"
                      >
                        🐢 Sekin
                      </button>
                    </div>
                  )}
                </div>
              )}
              <MarkdownText text={msg.text} />
            </div>
          </div>
        ))}

        {isSendingChat && (
          <div className="flex justify-start">
            <div className="inline-flex items-center gap-2 rounded-2xl border border-slate-200 bg-slate-50 px-4 py-3 text-xs font-bold text-slate-500 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300">
              <span className="h-2 w-2 animate-bounce rounded-full bg-emerald-500" />
              <span className="h-2 w-2 animate-bounce rounded-full bg-emerald-500 [animation-delay:120ms]" />
              <span className="h-2 w-2 animate-bounce rounded-full bg-emerald-500 [animation-delay:240ms]" />
              AI Ustoz tahlil qilmoqda...
            </div>
          </div>
        )}
        <div ref={bottomRef} />
      </div>

      {/* Quick Prompts + Composer */}
      <div className="space-y-2">
        <div className="flex flex-wrap gap-1.5">
          {quickChips.map((chip) => (
            <button
              key={chip}
              type="button"
              onClick={() => setInput(chip)}
              className="rounded-xl border border-slate-200 bg-white px-3 py-1 text-[11px] font-semibold text-slate-600 transition hover:border-emerald-500/50 hover:text-emerald-600 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300 dark:hover:text-emerald-400"
            >
              {chip}
            </button>
          ))}
        </div>

        <form
          onSubmit={handleSubmit}
          className="flex items-center gap-2 rounded-2xl border border-slate-200 bg-white p-2 shadow-sm dark:border-slate-800 dark:bg-slate-900"
        >
          <button
            type="button"
            onClick={handleVoiceToggle}
            aria-label="Ovoz bilan gapirish"
            className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-xl transition ${
              isListening
                ? 'animate-pulse bg-rose-500 text-white'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200 dark:bg-slate-800 dark:text-slate-300 dark:hover:bg-slate-700'
            }`}
          >
            {isListening ? (
              <MicOff className="h-5 w-5" />
            ) : (
              <Mic className="h-5 w-5" />
            )}
          </button>

          <input
            type="text"
            value={interimText ? `${input ? `${input} ` : ''}${interimText}` : input}
            onChange={(e) => {
              setInterimText('');
              setInput(e.target.value);
            }}
            placeholder={
              isListening
                ? '🎙️ Eshitilmoqda — ingliz tilida bemalol gapiring...'
                : 'Inglizcha gap yozing yoki savol bering...'
            }
            className="min-w-0 flex-1 bg-transparent px-2 py-2 text-sm font-medium outline-none"
          />

          <button
            type="submit"
            disabled={!input.trim() || isSendingChat}
            className="inline-flex h-11 items-center gap-1.5 rounded-xl bg-emerald-500 px-4 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400 disabled:opacity-40"
          >
            <Send className="h-4 w-4" />
            <span className="hidden sm:inline">Yuborish</span>
          </button>
        </form>
      </div>
    </div>
  );
};
