import React, { useEffect, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  Bot,
  CheckCircle2,
  ClipboardCheck,
  Download,
  ExternalLink,
  FileText,
  Film,
  FolderOpen,
  Gamepad2,
  Headphones,
  Layers,
  Library,
  Play,
  Puzzle,
  Star,
  Volume2,
} from 'lucide-react';
import { InlineMediaPlayer } from '../components/InlineMediaPlayer';
import { ReadingPassageCard } from '../components/ReadingPassageCard';
import {
  getTopicProgress,
  getTopicStarCount,
  isTopicCompleted,
  useApp,
} from '../context/AppContext';
import {
  TOTAL_TOPICS,
  formatUnitTag,
  getBookMeta,
  getTopicById,
} from '../data/curriculum';
import {
  getBookPdfsForBook,
  getLessonVideo,
  getMediaForTopic,
  getPortfolioForTopic,
  getReadingsForTopic,
} from '../data/headway5e';
import { voiceService } from '../services/voiceService';
import type { HeadwayMediaItem } from '../types';

export const ClassroomPage: React.FC = () => {
  const { topicId: rawId } = useParams();
  const navigate = useNavigate();
  const topicId = Math.max(1, Math.min(TOTAL_TOPICS, Number(rawId) || 1));
  const topic = getTopicById(topicId);
  const bookMeta = getBookMeta(topic.book);

  const {
    progress,
    toggleVideoWatched,
    toggleTopicCompleted,
    saveTopicNote,
    ratePortfolioItem,
    setPlaylistsOpen,
    startNewPractice,
    showToast,
  } = useApp();

  const tp = getTopicProgress(progress, topic.id);
  const completed = isTopicCompleted(tp, topic.videoIds);
  const stars = getTopicStarCount(tp);
  const topicReadings = getReadingsForTopic(topic.id);
  const topicPortfolio = getPortfolioForTopic(topic.id);
  const topicMedia = getMediaForTopic(topic.id);
  const topicVideos = topicMedia.filter((m) => m.kind === 'video');
  const topicAudios = topicMedia.filter(
    (m) => m.kind === 'sb_audio' || m.kind === 'wb_audio',
  );
  const topicReadingPdfs = topicMedia.filter((m) => m.kind === 'reading_pdf');
  const bookPdfs = getBookPdfsForBook(topic.book);
  const portfolioRatings = progress.portfolioRatings ?? {};

  const [videoIdx, setVideoIdx] = useState(0);
  const [forceYoutube, setForceYoutube] = useState(false);
  const [videoRate, setVideoRate] = useState(1.0);
  const [localVideoUrl, setLocalVideoUrl] = useState<string | null>(null);
  const lessonVideoRef = useRef<HTMLVideoElement | null>(null);
  const filePickerRef = useRef<HTMLInputElement | null>(null);
  const [activeMedia, setActiveMedia] = useState<HeadwayMediaItem | null>(null);
  const [rightTab, setRightTab] = useState<
    'grammar' | 'reading' | 'portfolio' | 'notes'
  >('grammar');
  const [noteDraft, setNoteDraft] = useState(tp.notes);

  useEffect(() => {
    setVideoIdx(0);
    setForceYoutube(false);
    setVideoRate(1.0);
    setLocalVideoUrl((prev) => {
      if (prev) URL.revokeObjectURL(prev);
      return null;
    });
    setActiveMedia(null);
    setRightTab('grammar');
    setNoteDraft(getTopicProgress(progress, topicId).notes);
  }, [topicId]);

  useEffect(() => {
    setForceYoutube(false);
    setLocalVideoUrl((prev) => {
      if (prev) URL.revokeObjectURL(prev);
      return null;
    });
  }, [videoIdx]);

  const activeVideoId = topic.videoIds[videoIdx] ?? topic.videoIds[0];
  const lessonVideo = getLessonVideo(activeVideoId);
  const hasDirectSingleMp4 = Boolean(
    lessonVideo && (!lessonVideo.partUrls || lessonVideo.partUrls.length === 0),
  );
  const useDirectMp4 = Boolean((hasDirectSingleMp4 || localVideoUrl) && !forceYoutube);
  const isVideoWatched = activeVideoId
    ? tp.watchedVideoIds.includes(activeVideoId)
    : false;

  const handleVideoRate = (r: number) => {
    setVideoRate(r);
    if (lessonVideoRef.current) {
      lessonVideoRef.current.playbackRate = r;
    }
  };

  const handleLocalFilePick = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    if (localVideoUrl) URL.revokeObjectURL(localVideoUrl);
    setLocalVideoUrl(URL.createObjectURL(file));
    setForceYoutube(false);
    showToast(`Oflayn video ochildi: ${file.name} ⚡`, 'emerald');
    e.target.value = '';
  };

  const handleToggleWatched = () => {
    if (!activeVideoId) return;
    const added = toggleVideoWatched(topic.id, activeVideoId);
    showToast(
      added
        ? 'Video ko‘rildi deb belgilandi! +25 XP 🎉'
        : 'Video belgisi olib tashlandi.',
      added ? 'emerald' : 'amber',
    );
  };

  const handleCompleteTopic = () => {
    toggleTopicCompleted(topic.id);
    showToast(
      completed
        ? 'Mavzu yakunlangan holatdan chiqarildi.'
        : 'Tabriklaymiz! Mavzu yakunlandi (+50 XP) ✅',
      completed ? 'amber' : 'emerald',
    );
  };

  const handleAskTutor = () => {
    startNewPractice({ mode: 'tutor', topicId: topic.id });
    navigate('/tutor');
  };

  return (
    <div className="space-y-6">
      {/* Top Breadcrumb & Prev/Next Controls */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <Link
          to="/"
          className="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-3.5 py-2 text-xs font-bold text-slate-700 transition hover:bg-slate-100 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200 dark:hover:bg-slate-800"
        >
          <ArrowLeft className="h-4 w-4" />
          Yo‘l xaritasiga qaytish
        </Link>

        <div className="flex items-center gap-2">
          <button
            type="button"
            disabled={topicId <= 1}
            onClick={() => navigate(`/classroom/${topicId - 1}`)}
            className="inline-flex items-center gap-1 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold text-slate-700 transition hover:bg-slate-100 disabled:opacity-40 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200"
          >
            <ArrowLeft className="h-3.5 w-3.5" /> Oldingi
          </button>
          <button
            type="button"
            disabled={topicId >= TOTAL_TOPICS}
            onClick={() => navigate(`/classroom/${topicId + 1}`)}
            className="inline-flex items-center gap-1 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold text-slate-700 transition hover:bg-slate-100 disabled:opacity-40 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200"
          >
            Keyingi <ArrowRight className="h-3.5 w-3.5" />
          </button>
        </div>
      </div>

      {/* Topic Title Card */}
      <div className="flex flex-col justify-between gap-4 rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900 sm:flex-row sm:items-center">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <span
              className={`rounded-lg border px-2.5 py-0.5 text-xs font-bold ${bookMeta.badgeClass}`}
            >
              {topic.day}-kun • {formatUnitTag(topic)} • #{topic.id}
            </span>
            <div className="flex items-center gap-0.5">
              {[1, 2, 3].map((n) => (
                <Star
                  key={n}
                  className={`h-4 w-4 ${
                    n <= stars
                      ? 'fill-amber-400 text-amber-400'
                      : 'text-slate-300 dark:text-slate-700'
                  }`}
                />
              ))}
            </div>
          </div>
          <h1 className="mt-2 text-xl font-extrabold tracking-tight sm:text-2xl">
            {topic.titleUz}
          </h1>
        </div>

        <button
          type="button"
          onClick={handleCompleteTopic}
          className={`inline-flex shrink-0 items-center justify-center gap-2 rounded-2xl px-4 py-3 text-xs font-extrabold transition ${
            completed
              ? 'border border-emerald-500/40 bg-emerald-500/15 text-emerald-500'
              : 'bg-emerald-500 text-slate-950 shadow-md shadow-emerald-500/20 hover:bg-emerald-400'
          }`}
        >
          <CheckCircle2 className="h-4 w-4" />
          {completed ? 'Yakunlangan' : 'Mavzuni yakunlash (+50 XP)'}
        </button>
      </div>

      {/* Main 2-Column Classroom Workspace */}
      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Left: Video Player + Video Switcher + Quick Practice */}
        <div className="space-y-4 xl:col-span-7">
          <div className="overflow-hidden rounded-3xl border border-slate-200 bg-slate-950 shadow-lg dark:border-slate-800">
            <div className="aspect-video w-full bg-black">
              {useDirectMp4 ? (
                <video
                  key={localVideoUrl ?? lessonVideo?.mp4Url}
                  ref={lessonVideoRef}
                  src={localVideoUrl ?? lessonVideo?.mp4Url}
                  controls
                  playsInline
                  preload="metadata"
                  onLoadedMetadata={() => {
                    if (lessonVideoRef.current) {
                      lessonVideoRef.current.playbackRate = videoRate;
                    }
                  }}
                  className="h-full w-full bg-black"
                />
              ) : activeVideoId ? (
                <iframe
                  key={activeVideoId}
                  src={`https://www.youtube.com/embed/${activeVideoId}?rel=0&modestbranding=1`}
                  title={`${topic.titleUz} - Video ${videoIdx + 1}`}
                  className="h-full w-full"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowFullScreen
                />
              ) : (
                <div className="flex h-full items-center justify-center text-sm text-slate-400">
                  Video mavjud emas
                </div>
              )}
            </div>

            {/* Direct MP4 & Offline Bar */}
            {(lessonVideo || localVideoUrl) && (
              <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-800 bg-slate-950 px-4 py-2 text-xs text-slate-200">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/20 px-2 py-0.5 text-[11px] font-extrabold text-emerald-300">
                    {localVideoUrl
                      ? '⚡ 100% Oflayn (Qurilmadan)'
                      : hasDirectSingleMp4
                        ? `🎬 Ichki MP4 • ${lessonVideo!.height >= 720 ? `${lessonVideo!.height}p HD` : `${lessonVideo!.height}p`} • ${lessonVideo!.sizeLabel}`
                        : `📱 Android APK’da 1-bosishda oflayn (${lessonVideo!.height >= 720 ? `${lessonVideo!.height}p HD` : `${lessonVideo!.height}p`} • ${lessonVideo!.sizeLabel})`}
                  </span>
                  {useDirectMp4 && (
                    <div className="flex items-center gap-1">
                      {[0.75, 1.0, 1.25, 1.5].map((r) => (
                        <button
                          key={r}
                          type="button"
                          onClick={() => handleVideoRate(r)}
                          className={`rounded-md px-2 py-0.5 text-[11px] font-extrabold transition ${
                            videoRate === r
                              ? 'bg-emerald-500 text-slate-950'
                              : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
                          }`}
                        >
                          {r}x
                        </button>
                      ))}
                    </div>
                  )}
                </div>

                <div className="flex flex-wrap items-center gap-1.5">
                  {hasDirectSingleMp4 && lessonVideo && (
                    <a
                      href={lessonVideo.mp4Url}
                      download={`${lessonVideo.youtubeId}.mp4`}
                      className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/20 px-2.5 py-1 text-[11px] font-bold text-emerald-300 hover:bg-emerald-500/30"
                    >
                      <Download className="h-3.5 w-3.5" />
                      Oflayn yuklab olish
                    </a>
                  )}
                  <button
                    type="button"
                    onClick={() => filePickerRef.current?.click()}
                    className="inline-flex items-center gap-1 rounded-lg bg-slate-800 px-2.5 py-1 text-[11px] font-bold text-slate-200 hover:bg-slate-700"
                  >
                    <FolderOpen className="h-3.5 w-3.5" />
                    Oflayn ochish
                  </button>
                  {hasDirectSingleMp4 && (
                    <button
                      type="button"
                      onClick={() => setForceYoutube((v) => !v)}
                      className="rounded-lg bg-slate-800 px-2.5 py-1 text-[11px] font-bold text-slate-300 hover:bg-slate-700"
                    >
                      {forceYoutube ? 'Ichki MP4' : 'YouTube'}
                    </button>
                  )}
                  <input
                    ref={filePickerRef}
                    type="file"
                    accept="video/mp4,video/*"
                    onChange={handleLocalFilePick}
                    className="hidden"
                  />
                </div>
              </div>
            )}

            {/* Video Action Toolbar */}
            <div className="flex flex-wrap items-center justify-between gap-3 bg-slate-900 px-4 py-3 text-white">
              <div className="flex flex-wrap items-center gap-2">
                {topic.videoIds.map((vid, idx) => {
                  const watched = tp.watchedVideoIds.includes(vid);
                  const isCurrent = idx === videoIdx;
                  return (
                    <button
                      key={vid}
                      type="button"
                      onClick={() => setVideoIdx(idx)}
                      className={`inline-flex items-center gap-1.5 rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                        isCurrent
                          ? 'bg-emerald-500 text-slate-950'
                          : watched
                            ? 'bg-emerald-500/20 text-emerald-300 hover:bg-emerald-500/30'
                            : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
                      }`}
                    >
                      {watched ? (
                        <CheckCircle2 className="h-3.5 w-3.5" />
                      ) : (
                        <Play className="h-3 w-3 fill-current" />
                      )}
                      {idx + 1}-video
                    </button>
                  );
                })}
              </div>

              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={handleToggleWatched}
                  className={`inline-flex items-center gap-1.5 rounded-xl px-3.5 py-1.5 text-xs font-extrabold transition ${
                    isVideoWatched
                      ? 'border border-emerald-500/40 bg-emerald-500/20 text-emerald-300'
                      : 'bg-indigo-500 text-white hover:bg-indigo-400'
                  }`}
                >
                  <CheckCircle2 className="h-3.5 w-3.5" />
                  {isVideoWatched ? 'Ko‘rildi ✓' : 'Ko‘rildi (+25 XP)'}
                </button>
                {activeVideoId && (
                  <a
                    href={`https://www.youtube.com/watch?v=${activeVideoId}`}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1 rounded-xl bg-slate-800 px-3 py-1.5 text-xs font-bold text-slate-300 transition hover:bg-slate-700"
                  >
                    YouTube <ExternalLink className="h-3.5 w-3.5" />
                  </a>
                )}
              </div>
            </div>
          </div>

          {/* Official Extracted Headway 5e Unit Videos, Audio CDs & PDFs */}
          {(topicVideos.length > 0 ||
            topicAudios.length > 0 ||
            topicReadingPdfs.length > 0 ||
            bookPdfs.length > 0) && (
            <div className="space-y-3 rounded-3xl border border-emerald-500/30 bg-white p-5 dark:border-emerald-500/25 dark:bg-slate-900">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <h2 className="flex items-center gap-2 text-sm font-extrabold text-emerald-600 dark:text-emerald-400">
                  <Library className="h-4 w-4" />
                  Headway 5e Rasmiy Fayllar — Unit {topic.unit}
                </h2>
                <button
                  type="button"
                  onClick={() => setPlaylistsOpen(true)}
                  className="text-xs font-bold text-slate-500 hover:text-emerald-500"
                >
                  To‘liq kutubxona →
                </button>
              </div>

              {activeMedia && (
                <InlineMediaPlayer
                  item={activeMedia}
                  onClose={() => setActiveMedia(null)}
                />
              )}

              {topicVideos.length > 0 && (
                <div>
                  <p className="mb-1.5 text-[11px] font-extrabold uppercase tracking-wider text-slate-400">
                    Unit {topic.unit} Rasmiy Videolari ({topicVideos.length} MP4)
                  </p>
                  <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
                    {topicVideos.map((v) => (
                      <button
                        key={v.id}
                        type="button"
                        onClick={() => setActiveMedia(v)}
                        className={`flex items-center justify-between gap-2 rounded-xl border px-3 py-2 text-left text-xs font-bold transition ${
                          activeMedia?.id === v.id
                            ? 'border-emerald-500 bg-emerald-500/15 text-emerald-600 dark:text-emerald-300'
                            : 'border-violet-500/25 bg-violet-500/10 text-slate-800 hover:bg-violet-500/20 dark:text-slate-100'
                        }`}
                      >
                        <span className="flex min-w-0 items-center gap-2">
                          <Film className="h-4 w-4 shrink-0 text-violet-500" />
                          <span className="truncate">{v.titleUz}</span>
                        </span>
                        <span className="shrink-0 text-[10px] text-slate-400">
                          {v.sizeLabel}
                        </span>
                      </button>
                    ))}
                  </div>
                </div>
              )}

              {topicAudios.length > 0 && (
                <div>
                  <p className="mb-1.5 text-[11px] font-extrabold uppercase tracking-wider text-slate-400">
                    Unit {topic.unit} Audio CD Treklar ({topicAudios.length} MP3)
                  </p>
                  <div className="flex max-h-44 flex-wrap gap-1.5 overflow-y-auto pr-1">
                    {topicAudios.map((a) => (
                      <button
                        key={a.id}
                        type="button"
                        onClick={() => setActiveMedia(a)}
                        className={`inline-flex items-center gap-1.5 rounded-xl border px-2.5 py-1.5 text-[11px] font-bold transition ${
                          activeMedia?.id === a.id
                            ? 'border-emerald-500 bg-emerald-500 text-slate-950'
                            : 'border-sky-500/25 bg-sky-500/10 text-sky-700 hover:bg-sky-500/20 dark:text-sky-300'
                        }`}
                      >
                        <Headphones className="h-3 w-3" />
                        {a.titleUz}
                      </button>
                    ))}
                  </div>
                </div>
              )}

              {(topicReadingPdfs.length > 0 || bookPdfs.length > 0) && (
                <div>
                  <p className="mb-1.5 text-[11px] font-extrabold uppercase tracking-wider text-slate-400">
                    PDF Darsliklar va O‘qish Matnlari
                  </p>
                  <div className="flex flex-wrap gap-1.5">
                    {topicReadingPdfs.map((p) => (
                      <button
                        key={p.id}
                        type="button"
                        onClick={() => setActiveMedia(p)}
                        className="inline-flex items-center gap-1.5 rounded-xl border border-emerald-500/30 bg-emerald-500/10 px-2.5 py-1.5 text-[11px] font-bold text-emerald-700 hover:bg-emerald-500/20 dark:text-emerald-300"
                      >
                        <FileText className="h-3 w-3" />
                        {p.titleUz}
                      </button>
                    ))}
                    {bookPdfs.slice(0, 3).map((b) => (
                      <button
                        key={b.id}
                        type="button"
                        onClick={() => setActiveMedia(b)}
                        className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-slate-100 px-2.5 py-1.5 text-[11px] font-bold text-slate-700 hover:border-emerald-500/50 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200"
                      >
                        <BookOpen className="h-3 w-3 text-emerald-500" />
                        {b.titleUz.replace('Headway 5e ', '')}
                      </button>
                    ))}
                  </div>
                </div>
              )}
            </div>
          )}

          {/* Topic Practice Shortcuts */}
          <div className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <h2 className="flex items-center gap-2 text-sm font-extrabold">
              <Gamepad2 className="h-4 w-4 text-indigo-500" />
              Mavzuni mustahkamlash (Yulduzcha yig‘ing)
            </h2>
            <div className="mt-3 grid grid-cols-1 gap-2.5 sm:grid-cols-2">
              <button
                type="button"
                onClick={() => navigate(`/games/sentence-builder?topic=${topic.id}`)}
                className="flex items-center justify-between rounded-2xl border border-indigo-500/30 bg-indigo-500/10 p-3.5 text-left transition hover:bg-indigo-500/20"
              >
                <div className="flex items-center gap-3">
                  <Puzzle className="h-5 w-5 text-indigo-400" />
                  <div>
                    <p className="text-xs font-extrabold">Gap Tuzish O‘yini</p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      {tp.sentenceCleared ? 'Bajarilgan ✓' : 'So‘zlardan gap yig‘ing'}
                    </p>
                  </div>
                </div>
                <ArrowRight className="h-4 w-4 text-indigo-400" />
              </button>

              <button
                type="button"
                onClick={() => navigate(`/games/grammar-drills?topic=${topic.id}`)}
                className="flex items-center justify-between rounded-2xl border border-amber-500/30 bg-amber-500/10 p-3.5 text-left transition hover:bg-amber-500/20"
              >
                <div className="flex items-center gap-3">
                  <Layers className="h-5 w-5 text-amber-400" />
                  <div>
                    <p className="text-xs font-extrabold">Grammatika Mashqi</p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      {tp.grammarCleared ? 'Bajarilgan ✓' : 'Test va xatoni topish'}
                    </p>
                  </div>
                </div>
                <ArrowRight className="h-4 w-4 text-amber-400" />
              </button>

              <button
                type="button"
                onClick={() => navigate(`/games/flashcards?book=${topic.book}&topic=${topic.id}`)}
                className="flex items-center justify-between rounded-2xl border border-emerald-500/30 bg-emerald-500/10 p-3.5 text-left transition hover:bg-emerald-500/20"
              >
                <div className="flex items-center gap-3">
                  <BookOpen className="h-5 w-5 text-emerald-400" />
                  <div>
                    <p className="text-xs font-extrabold">SM-2 Lug‘at Kartochkalari</p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      {tp.vocabCleared ? 'Bajarilgan ✓' : `${topic.book}-kitob so‘zlari`}
                    </p>
                  </div>
                </div>
                <ArrowRight className="h-4 w-4 text-emerald-400" />
              </button>

              <button
                type="button"
                onClick={handleAskTutor}
                className="flex items-center justify-between rounded-2xl border border-violet-500/30 bg-violet-500/10 p-3.5 text-left transition hover:bg-violet-500/20"
              >
                <div className="flex items-center gap-3">
                  <Bot className="h-5 w-5 text-violet-400" />
                  <div>
                    <p className="text-xs font-extrabold">AI Ustoz bilan mashq</p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      Ushbu mavzu bo‘yicha jonli tahlil
                    </p>
                  </div>
                </div>
                <ArrowRight className="h-4 w-4 text-violet-400" />
              </button>
            </div>
          </div>
        </div>

        {/* Right: Grammar Cheat-Sheet, Headway 5e Readings, Portfolio & Notes */}
        <div className="xl:col-span-5 space-y-4">
          <div className="rounded-3xl border border-slate-200 bg-white p-5 dark:border-slate-800 dark:bg-slate-900">
            <div className="flex flex-wrap gap-1 rounded-2xl bg-slate-100 p-1 dark:bg-slate-800">
              <button
                type="button"
                onClick={() => setRightTab('grammar')}
                className={`flex flex-1 items-center justify-center gap-1 rounded-xl px-2 py-2 text-xs font-extrabold transition ${
                  rightTab === 'grammar'
                    ? 'bg-white text-emerald-600 shadow-xs dark:bg-slate-900 dark:text-emerald-400'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              >
                <BookOpen className="h-3.5 w-3.5" />
                Qoida
              </button>
              {topicReadings.length > 0 && (
                <button
                  type="button"
                  onClick={() => setRightTab('reading')}
                  className={`flex flex-1 items-center justify-center gap-1 rounded-xl px-2 py-2 text-xs font-extrabold transition ${
                    rightTab === 'reading'
                      ? 'bg-white text-emerald-600 shadow-xs dark:bg-slate-900 dark:text-emerald-400'
                      : 'text-slate-500 dark:text-slate-400'
                  }`}
                >
                  <BookOpen className="h-3.5 w-3.5" />
                  O‘qish ({topicReadings.length})
                </button>
              )}
              {topicPortfolio.length > 0 && (
                <button
                  type="button"
                  onClick={() => setRightTab('portfolio')}
                  className={`flex flex-1 items-center justify-center gap-1 rounded-xl px-2 py-2 text-xs font-extrabold transition ${
                    rightTab === 'portfolio'
                      ? 'bg-white text-emerald-600 shadow-xs dark:bg-slate-900 dark:text-emerald-400'
                      : 'text-slate-500 dark:text-slate-400'
                  }`}
                >
                  <ClipboardCheck className="h-3.5 w-3.5" />
                  Portfel
                </button>
              )}
              <button
                type="button"
                onClick={() => setRightTab('notes')}
                className={`flex flex-1 items-center justify-center gap-1 rounded-xl px-2 py-2 text-xs font-extrabold transition ${
                  rightTab === 'notes'
                    ? 'bg-white text-emerald-600 shadow-xs dark:bg-slate-900 dark:text-emerald-400'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              >
                <FileText className="h-3.5 w-3.5" />
                Qaydlar
              </button>
            </div>

            {rightTab === 'grammar' ? (
              <div className="mt-5 space-y-5">
                {/* Summary */}
                <div>
                  <h3 className="text-xs font-extrabold uppercase tracking-wider text-slate-400">
                    Qisqacha tushuntirish
                  </h3>
                  <p className="mt-2 rounded-2xl border border-slate-200 bg-slate-50 p-4 text-sm leading-relaxed text-slate-700 dark:border-slate-800 dark:bg-slate-800/50 dark:text-slate-200">
                    {topic.grammarSummaryUz}
                  </p>
                </div>

                {/* Formulas */}
                {topic.formulas.length > 0 && (
                  <div>
                    <h3 className="text-xs font-extrabold uppercase tracking-wider text-slate-400">
                      Formulalar
                    </h3>
                    <div className="mt-2 space-y-2">
                      {topic.formulas.map((formula, idx) => (
                        <div
                          key={idx}
                          className="rounded-xl border border-indigo-500/25 bg-indigo-500/10 px-3.5 py-2.5 font-mono text-xs font-bold text-indigo-700 dark:text-indigo-200"
                        >
                          {formula}
                        </div>
                      ))}
                    </div>
                  </div>
                )}

                {/* Examples with TTS */}
                {topic.examples.length > 0 && (
                  <div>
                    <h3 className="text-xs font-extrabold uppercase tracking-wider text-slate-400">
                      Misollar (tinglash uchun bosing)
                    </h3>
                    <div className="mt-2 space-y-2.5">
                      {topic.examples.map((ex, idx) => (
                        <div
                          key={idx}
                          className="flex items-start justify-between gap-3 rounded-2xl border border-slate-200 bg-slate-50 p-3.5 dark:border-slate-800 dark:bg-slate-800/50"
                        >
                          <div className="min-w-0">
                            <p className="text-sm font-bold text-slate-900 dark:text-white">
                              {ex.en}
                            </p>
                            <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
                              🇺🇿 {ex.uz}
                            </p>
                          </div>
                          <div className="flex shrink-0 items-center gap-1.5">
                            <button
                              type="button"
                              onClick={() =>
                                voiceService.speak(ex.en, progress.ttsAccent)
                              }
                              aria-label="Inglizcha talaffuzni tinglash"
                              className="flex h-9 w-9 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-500 transition hover:bg-emerald-500 hover:text-slate-950"
                            >
                              <Volume2 className="h-4 w-4" />
                            </button>
                            <button
                              type="button"
                              onClick={() =>
                                voiceService.speak(ex.en, {
                                  accent: progress.ttsAccent,
                                  slow: true,
                                })
                              }
                              title="Sekinroq tinglash"
                              aria-label="Sekinroq tinglash"
                              className="flex h-9 w-9 items-center justify-center rounded-xl bg-sky-500/15 text-xs font-bold text-sky-500 transition hover:bg-sky-500 hover:text-slate-950"
                            >
                              🐢
                            </button>
                          </div>
                        </div>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            ) : rightTab === 'reading' ? (
              <div className="mt-4 space-y-4">
                {topicReadings.map((passage) => (
                  <ReadingPassageCard key={passage.id} passage={passage} />
                ))}
              </div>
            ) : rightTab === 'portfolio' ? (
              <div className="mt-4 space-y-2.5">
                <p className="text-xs text-slate-500 dark:text-slate-400">
                  Headway 5e Language Portfolio (CEFR): ushbu bo‘lim ko‘nikmalarini 1 (Qiyin) — 4 (Bemalol) oralig‘ida baholang (+5 XP).
                </p>
                {topicPortfolio.map((item) => {
                  const rating = portfolioRatings[item.id] ?? 0;
                  return (
                    <div
                      key={item.id}
                      className="rounded-2xl border border-slate-200 bg-slate-50 p-3 dark:border-slate-800 dark:bg-slate-800/50"
                    >
                      <div className="flex items-center justify-between gap-2">
                        <span className="rounded bg-indigo-500/15 px-1.5 py-0.5 text-[10px] font-bold text-indigo-500">
                          {item.cefr} • {item.skillUz}
                        </span>
                        <div className="flex items-center gap-1">
                          {[1, 2, 3, 4].map((val) => (
                            <button
                              key={val}
                              type="button"
                              onClick={() => ratePortfolioItem(item.id, val)}
                              className={`h-7 w-7 rounded-lg text-[11px] font-extrabold transition ${
                                rating === val
                                  ? val >= 3
                                    ? 'bg-emerald-500 text-slate-950'
                                    : 'bg-amber-400 text-slate-950'
                                  : 'border border-slate-200 bg-white text-slate-500 dark:border-slate-700 dark:bg-slate-900'
                              }`}
                            >
                              {val}
                            </button>
                          ))}
                        </div>
                      </div>
                      <p className="mt-1.5 text-xs font-bold text-slate-900 dark:text-white">
                        {item.statementEn}
                      </p>
                      <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                        🇺🇿 {item.statementUz}
                      </p>
                    </div>
                  );
                })}
              </div>
            ) : (
              <div className="mt-5 space-y-3">
                <p className="text-xs text-slate-500 dark:text-slate-400">
                  Ushbu mavzu bo‘yicha shaxsiy qaydlar, yangi iboralar va
                  savollaringizni yozib boring — barchasi brauzerda avtomatik
                  saqlanadi.
                </p>
                <textarea
                  value={noteDraft}
                  onChange={(e) => {
                    setNoteDraft(e.target.value);
                    saveTopicNote(topic.id, e.target.value);
                  }}
                  rows={10}
                  placeholder="Masalan: 'to be' fe'lida I -> am, you -> are..."
                  className="w-full resize-y rounded-2xl border border-slate-200 bg-slate-50 p-4 text-sm leading-relaxed outline-none transition focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 dark:border-slate-700 dark:bg-slate-800/60"
                />
                <p className="text-right text-[11px] font-semibold text-emerald-500">
                  Avtomatik saqlanmoqda ✓
                </p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
