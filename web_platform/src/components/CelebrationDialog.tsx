import React from 'react';
import { Flame, Sparkles, Trophy, Zap } from 'lucide-react';
import { NativeDialog } from './NativeDialog';

interface CelebrationDialogProps {
  day: number | null;
  streakDays: number;
  totalXp: number;
  onClose: () => void;
}

export const CelebrationDialog: React.FC<CelebrationDialogProps> = ({
  day,
  streakDays,
  totalXp,
  onClose,
}) => {
  return (
    <NativeDialog
      open={day !== null}
      onClose={onClose}
      title={`Tabriklaymiz! ${day ?? 1}-kun missiyasi bajarildi!`}
      subtitle="Siz bugungi barcha 3 ta mavzuni muvaffaqiyatli yakunladingiz"
      maxWidthClass="w-[min(92vw,30rem)]"
    >
      <div className="flex flex-col items-center text-center">
        <div className="relative mb-4 flex h-20 w-20 items-center justify-center rounded-3xl bg-gradient-to-br from-emerald-400 to-teal-600 text-slate-950 shadow-lg shadow-emerald-500/30">
          <Trophy className="h-10 w-10" />
          <Sparkles className="absolute -right-2 -top-2 h-6 w-6 text-amber-400" />
        </div>

        <p className="text-sm leading-relaxed text-slate-600 dark:text-slate-300">
          Barakalla! Bugungi barcha darslarni tugatdingiz. Kunlik missiya bonusi
          sifatida <strong className="text-emerald-500">+100 XP</strong>{' '}
          qo‘shildi va bugungi qo‘shimcha eslatmalar avtomatik to‘xtatildi!
        </p>

        <div className="mt-5 grid w-full grid-cols-2 gap-3">
          <div className="rounded-2xl border border-amber-500/30 bg-amber-500/10 p-3">
            <div className="flex items-center justify-center gap-1.5 text-amber-500">
              <Flame className="h-5 w-5" />
              <span className="text-xl font-extrabold">{streakDays}</span>
            </div>
            <p className="mt-0.5 text-xs font-semibold text-slate-500 dark:text-slate-400">
              Kun Streak
            </p>
          </div>
          <div className="rounded-2xl border border-indigo-500/30 bg-indigo-500/10 p-3">
            <div className="flex items-center justify-center gap-1.5 text-indigo-400">
              <Zap className="h-5 w-5" />
              <span className="text-xl font-extrabold">{totalXp}</span>
            </div>
            <p className="mt-0.5 text-xs font-semibold text-slate-500 dark:text-slate-400">
              Jami XP
            </p>
          </div>
        </div>

        <button
          type="button"
          autoFocus
          onClick={onClose}
          className="mt-6 w-full rounded-2xl bg-emerald-500 px-5 py-3.5 text-sm font-extrabold text-slate-950 shadow-lg shadow-emerald-500/20 transition hover:bg-emerald-400"
        >
          Davom etish 🚀
        </button>
      </div>
    </NativeDialog>
  );
};
