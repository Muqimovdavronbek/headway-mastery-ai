import React, { useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ArrowLeft, RotateCw, Trophy, Volume2 } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { voiceService } from '../../services/voiceService';
import { isVocabDue } from '../../utils/sm2';

export const FlashcardsGamePage: React.FC = () => {
  const [params] = useSearchParams();
  const bookParam = params.get('book') ? Number(params.get('book')) : undefined;
  const topicParam = params.get('topic') ? Number(params.get('topic')) : undefined;

  const { progress, vocab, reviewVocabCard, markPracticeCleared } = useApp();

  const deck = useMemo(() => {
    const base =
      bookParam && bookParam > 0
        ? vocab.filter((c) => c.book === bookParam)
        : vocab;
    const dueFirst = [...base].sort((a, b) => {
      const aDue = isVocabDue(a.nextReviewAt) ? 0 : 1;
      const bDue = isVocabDue(b.nextReviewAt) ? 0 : 1;
      return aDue - bDue;
    });
    return dueFirst.slice(0, 15);
  }, [bookParam]); // stable deck for the session

  const [index, setIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [knownCount, setKnownCount] = useState(0);
  const [finished, setFinished] = useState(false);

  const card = deck[index];

  const handleRate = (quality: number) => {
    if (!card) return;
    reviewVocabCard(card.id, quality);
    if (quality >= 3) setKnownCount((k) => k + 1);

    if (index + 1 >= deck.length) {
      setFinished(true);
      if (topicParam) {
        markPracticeCleared({
          topicId: topicParam,
          vocab: true,
          xpReward: 30,
        });
      }
    } else {
      setIndex((i) => i + 1);
      setFlipped(false);
    }
  };

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (finished || !card) return;
      if (e.code === 'Space') {
        e.preventDefault();
        setFlipped((f) => !f);
      } else if (flipped) {
        if (e.key === '1') handleRate(1);
        if (e.key === '2') handleRate(3);
        if (e.key === '3') handleRate(4);
        if (e.key === '4') handleRate(5);
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [flipped, finished, card, index]);

  if (finished || !card) {
    return (
      <div className="mx-auto max-w-xl rounded-3xl border border-emerald-500/30 bg-white p-8 text-center shadow-lg dark:bg-slate-900">
        <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-3xl bg-emerald-500/15 text-emerald-500">
          <Trophy className="h-9 w-9" />
        </div>
        <h1 className="mt-4 text-2xl font-extrabold">
          SM-2 Kartochkalar yakunlandi!
        </h1>
        <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
          <strong>{deck.length}</strong> ta kartochkadan{' '}
          <strong className="text-emerald-500">{knownCount}</strong> tasi
          muvaffaqiyatli mustahkamlandi!
        </p>
        <div className="mt-6 flex justify-center gap-3">
          <button
            type="button"
            onClick={() => {
              setIndex(0);
              setFlipped(false);
              setKnownCount(0);
              setFinished(false);
            }}
            className="rounded-2xl bg-emerald-500 px-5 py-3 text-xs font-extrabold text-slate-950"
          >
            Yana mashq qilish
          </button>
          <Link
            to={topicParam ? `/classroom/${topicParam}` : '/games'}
            className="rounded-2xl border border-slate-200 px-5 py-3 text-xs font-extrabold dark:border-slate-700"
          >
            Orqaga
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-xl space-y-6">
      <div className="flex items-center justify-between gap-3">
        <Link
          to={topicParam ? `/classroom/${topicParam}` : '/games'}
          className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold dark:border-slate-800 dark:bg-slate-900"
        >
          <ArrowLeft className="h-4 w-4" /> Orqaga
        </Link>
        <span className="text-xs font-extrabold text-slate-500">
          {index + 1} / {deck.length} kartochka
        </span>
      </div>

      {/* 3D Flip Card */}
      <div className="perspective-1000">
        <div
          role="button"
          tabIndex={0}
          onClick={() => setFlipped((f) => !f)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') setFlipped((f) => !f);
          }}
          className={`preserve-3d relative min-h-80 w-full cursor-pointer transition-transform duration-500 ${
            flipped ? 'rotate-y-180' : ''
          }`}
        >
          {/* Front */}
          <div className="backface-hidden absolute inset-0 flex flex-col items-center justify-between rounded-3xl border border-slate-200 bg-white p-7 text-center shadow-xl dark:border-slate-800 dark:bg-slate-900">
            <div className="flex w-full items-center justify-between">
              <span className="rounded-xl bg-emerald-500/15 px-3 py-1 text-xs font-extrabold text-emerald-500">
                {card.book}-kitob • {card.partOfSpeech}
              </span>
              <div className="flex items-center gap-1.5">
                <button
                  type="button"
                  onClick={(e) => {
                    e.stopPropagation();
                    voiceService.speak(card.word, progress.ttsAccent);
                  }}
                  className="flex h-10 w-10 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-500 hover:bg-emerald-500 hover:text-slate-950"
                >
                  <Volume2 className="h-5 w-5" />
                </button>
                <button
                  type="button"
                  title="Sekin talaffuz"
                  onClick={(e) => {
                    e.stopPropagation();
                    voiceService.speak(card.word, {
                      accent: progress.ttsAccent,
                      slow: true,
                    });
                  }}
                  className="flex h-10 w-10 items-center justify-center rounded-xl bg-sky-500/15 text-sm hover:bg-sky-500 hover:text-slate-950"
                >
                  🐢
                </button>
              </div>
            </div>

            <div>
              <h1 className="text-3xl font-extrabold tracking-tight sm:text-4xl">
                {card.word}
              </h1>
              {card.phonetic && (
                <p className="mt-2 text-sm font-medium text-slate-400">
                  {card.phonetic}
                </p>
              )}
            </div>

            <p className="inline-flex items-center gap-1.5 text-xs font-bold text-slate-400">
              <RotateCw className="h-3.5 w-3.5" />
              Tarjimani ko‘rish uchun bosing (yoki Space)
            </p>
          </div>

          {/* Back */}
          <div className="backface-hidden rotate-y-180 absolute inset-0 flex flex-col items-center justify-between rounded-3xl border border-emerald-500/40 bg-gradient-to-br from-slate-900 to-emerald-950/90 p-7 text-center text-white shadow-xl">
            <div className="flex w-full items-center justify-between">
              <span className="rounded-xl bg-white/10 px-3 py-1 text-xs font-bold text-emerald-300">
                {card.word}
              </span>
              <button
                type="button"
                onClick={(e) => {
                  e.stopPropagation();
                  voiceService.speak(card.exampleEn || card.word, progress.ttsAccent);
                }}
                className="flex h-10 w-10 items-center justify-center rounded-xl bg-white/10 text-emerald-300 hover:bg-emerald-500 hover:text-slate-950"
              >
                <Volume2 className="h-5 w-5" />
              </button>
            </div>

            <div className="space-y-3">
              <h2 className="text-2xl font-extrabold text-emerald-400 sm:text-3xl">
                {card.translationUz}
              </h2>
              {card.exampleEn && (
                <div className="rounded-2xl bg-white/10 p-3.5 text-xs">
                  <p className="font-bold text-white">“{card.exampleEn}”</p>
                  <p className="mt-1 text-slate-300">{card.exampleUz}</p>
                </div>
              )}
            </div>

            <p className="text-[11px] font-semibold text-slate-300">
              SM-2 baholash (1–4 tugmalari bilan ham ishlaydi)
            </p>
          </div>
        </div>
      </div>

      {/* SM-2 Rating Buttons */}
      <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-4">
        {[
          { q: 1, label: 'Unutdim (1)', cls: 'border-rose-500/40 bg-rose-500/15 text-rose-500 hover:bg-rose-500 hover:text-white' },
          { q: 3, label: 'Qiyin (2)', cls: 'border-amber-500/40 bg-amber-500/15 text-amber-500 hover:bg-amber-500 hover:text-slate-950' },
          { q: 4, label: 'Yaxshi (3)', cls: 'border-indigo-500/40 bg-indigo-500/15 text-indigo-400 hover:bg-indigo-500 hover:text-white' },
          { q: 5, label: 'Oson (4)', cls: 'border-emerald-500/40 bg-emerald-500/15 text-emerald-500 hover:bg-emerald-500 hover:text-slate-950' },
        ].map((btn) => (
          <button
            key={btn.q}
            type="button"
            onClick={() => handleRate(btn.q)}
            className={`rounded-2xl border py-3 text-xs font-extrabold transition ${btn.cls}`}
          >
            {btn.label}
          </button>
        ))}
      </div>
    </div>
  );
};
