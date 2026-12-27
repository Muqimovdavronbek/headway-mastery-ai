import React, { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Check,
  Play,
  Plus,
  RotateCcw,
  Search,
  Sparkles,
  Trash2,
  Volume2,
} from 'lucide-react';
import { NativeDialog } from '../components/NativeDialog';
import { useApp } from '../context/AppContext';
import { BOOKS_META, getBookMeta, getTopicById } from '../data/curriculum';
import { voiceService } from '../services/voiceService';
import { isVocabDue, masteryLabelUz } from '../utils/sm2';

export const VocabularyPage: React.FC = () => {
  const navigate = useNavigate();
  const {
    progress,
    metrics,
    vocab,
    reviewVocabCard,
    addCustomWord,
    generateAiWordsForTopic,
    deleteCustomWord,
    showToast,
  } = useApp();

  const [selectedBook, setSelectedBook] = useState<number>(0);
  const [masteryFilter, setMasteryFilter] = useState<string>('all');
  const [searchQuery, setSearchQuery] = useState('');
  const [addModalOpen, setAddModalOpen] = useState(false);
  const [isGenerating, setIsGenerating] = useState(false);

  // Add word form state
  const [word, setWord] = useState('');
  const [translationUz, setTranslationUz] = useState('');
  const [exampleEn, setExampleEn] = useState('');
  const [exampleUz, setExampleUz] = useState('');
  const [partOfSpeech, setPartOfSpeech] = useState('ot');
  const [phonetic, setPhonetic] = useState('');
  const [formBook, setFormBook] = useState(1);

  const stats = useMemo(() => {
    let due = 0;
    let learning = 0;
    let mastered = 0;
    for (const c of vocab) {
      if (isVocabDue(c.nextReviewAt)) due++;
      const label = masteryLabelUz(c.repetitions, c.intervalDays);
      if (label === 'Yodlangan' || label === 'Mustahkam') mastered++;
      else if (label === "O'rganilmoqda") learning++;
    }
    return { total: vocab.length, due, learning, mastered };
  }, [vocab]);

  const filtered = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return vocab.filter((c) => {
      if (selectedBook > 0 && c.book !== selectedBook) return false;
      const label = masteryLabelUz(c.repetitions, c.intervalDays);
      if (masteryFilter === 'due' && !isVocabDue(c.nextReviewAt)) return false;
      if (
        masteryFilter !== 'all' &&
        masteryFilter !== 'due' &&
        label !== masteryFilter
      ) {
        return false;
      }
      if (!q) return true;
      return (
        c.word.toLowerCase().includes(q) ||
        c.translationUz.toLowerCase().includes(q) ||
        c.exampleEn.toLowerCase().includes(q)
      );
    });
  }, [vocab, selectedBook, masteryFilter, searchQuery]);

  const handleGenerateAi = async () => {
    if (isGenerating) return;
    setIsGenerating(true);
    try {
      const targetTopic =
        metrics.todayTopics[0] ?? getTopicById(1);
      const count = await generateAiWordsForTopic(targetTopic);
      showToast(
        count > 0
          ? `${count} ta yangi so‘z lug‘atga qo‘shildi! ✨`
          : 'Yangi so‘z topilmadi (barcha oflayn so‘zlar qo‘shilgan).',
        count > 0 ? 'emerald' : 'amber',
      );
    } finally {
      setIsGenerating(false);
    }
  };

  const handleCreateWord = (e: React.FormEvent) => {
    e.preventDefault();
    if (!word.trim() || !translationUz.trim()) return;
    addCustomWord({
      word,
      translationUz,
      exampleEn: exampleEn || `I use the word "${word}" in English.`,
      exampleUz: exampleUz || `"${word}" so‘zini ingliz tilida ishlataman.`,
      book: formBook,
      topicId: metrics.todayTopics[0]?.id ?? 1,
      partOfSpeech,
      phonetic,
    });
    setWord('');
    setTranslationUz('');
    setExampleEn('');
    setExampleUz('');
    setPhonetic('');
    setAddModalOpen(false);
    showToast('Yangi so‘z lug‘atingizga qo‘shildi! +10 XP ✨');
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <h1 className="text-2xl font-extrabold tracking-tight">
            SM-2 Lug‘at Bazasi
          </h1>
          <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
            SuperMemo-2 oraliq takrorlash algoritmi — unutmasdan yodlang
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            onClick={() =>
              navigate(
                `/games/flashcards${selectedBook > 0 ? `?book=${selectedBook}` : ''}`,
              )
            }
            className="inline-flex items-center gap-2 rounded-2xl bg-emerald-500 px-4 py-2.5 text-xs font-extrabold text-slate-950 shadow-md shadow-emerald-500/20 transition hover:bg-emerald-400"
          >
            <Play className="h-4 w-4 fill-current" />
            Kartochkalarni boshlash
          </button>
          <button
            type="button"
            disabled={isGenerating}
            onClick={handleGenerateAi}
            className="inline-flex items-center gap-1.5 rounded-2xl border border-indigo-500/35 bg-indigo-500/15 px-3.5 py-2.5 text-xs font-extrabold text-indigo-600 transition hover:bg-indigo-500/25 disabled:opacity-50 dark:text-indigo-300"
          >
            <Sparkles className="h-4 w-4" />
            {isGenerating ? 'Yaratilmoqda...' : 'AI +5 so‘z'}
          </button>
          <button
            type="button"
            onClick={() => setAddModalOpen(true)}
            className="inline-flex items-center gap-1.5 rounded-2xl border border-slate-200 bg-white px-3.5 py-2.5 text-xs font-extrabold text-slate-700 transition hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200 dark:hover:bg-slate-800"
          >
            <Plus className="h-4 w-4" />
            Qo‘shish
          </button>
        </div>
      </div>

      {/* Stats Strip */}
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {[
          { label: 'Jami so‘zlar', value: stats.total, color: 'text-indigo-400' },
          { label: 'Takrorlash vaqti', value: stats.due, color: 'text-amber-400' },
          { label: "O'rganilmoqda", value: stats.learning, color: 'text-sky-400' },
          { label: 'Yodlangan', value: stats.mastered, color: 'text-emerald-400' },
        ].map((s) => (
          <div
            key={s.label}
            className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900"
          >
            <p className={`text-2xl font-extrabold ${s.color}`}>{s.value}</p>
            <p className="mt-0.5 text-xs font-semibold text-slate-500 dark:text-slate-400">
              {s.label}
            </p>
          </div>
        ))}
      </div>

      {/* Filters */}
      <div className="space-y-3">
        <div className="flex flex-col gap-3 md:flex-row md:items-center">
          <div className="relative flex-1 max-w-md">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <input
              type="search"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="So‘z yoki tarjimani qidiring..."
              className="w-full rounded-2xl border border-slate-200 bg-white py-2.5 pl-10 pr-4 text-sm font-medium outline-none transition focus:border-emerald-500 dark:border-slate-800 dark:bg-slate-900"
            />
          </div>

          <div className="flex flex-wrap gap-1.5">
            {[
              { id: 'all', label: 'Barchasi' },
              { id: 'due', label: 'Takrorlash kerak' },
              { id: 'Yangi', label: 'Yangi' },
              { id: "O'rganilmoqda", label: "O'rganilmoqda" },
              { id: 'Mustahkam', label: 'Mustahkam' },
              { id: 'Yodlangan', label: 'Yodlangan' },
            ].map((tab) => (
              <button
                key={tab.id}
                type="button"
                onClick={() => setMasteryFilter(tab.id)}
                className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                  masteryFilter === tab.id
                    ? 'bg-indigo-500 text-white'
                    : 'border border-slate-200 bg-white text-slate-600 hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </div>
        </div>

        {/* Book Filter */}
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={() => setSelectedBook(0)}
            className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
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
              {b.book}-kitob
            </button>
          ))}
        </div>
      </div>

      {/* Vocabulary Cards Grid */}
      <div className="grid grid-cols-1 gap-3 md:grid-cols-2 xl:grid-cols-3">
        {filtered.map((card) => {
          const meta = getBookMeta(card.book);
          const label = masteryLabelUz(card.repetitions, card.intervalDays);
          const badgeTone =
            label === 'Yodlangan'
              ? 'bg-emerald-500/15 text-emerald-500 border-emerald-500/30'
              : label === 'Mustahkam'
                ? 'bg-indigo-500/15 text-indigo-400 border-indigo-500/30'
                : label === "O'rganilmoqda"
                  ? 'bg-amber-500/15 text-amber-500 border-amber-500/30'
                  : 'bg-slate-500/15 text-slate-500 dark:text-slate-400 border-slate-500/30';

          return (
            <article
              key={card.id}
              className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-4 transition hover:border-emerald-500/40 dark:border-slate-800 dark:bg-slate-900"
            >
              <div>
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <div className="flex items-center gap-2">
                      <h3 className="text-base font-extrabold text-slate-900 dark:text-white">
                        {card.word}
                      </h3>
                      <span className="text-xs font-medium text-slate-400">
                        {card.phonetic}
                      </span>
                    </div>
                    <p className="mt-0.5 text-sm font-bold text-emerald-600 dark:text-emerald-400">
                      {card.translationUz}
                    </p>
                  </div>

                  <button
                    type="button"
                    onClick={() =>
                      voiceService.speak(card.word, progress.ttsAccent)
                    }
                    aria-label={`${card.word} talaffuzi`}
                    className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-500 transition hover:bg-emerald-500 hover:text-slate-950"
                  >
                    <Volume2 className="h-4 w-4" />
                  </button>
                </div>

                <div className="mt-2.5 flex flex-wrap items-center gap-1.5">
                  <span
                    className={`rounded-lg border px-2 py-0.5 text-[10px] font-bold ${meta.badgeClass}`}
                  >
                    {card.book}-kitob
                  </span>
                  <span className="rounded-lg border border-slate-200 bg-slate-100 px-2 py-0.5 text-[10px] font-bold text-slate-600 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300">
                    {card.partOfSpeech}
                  </span>
                  <span
                    className={`rounded-lg border px-2 py-0.5 text-[10px] font-bold ${badgeTone}`}
                  >
                    {label}
                  </span>
                </div>

                {card.exampleEn && (
                  <div className="mt-3 rounded-xl bg-slate-50 p-2.5 text-xs dark:bg-slate-800/60">
                    <p className="font-semibold text-slate-700 dark:text-slate-200">
                      “{card.exampleEn}”
                    </p>
                    {card.exampleUz && (
                      <p className="mt-0.5 text-slate-500 dark:text-slate-400">
                        {card.exampleUz}
                      </p>
                    )}
                  </div>
                )}
              </div>

              <div className="mt-3 flex items-center justify-between gap-2 border-t border-slate-100 pt-3 dark:border-slate-800">
                <div className="flex items-center gap-1.5">
                  <button
                    type="button"
                    onClick={() => {
                      reviewVocabCard(card.id, 5);
                      showToast(`"${card.word}" yodlandi! +8 XP`);
                    }}
                    className="inline-flex items-center gap-1 rounded-xl bg-emerald-500/15 px-2.5 py-1.5 text-[11px] font-bold text-emerald-600 transition hover:bg-emerald-500 hover:text-slate-950 dark:text-emerald-400"
                  >
                    <Check className="h-3.5 w-3.5" /> Bilaman
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      reviewVocabCard(card.id, 1);
                      showToast(`"${card.word}" Xatolar Bankiga saqlandi`, 'amber');
                    }}
                    className="inline-flex items-center gap-1 rounded-xl bg-amber-500/15 px-2.5 py-1.5 text-[11px] font-bold text-amber-600 transition hover:bg-amber-500 hover:text-slate-950 dark:text-amber-400"
                  >
                    <RotateCcw className="h-3.5 w-3.5" /> Qayta
                  </button>
                </div>

                {card.isCustom && (
                  <button
                    type="button"
                    onClick={() => deleteCustomWord(card.id)}
                    aria-label="O'chirish"
                    className="rounded-lg p-1.5 text-rose-400 transition hover:bg-rose-500/15"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                )}
              </div>
            </article>
          );
        })}
      </div>

      {/* Add Custom Word Modal */}
      <NativeDialog
        open={addModalOpen}
        onClose={() => setAddModalOpen(false)}
        title="Yangi so‘z qo‘shish"
        subtitle="Shaxsiy lug‘at kartochkangiz SM-2 tizimiga avtomatik ulanadi"
        maxWidthClass="w-[min(92vw,34rem)]"
      >
        <form onSubmit={handleCreateWord} className="space-y-4">
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-bold">
                Inglizcha so‘z *
              </label>
              <input
                type="text"
                required
                autoFocus
                value={word}
                onChange={(e) => setWord(e.target.value)}
                placeholder="masalan: breakthrough"
                className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs font-bold">
                O‘zbekcha tarjima *
              </label>
              <input
                type="text"
                required
                value={translationUz}
                onChange={(e) => setTranslationUz(e.target.value)}
                placeholder="masalan: katta yutuq"
                className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
            <div>
              <label className="mb-1 block text-xs font-bold">Kitob</label>
              <select
                value={formBook}
                onChange={(e) => setFormBook(Number(e.target.value))}
                className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              >
                {BOOKS_META.map((b) => (
                  <option key={b.book} value={b.book}>
                    {b.book}-kitob ({b.cefr})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs font-bold">So‘z turkumi</label>
              <select
                value={partOfSpeech}
                onChange={(e) => setPartOfSpeech(e.target.value)}
                className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              >
                <option value="ot">ot</option>
                <option value="fe'l">fe'l</option>
                <option value="sifat">sifat</option>
                <option value="ravish">ravish</option>
                <option value="ibora">ibora</option>
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs font-bold">Transkripsiya</label>
              <input
                type="text"
                value={phonetic}
                onChange={(e) => setPhonetic(e.target.value)}
                placeholder="/ˈbreɪkθruː/"
                className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              />
            </div>
          </div>

          <div>
            <label className="mb-1 block text-xs font-bold">Inglizcha misol</label>
            <input
              type="text"
              value={exampleEn}
              onChange={(e) => setExampleEn(e.target.value)}
              placeholder="Scientists made a major breakthrough."
              className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
            />
          </div>

          <div>
            <label className="mb-1 block text-xs font-bold">Misol tarjimasi</label>
            <input
              type="text"
              value={exampleUz}
              onChange={(e) => setExampleUz(e.target.value)}
              placeholder="Olimlar katta kashfiyot qilishdi."
              className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
            />
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setAddModalOpen(false)}
              className="rounded-xl border border-slate-200 px-4 py-2.5 text-xs font-bold text-slate-600 dark:border-slate-700 dark:text-slate-300"
            >
              Bekor qilish
            </button>
            <button
              type="submit"
              className="rounded-xl bg-emerald-500 px-5 py-2.5 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400"
            >
              Saqlash (+10 XP)
            </button>
          </div>
        </form>
      </NativeDialog>
    </div>
  );
};
