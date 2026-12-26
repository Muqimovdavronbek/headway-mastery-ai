/// Pure implementation of the SuperMemo-2 (SM-2) spaced repetition algorithm.
class Sm2Result {
  const Sm2Result({
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    required this.nextReviewDate,
  });

  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final DateTime nextReviewDate;
}

class Sm2Engine {
  Sm2Engine._();

  static const double minEaseFactor = 1.3;
  static const double defaultEaseFactor = 2.5;

  /// Evaluates a review given current SM-2 state and quality rating (0..5).
  ///
  /// - quality < 3: resets repetitions to 0 and interval to 1 day.
  /// - quality >= 3: advances repetition count and computes next interval.
  static Sm2Result review({
    required int quality,
    required int repetitions,
    required int intervalDays,
    required double easeFactor,
    DateTime? now,
  }) {
    final clampedQuality = quality.clamp(0, 5);
    final referenceTime = now ?? DateTime.now();

    int nextReps;
    int nextInterval;
    double nextEf = easeFactor;

    if (clampedQuality < 3) {
      nextReps = 0;
      nextInterval = 1;
    } else {
      if (repetitions == 0) {
        nextInterval = 1;
      } else if (repetitions == 1) {
        nextInterval = 6;
      } else {
        nextInterval = (intervalDays * easeFactor).round().clamp(1, 3650);
      }
      nextReps = repetitions + 1;
    }

    // Standard SM-2 ease factor update formula.
    nextEf = easeFactor +
        (0.1 - (5 - clampedQuality) * (0.08 + (5 - clampedQuality) * 0.02));
    if (nextEf < minEaseFactor) {
      nextEf = minEaseFactor;
    }
    // Round to 2 decimals for clean persistence.
    nextEf = double.parse(nextEf.toStringAsFixed(2));

    final nextReviewDate = referenceTime.add(Duration(days: nextInterval));

    return Sm2Result(
      repetitions: nextReps,
      intervalDays: nextInterval,
      easeFactor: nextEf,
      nextReviewDate: nextReviewDate,
    );
  }

  /// Derives Uzbek mastery label from SM-2 repetitions and interval.
  static String masteryLabelUz({
    required int repetitions,
    required int intervalDays,
  }) {
    if (repetitions == 0) return 'Yangi';
    if (repetitions <= 2 || intervalDays < 6) return "O'rganilmoqda";
    if (repetitions <= 4 || intervalDays < 21) return 'Mustahkam';
    return 'Yodlangan';
  }
}
