import React, { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ArrowLeft, Clock, Flame, Trophy } from 'lucide-react';
import { useApp } from '../../context/AppContext';
import { voiceService } from '../../services/voiceService';

interface Tile {
  uid: string;
  pairId: string;
  text: string;
  lang: 'en' | 'uz';
}

function shuffle<T>(arr: T[]): T[] {
  const copy = [...arr];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

export const MatchPairsGamePage: React.FC = () => {
  const [params] = useSearchParams();
  const bookParam = params.get('book') ? Number(params.get('book')) : 0;
  const { progress, vocab, addXp } = useApp();

  const buildRound = () => {
    const pool = bookParam > 0 ? vocab.filter((c) => c.book === bookParam) : vocab;
    const picked = shuffle(pool).slice(0, 6);
    const tiles: Tile[] = [];
    for (const c of picked) {
      tiles.push({ uid: `en_${c.id}`, pairId: c.id, text: c.word, lang: 'en' });
      tiles.push({
        uid: `uz_${c.id}`,
        pairId: c.id,
        text: c.translationUz,
        lang: 'uz',
      });
    }
    return shuffle(tiles);
  };

  const [tiles, setTiles] = useState<Tile[]>(buildRound);
  const [selected, setSelected] = useState<Tile | null>(null);
  const [matchedIds, setMatchedIds] = useState<Set<string>>(new Set());
  const [wrongPair, setWrongPair] = useState<string[]>([]);
  const [combo, setCombo] = useState(0);
  const [xpEarned, setXpEarned] = useState(0);
  const [seconds, setSeconds] = useState(0);

  const isDone = matchedIds.size === tiles.length / 2 && tiles.length > 0;

  useEffect(() => {
    if (isDone) return;
    const timer = setInterval(() => setSeconds((s) => s + 1), 1000);
    return () => clearInterval(timer);
  }, [isDone]);

  const handleTap = (tile: Tile) => {
    if (matchedIds.has(tile.pairId) || wrongPair.length > 0) return;
    if (tile.lang === 'en') {
      voiceService.speak(tile.text, progress.ttsAccent);
    }

    if (!selected) {
      setSelected(tile);
      return;
    }
    if (selected.uid === tile.uid) {
      setSelected(null);
      return;
    }

    if (selected.pairId === tile.pairId && selected.lang !== tile.lang) {
      const nextCombo = combo + 1;
      const gain = 10 + nextCombo * 2;
      setCombo(nextCombo);
      setXpEarned((x) => x + gain);
      addXp(gain);
      setMatchedIds((prev) => new Set([...prev, tile.pairId]));
      setSelected(null);
    } else {
      setCombo(0);
      setWrongPair([selected.uid, tile.uid]);
      setSelected(null);
      setTimeout(() => setWrongPair([]), 550);
    }
  };

  const handleRestart = () => {
    setTiles(buildRound());
    setSelected(null);
    setMatchedIds(new Set());
    setWrongPair([]);
    setCombo(0);
    setXpEarned(0);
    setSeconds(0);
  };

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <Link
          to="/games"
          className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-2 text-xs font-bold dark:border-slate-800 dark:bg-slate-900"
        >
          <ArrowLeft className="h-4 w-4" /> O‘yinlar
        </Link>

        <div className="flex items-center gap-3">
          <span className="inline-flex items-center gap-1.5 rounded-xl bg-sky-500/15 px-3 py-1.5 text-xs font-extrabold text-sky-500">
            <Clock className="h-4 w-4" /> {seconds}s
          </span>
          <span className="inline-flex items-center gap-1.5 rounded-xl bg-amber-500/15 px-3 py-1.5 text-xs font-extrabold text-amber-500">
            <Flame className="h-4 w-4" /> Combo x{combo}
          </span>
        </div>
      </div>

      {isDone ? (
        <div className="rounded-3xl border border-sky-500/35 bg-white p-8 text-center shadow-lg dark:bg-slate-900">
          <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-3xl bg-sky-500/15 text-sky-500">
            <Trophy className="h-9 w-9" />
          </div>
          <h1 className="mt-4 text-2xl font-extrabold">
            Barcha 6 juftlik topildi!
          </h1>
          <p className="mt-2 text-sm text-slate-500 dark:text-slate-400">
            Vaqt: <strong>{seconds} soniya</strong> • Yig‘ilgan:{' '}
            <strong className="text-emerald-500">+{xpEarned} XP</strong>
          </p>
          <div className="mt-6 flex justify-center gap-3">
            <button
              type="button"
              onClick={handleRestart}
              className="rounded-2xl bg-sky-500 px-6 py-3 text-xs font-extrabold text-slate-950"
            >
              Yangi raund
            </button>
            <Link
              to="/games"
              className="rounded-2xl border border-slate-200 px-5 py-3 text-xs font-extrabold dark:border-slate-700"
            >
              O‘yinlar
            </Link>
          </div>
        </div>
      ) : (
        <>
          <div className="text-center">
            <h1 className="text-xl font-extrabold">Juftini Top (6 juftlik)</h1>
            <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
              Inglizcha so‘z va uning o‘zbekcha tarjimasini ketma-ket tanlang
            </p>
          </div>

          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
            {tiles.map((tile) => {
              const matched = matchedIds.has(tile.pairId);
              const isSelected = selected?.uid === tile.uid;
              const isWrong = wrongPair.includes(tile.uid);

              return (
                <button
                  key={tile.uid}
                  type="button"
                  disabled={matched}
                  onClick={() => handleTap(tile)}
                  className={`min-h-24 rounded-2xl border p-4 text-center text-sm font-extrabold transition ${
                    matched
                      ? 'scale-95 border-emerald-500/30 bg-emerald-500/10 text-emerald-500 opacity-45'
                      : isWrong
                        ? 'border-rose-500 bg-rose-500/20 text-rose-500'
                        : isSelected
                          ? 'border-sky-500 bg-sky-500 text-slate-950 shadow-md'
                          : 'border-slate-200 bg-white hover:-translate-y-0.5 hover:border-sky-400 dark:border-slate-800 dark:bg-slate-900'
                  }`}
                >
                  <span className="mb-1 block text-[10px] font-bold uppercase tracking-wider opacity-60">
                    {tile.lang === 'en' ? 'English' : 'O‘zbekcha'}
                  </span>
                  {tile.text}
                </button>
              );
            })}
          </div>
        </>
      )}
    </div>
  );
};
