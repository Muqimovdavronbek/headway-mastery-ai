export interface Sm2Result {
  repetitions: number;
  intervalDays: number;
  easeFactor: number;
  nextReviewDate: Date;
}

export const SM2_MIN_EASE_FACTOR = 1.3;
export const SM2_DEFAULT_EASE_FACTOR = 2.5;

export function reviewSm2({
  quality,
  repetitions,
  intervalDays,
  easeFactor,
  now = new Date(),
}: {
  quality: number;
  repetitions: number;
  intervalDays: number;
  easeFactor: number;
  now?: Date;
}): Sm2Result {
  const clampedQuality = Math.max(0, Math.min(5, Math.round(quality)));
  let nextReps: number;
  let nextInterval: number;

  if (clampedQuality < 3) {
    nextReps = 0;
    nextInterval = 1;
  } else {
    if (repetitions === 0) {
      nextInterval = 1;
    } else if (repetitions === 1) {
      nextInterval = 6;
    } else {
      nextInterval = Math.max(1, Math.min(3650, Math.round(intervalDays * easeFactor)));
    }
    nextReps = repetitions + 1;
  }

  let nextEf =
    easeFactor + (0.1 - (5 - clampedQuality) * (0.08 + (5 - clampedQuality) * 0.02));
  if (nextEf < SM2_MIN_EASE_FACTOR) {
    nextEf = SM2_MIN_EASE_FACTOR;
  }
  nextEf = Number(nextEf.toFixed(2));

  const nextReviewDate = new Date(now.getTime() + nextInterval * 24 * 60 * 60 * 1000);

  return {
    repetitions: nextReps,
    intervalDays: nextInterval,
    easeFactor: nextEf,
    nextReviewDate,
  };
}

export function masteryLabelUz(repetitions: number, intervalDays: number): string {
  if (repetitions === 0) return 'Yangi';
  if (repetitions <= 2 || intervalDays < 6) return "O'rganilmoqda";
  if (repetitions <= 4 || intervalDays < 21) return 'Mustahkam';
  return 'Yodlangan';
}

export function isVocabDue(nextReviewAt: string | null, now = new Date()): boolean {
  if (!nextReviewAt) return true;
  const parsed = new Date(nextReviewAt);
  if (Number.isNaN(parsed.getTime())) return true;
  return now.getTime() >= parsed.getTime();
}
