import React, { useMemo, useState } from 'react';
import {
  BookOpen,
  CheckCircle2,
  ClipboardCheck,
  ExternalLink,
  FileArchive,
  FileText,
  Film,
  Headphones,
  Play,
  Plus,
  Search,
  Sparkles,
  Volume2,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { getBookMeta } from '../data/curriculum';
import {
  HEADWAY_DRIVE_ROOT_URL,
  LIBRARY_RESOURCES,
  OFFICIAL_WORDLIST,
  PORTFOLIO_ITEMS,
  READINGS,
} from '../data/headway5e';
import {
  PLAYLISTS,
  getPlaylistEmbedUrl,
  getPlaylistUrl,
} from '../data/playlists';
import { voiceService } from '../services/voiceService';
import type { LibraryResource, ResourcePlaylist } from '../types';
import { NativeDialog } from './NativeDialog';
import { ReadingPassageCard } from './ReadingPassageCard';

interface PlaylistsDialogProps {
  open: boolean;
  onClose: () => void;
}

type LibraryTab = 'books' | 'readings' | 'wordlist' | 'portfolio' | 'playlists';

const RATING_LABELS = [
  { val: 1, label: '1', hint: 'Qiyin' },
  { val: 2, label: '2', hint: 'Yordam bilan' },
  { val: 3, label: '3', hint: 'Yaxshi' },
  { val: 4, label: '4', hint: 'Bemalol' },
];

export const PlaylistsDialog: React.FC<PlaylistsDialogProps> = ({
  open,
  onClose,
}) => {
  const { progress, vocab, addCustomWord, ratePortfolioItem, showToast } =
    useApp();

  const [activeTab, setActiveTab] = useState<LibraryTab>('books');
  const [bookFilter, setBookFilter] = useState<number>(0); // 0 = all, 1 = Beg, 2 = Elem
  const [unitFilter, setUnitFilter] = useState<number>(0); // 0 = all, 1..14
  const [wlSearch, setWlSearch] = useState('');
  const [playlistBookFilter, setPlaylistBookFilter] = useState<number>(-1);
  const [previewItem, setPreviewItem] = useState<ResourcePlaylist | null>(null);

  const existingVocabWords = useMemo(
    () => new Set(vocab.map((c) => c.word.toLowerCase())),
    [vocab],
  );

  const filteredBooks = useMemo(
    () =>
      bookFilter === 0
        ? LIBRARY_RESOURCES
        : LIBRARY_RESOURCES.filter((r) => r.book === bookFilter),
    [bookFilter],
  );

  const filteredReadings = useMemo(
    () =>
      bookFilter === 0
        ? READINGS
        : READINGS.filter((r) => r.book === bookFilter),
    [bookFilter],
  );

  const filteredWordlist = useMemo(() => {
    const q = wlSearch.trim().toLowerCase();
    return OFFICIAL_WORDLIST.filter((w) => {
      if (unitFilter > 0 && w.unit !== unitFilter) return false;
      if (!q) return true;
      return (
        w.word.toLowerCase().includes(q) ||
        w.exampleEn.toLowerCase().includes(q)
      );
    }).slice(0, 120);
  }, [unitFilter, wlSearch]);

  const filteredPortfolio = useMemo(
    () =>
      PORTFOLIO_ITEMS.filter((p) => {
        if (bookFilter > 0 && p.book !== bookFilter) return false;
        if (unitFilter > 0 && p.unit !== unitFilter) return false;
        return true;
      }),
    [bookFilter, unitFilter],
  );

  const filteredPlaylists = useMemo(
    () =>
      PLAYLISTS.filter((p) =>
        playlistBookFilter === -1 ? true : p.book === playlistBookFilter,
      ),
    [playlistBookFilter],
  );

  const portfolioRatings = progress.portfolioRatings ?? {};
  const ratedPortfolioCount = Object.keys(portfolioRatings).length;
  const completedReadingsCount = (progress.completedReadingIds ?? []).length;

  const kindBadge = (kind: LibraryResource['kind']) => {
    switch (kind) {
      case 'pdf':
        return {
          icon: FileText,
          label: 'PDF Darslik',
          cls: 'border-emerald-500/30 bg-emerald-500/15 text-emerald-500',
        };
      case 'audio':
        return {
          icon: Headphones,
          label: 'Audio CD (MP3)',
          cls: 'border-sky-500/30 bg-sky-500/15 text-sky-500',
        };
      case 'video':
        return {
          icon: Film,
          label: 'Video (MP4)',
          cls: 'border-violet-500/30 bg-violet-500/15 text-violet-500',
        };
      default:
        return {
          icon: FileArchive,
          label: 'Matnlar Arxivi',
          cls: 'border-amber-500/30 bg-amber-500/15 text-amber-500',
        };
    }
  };

  return (
    <NativeDialog
      open={open}
      onClose={() => {
        setPreviewItem(null);
        onClose();
      }}
      title="Headway 5th Edition — Darsliklar va Kutubxona"
      subtitle="Rasmiy PDF kitoblar, Workbook, Audio CD, Video darslar, 33 o‘qish matni, 950 Wordlist va CEFR Portfel"
      maxWidthClass="w-[min(96vw,64rem)]"
    >
      {/* Top 5 Navigation Tabs */}
      <div className="mb-4 flex flex-wrap gap-1.5 rounded-2xl bg-slate-100 p-1.5 dark:bg-slate-800">
        {[
          { id: 'books' as const, label: `PDF/Audio/Video (${LIBRARY_RESOURCES.length})` },
          { id: 'readings' as const, label: `O‘qish (${completedReadingsCount}/${READINGS.length})` },
          { id: 'wordlist' as const, label: `Wordlist (${OFFICIAL_WORDLIST.length})` },
          { id: 'portfolio' as const, label: `Til Portfeli (${ratedPortfolioCount}/${PORTFOLIO_ITEMS.length})` },
          { id: 'playlists' as const, label: `YouTube (${PLAYLISTS.length})` },
        ].map((tab) => (
          <button
            key={tab.id}
            type="button"
            onClick={() => setActiveTab(tab.id)}
            className={`flex-1 whitespace-nowrap rounded-xl px-3 py-2 text-xs font-extrabold transition ${
              activeTab === tab.id
                ? 'bg-emerald-500 text-slate-950 shadow-xs'
                : 'text-slate-600 hover:bg-slate-200/70 dark:text-slate-300 dark:hover:bg-slate-700/70'
            }`}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {/* TAB 1: PDF BOOKS, WORKBOOKS, AUDIO CDs, VIDEOS */}
      {activeTab === 'books' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-emerald-500/30 bg-emerald-500/10 p-3.5">
            <div>
              <p className="text-xs font-extrabold text-emerald-600 dark:text-emerald-300">
                Google Drive — To‘liq Headway 5e Kutubxonasi
              </p>
              <p className="text-[11px] text-slate-600 dark:text-slate-300">
                Beginner (1-kitob) va Elementary (2-kitob): Student&apos;s Book, Workbook with Key, Audio CD (349 MP3) va 28 ta Video
              </p>
            </div>
            <a
              href={HEADWAY_DRIVE_ROOT_URL}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-500 px-3.5 py-2 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400"
            >
              Barchasini ochish <ExternalLink className="h-3.5 w-3.5" />
            </a>
          </div>

          <div className="flex flex-wrap gap-2">
            {[
              { val: 0, label: `Barchasi (${LIBRARY_RESOURCES.length})` },
              { val: 1, label: '1-kitob • Beginner (A1)' },
              { val: 2, label: '2-kitob • Elementary (A2)' },
            ].map((chip) => (
              <button
                key={chip.val}
                type="button"
                onClick={() => setBookFilter(chip.val)}
                className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                  bookFilter === chip.val
                    ? 'bg-emerald-500 text-slate-950'
                    : 'border border-slate-200 bg-slate-100 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                }`}
              >
                {chip.label}
              </button>
            ))}
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {filteredBooks.map((res) => {
              const badge = kindBadge(res.kind);
              const Icon = badge.icon;
              return (
                <div
                  key={res.id}
                  className="flex flex-col justify-between gap-3 rounded-2xl border border-slate-200 bg-slate-50 p-4 transition hover:border-emerald-500/50 dark:border-slate-800 dark:bg-slate-800/60"
                >
                  <div>
                    <div className="flex items-center justify-between gap-2">
                      <span
                        className={`inline-flex items-center gap-1 rounded-lg border px-2 py-0.5 text-[11px] font-bold ${badge.cls}`}
                      >
                        <Icon className="h-3 w-3" />
                        {badge.label}
                      </span>
                      <span className="text-[11px] font-bold text-slate-400">
                        {res.sizeLabel}
                      </span>
                    </div>
                    <h3 className="mt-2 text-sm font-extrabold text-slate-900 dark:text-white">
                      {res.titleUz}
                    </h3>
                    <p className="mt-0.5 text-xs font-semibold text-emerald-600 dark:text-emerald-400">
                      {res.subtitleUz}
                    </p>
                    <p className="mt-1 text-xs text-slate-600 dark:text-slate-400">
                      {res.detailsUz}
                    </p>
                  </div>
                  <a
                    href={res.url}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-emerald-500 px-3 py-2 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400"
                  >
                    Ochish / Yuklab olish <ExternalLink className="h-3.5 w-3.5" />
                  </a>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* TAB 2: 33 READING PASSAGES + COMPREHENSION QUIZZES */}
      {activeTab === 'readings' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap gap-2">
              {[
                { val: 0, label: `Barchasi (${READINGS.length})` },
                { val: 1, label: '1-kitob • Beginner (21)' },
                { val: 2, label: '2-kitob • Elementary (12)' },
              ].map((chip) => (
                <button
                  key={chip.val}
                  type="button"
                  onClick={() => setBookFilter(chip.val)}
                  className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                    bookFilter === chip.val
                      ? 'bg-emerald-500 text-slate-950'
                      : 'border border-slate-200 bg-slate-100 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                  }`}
                >
                  {chip.label}
                </button>
              ))}
            </div>
            <span className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-500/15 px-3 py-1 text-xs font-extrabold text-emerald-500">
              <BookOpen className="h-3.5 w-3.5" />
              {completedReadingsCount}/{READINGS.length} yakunlandi
            </span>
          </div>

          <div className="space-y-4">
            {filteredReadings.map((passage) => (
              <ReadingPassageCard key={passage.id} passage={passage} compact />
            ))}
          </div>
        </div>
      )}

      {/* TAB 3: COMPLETE OFFICIAL BEGINNER WORDLIST (950 WORDS) */}
      {activeTab === 'wordlist' && (
        <div className="space-y-4">
          <div className="flex flex-col gap-2 sm:flex-row">
            <div className="relative flex-1">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
              <input
                type="text"
                value={wlSearch}
                onChange={(e) => setWlSearch(e.target.value)}
                placeholder="950 ta Headway Beginner so‘zidan qidirish..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50 py-2 pl-9 pr-3 text-xs font-medium outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              />
            </div>
            <select
              value={unitFilter}
              onChange={(e) => setUnitFilter(Number(e.target.value))}
              className="rounded-xl border border-slate-200 bg-slate-50 px-3 py-2 text-xs font-bold outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
            >
              <option value={0}>Barcha Unitlar (1–14)</option>
              {Array.from({ length: 14 }, (_, i) => i + 1).map((u) => (
                <option key={u} value={u}>
                  Unit {u}
                </option>
              ))}
            </select>
          </div>

          <p className="text-[11px] font-semibold text-slate-500 dark:text-slate-400">
            Jami 950 ta rasmiy Headway 5e Beginner Wordlist so‘zi (IPA transkripsiya va misol bilan). Istalgan so‘zni SM-2 lug‘atingizga qo‘shishingiz mumkin.
          </p>

          <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
            {filteredWordlist.map((entry) => {
              const inDeck = existingVocabWords.has(entry.word.toLowerCase());
              return (
                <div
                  key={entry.id}
                  className="flex items-start justify-between gap-2 rounded-2xl border border-slate-200 bg-slate-50 p-3 dark:border-slate-800 dark:bg-slate-800/60"
                >
                  <div className="min-w-0">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <span className="text-sm font-extrabold text-slate-900 dark:text-white">
                        {entry.word}
                      </span>
                      <span className="rounded bg-indigo-500/15 px-1.5 py-0.5 text-[10px] font-bold text-indigo-500">
                        {entry.pos}
                      </span>
                      <span className="rounded bg-emerald-500/15 px-1.5 py-0.5 text-[10px] font-bold text-emerald-600 dark:text-emerald-400">
                        U{entry.unit}
                      </span>
                    </div>
                    {entry.phonetic && (
                      <p className="mt-0.5 font-mono text-[11px] text-slate-400">
                        {entry.phonetic}
                      </p>
                    )}
                    <p className="mt-1 text-xs text-slate-600 dark:text-slate-300">
                      {entry.exampleEn}
                    </p>
                  </div>
                  <div className="flex shrink-0 items-center gap-1">
                    <button
                      type="button"
                      onClick={() =>
                        voiceService.speak(entry.word, progress.ttsAccent)
                      }
                      aria-label="Talaffuzni tinglash"
                      className="flex h-8 w-8 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-500 hover:bg-emerald-500 hover:text-slate-950"
                    >
                      <Volume2 className="h-3.5 w-3.5" />
                    </button>
                    <button
                      type="button"
                      disabled={inDeck}
                      onClick={() => {
                        addCustomWord({
                          word: entry.word,
                          translationUz: `Headway Beg U${entry.unit} (${entry.pos})`,
                          exampleEn: entry.exampleEn,
                          exampleUz: `Unit ${entry.unit} rasmiy namunaviy gap`,
                          book: 1,
                          topicId: entry.unit,
                          partOfSpeech: entry.pos,
                          phonetic: entry.phonetic,
                        });
                        showToast(
                          `"${entry.word}" SM-2 lug'atiga qo'shildi! +10 XP`,
                          'emerald',
                        );
                      }}
                      title={inDeck ? 'Lug‘atingizda mavjud' : 'SM-2 lug‘atga qo‘shish'}
                      className={`flex h-8 w-8 items-center justify-center rounded-xl transition ${
                        inDeck
                          ? 'bg-emerald-500/20 text-emerald-500'
                          : 'bg-indigo-500/15 text-indigo-500 hover:bg-indigo-500 hover:text-white'
                      }`}
                    >
                      {inDeck ? (
                        <CheckCircle2 className="h-3.5 w-3.5" />
                      ) : (
                        <Plus className="h-3.5 w-3.5" />
                      )}
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* TAB 4: LANGUAGE PORTFOLIO (CEFR CAN-DO CHECKLIST) */}
      {activeTab === 'portfolio' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-indigo-500/25 bg-indigo-500/10 p-3.5">
            <div className="flex items-center gap-2.5">
              <ClipboardCheck className="h-5 w-5 text-indigo-500" />
              <div>
                <p className="text-xs font-extrabold text-indigo-600 dark:text-indigo-300">
                  Headway 5e Til Portfeli (CEFR A1 & A2 — &ldquo;Men qila olaman&rdquo;)
                </p>
                <p className="text-[11px] text-slate-600 dark:text-slate-300">
                  Har bir ko‘nikmani 1 (Qiyin) dan 4 (Bemalol) gacha baholang — har bir yangi baho +5 XP!
                </p>
              </div>
            </div>
            <span className="rounded-xl bg-indigo-500 px-3 py-1 text-xs font-extrabold text-white">
              {ratedPortfolioCount}/{PORTFOLIO_ITEMS.length}
            </span>
          </div>

          <div className="flex flex-wrap gap-2">
            {[
              { val: 0, label: 'Barchasi' },
              { val: 1, label: 'Beginner A1 (251)' },
              { val: 2, label: 'Elementary A2 (60)' },
            ].map((chip) => (
              <button
                key={chip.val}
                type="button"
                onClick={() => {
                  setBookFilter(chip.val);
                  setUnitFilter(0);
                }}
                className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                  bookFilter === chip.val
                    ? 'bg-emerald-500 text-slate-950'
                    : 'border border-slate-200 bg-slate-100 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                }`}
              >
                {chip.label}
              </button>
            ))}
            <select
              value={unitFilter}
              onChange={(e) => setUnitFilter(Number(e.target.value))}
              className="rounded-xl border border-slate-200 bg-slate-100 px-3 py-1.5 text-xs font-bold dark:border-slate-700 dark:bg-slate-800"
            >
              <option value={0}>Barcha Unitlar</option>
              {Array.from({ length: bookFilter === 2 ? 12 : 14 }, (_, i) => i + 1).map(
                (u) => (
                  <option key={u} value={u}>
                    Unit {u}
                  </option>
                ),
              )}
            </select>
          </div>

          <div className="space-y-2">
            {filteredPortfolio.slice(0, 80).map((item) => {
              const rating = portfolioRatings[item.id] ?? 0;
              return (
                <div
                  key={item.id}
                  className="flex flex-col justify-between gap-2 rounded-2xl border border-slate-200 bg-slate-50 p-3 sm:flex-row sm:items-center dark:border-slate-800 dark:bg-slate-800/60"
                >
                  <div className="min-w-0">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <span className="rounded bg-emerald-500/15 px-1.5 py-0.5 text-[10px] font-extrabold text-emerald-600 dark:text-emerald-400">
                        {item.cefr} • U{item.unit}
                      </span>
                      <span className="rounded bg-indigo-500/15 px-1.5 py-0.5 text-[10px] font-bold text-indigo-500">
                        {item.skillUz}
                      </span>
                    </div>
                    <p className="mt-1 text-xs font-bold text-slate-900 dark:text-white">
                      {item.statementEn}
                    </p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      🇺🇿 {item.statementUz}
                    </p>
                  </div>
                  <div className="flex shrink-0 items-center gap-1">
                    {RATING_LABELS.map((r) => (
                      <button
                        key={r.val}
                        type="button"
                        title={r.hint}
                        onClick={() => ratePortfolioItem(item.id, r.val)}
                        className={`h-8 w-8 rounded-xl text-xs font-extrabold transition ${
                          rating === r.val
                            ? r.val >= 3
                              ? 'bg-emerald-500 text-slate-950'
                              : 'bg-amber-400 text-slate-950'
                            : 'border border-slate-200 bg-white text-slate-500 hover:border-emerald-500 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-400'
                        }`}
                      >
                        {r.label}
                      </button>
                    ))}
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* TAB 5: YOUTUBE PLAYLISTS (15) */}
      {activeTab === 'playlists' && (
        <div>
          {previewItem && (
            <div className="mb-5 overflow-hidden rounded-2xl border border-emerald-500/35 bg-slate-950">
              <div className="flex items-center justify-between gap-3 border-b border-slate-800 px-4 py-2.5 text-white">
                <div className="min-w-0">
                  <p className="truncate text-sm font-bold">{previewItem.titleUz}</p>
                  <p className="truncate text-xs text-slate-400">
                    {previewItem.categoryUz}
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  <a
                    href={getPlaylistUrl(previewItem)}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/20 px-2.5 py-1 text-xs font-bold text-emerald-300 transition hover:bg-emerald-500/30"
                  >
                    YouTube <ExternalLink className="h-3.5 w-3.5" />
                  </a>
                  <button
                    type="button"
                    onClick={() => setPreviewItem(null)}
                    className="rounded-lg bg-slate-800 px-2.5 py-1 text-xs font-semibold text-slate-300 hover:bg-slate-700"
                  >
                    Yopish
                  </button>
                </div>
              </div>
              <div className="aspect-video w-full">
                <iframe
                  src={getPlaylistEmbedUrl(previewItem)}
                  title={previewItem.titleUz}
                  className="h-full w-full"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowFullScreen
                />
              </div>
            </div>
          )}

          <div className="mb-4 flex flex-wrap gap-2">
            {[
              { value: -1, label: `Barchasi (${PLAYLISTS.length})` },
              { value: 1, label: '1-kitob' },
              { value: 2, label: '2-kitob' },
              { value: 3, label: '3-kitob' },
              { value: 4, label: '4-kitob' },
              { value: 5, label: '5-kitob' },
              { value: 6, label: '6-kitob' },
              { value: 0, label: 'Bonus' },
            ].map((chip) => {
              const active = playlistBookFilter === chip.value;
              return (
                <button
                  key={chip.value}
                  type="button"
                  onClick={() => setPlaylistBookFilter(chip.value)}
                  className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                    active
                      ? 'bg-emerald-500 text-slate-950 shadow-sm'
                      : 'border border-slate-200 bg-slate-100 text-slate-700 hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:bg-slate-700'
                  }`}
                >
                  {chip.label}
                </button>
              );
            })}
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {filteredPlaylists.map((item) => {
              const meta = item.book > 0 ? getBookMeta(item.book) : null;
              return (
                <div
                  key={item.id}
                  className="flex flex-col justify-between gap-3 rounded-2xl border border-slate-200 bg-slate-50 p-4 transition hover:border-emerald-500/50 dark:border-slate-800 dark:bg-slate-800/60"
                >
                  <div>
                    <div className="flex items-center justify-between gap-2">
                      <span
                        className={`inline-flex items-center gap-1 rounded-lg border px-2 py-0.5 text-[11px] font-bold ${
                          meta
                            ? meta.badgeClass
                            : 'border-amber-500/30 bg-amber-500/15 text-amber-500 dark:text-amber-300'
                        }`}
                      >
                        {meta ? (
                          <Headphones className="h-3 w-3" />
                        ) : (
                          <Sparkles className="h-3 w-3" />
                        )}
                        {item.categoryUz}
                      </span>
                      <span className="text-[11px] font-semibold text-slate-400">
                        {item.book > 0 ? `${item.book}-kitob` : 'Bonus'}
                      </span>
                    </div>
                    <h3 className="mt-2 text-sm font-extrabold text-slate-900 dark:text-white">
                      {item.titleUz}
                    </h3>
                    <p className="mt-1 text-xs text-slate-600 dark:text-slate-400">
                      {item.descriptionUz}
                    </p>
                  </div>
                  <div className="flex items-center gap-2 pt-1">
                    <button
                      type="button"
                      onClick={() => setPreviewItem(item)}
                      className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl bg-emerald-500 px-3 py-2 text-xs font-bold text-slate-950 transition hover:bg-emerald-400"
                    >
                      <Play className="h-3.5 w-3.5 fill-current" />
                      Shu yerda ko‘rish
                    </button>
                    <a
                      href={getPlaylistUrl(item)}
                      target="_blank"
                      rel="noreferrer"
                      className="inline-flex items-center justify-center gap-1 rounded-xl border border-slate-300 px-3 py-2 text-xs font-bold text-slate-700 transition hover:bg-slate-200 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-700"
                    >
                      <ExternalLink className="h-3.5 w-3.5" />
                    </a>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}
    </NativeDialog>
  );
};
