import 'package:flutter_test/flutter_test.dart';
import 'package:headway_mastery_ai/core/utils/sm2_engine.dart';

void main() {
  group('Sm2Engine', () {
    final fixedNow = DateTime(2026, 12, 26, 10, 0);

    test('advances intervals correctly for successive high-quality reviews', () {
      // First review (repetitions 0 -> 1, interval 1 day)
      final first = Sm2Engine.review(
        quality: 5,
        repetitions: 0,
        intervalDays: 0,
        easeFactor: Sm2Engine.defaultEaseFactor,
        now: fixedNow,
      );
      expect(first.repetitions, equals(1));
      expect(first.intervalDays, equals(1));
      expect(first.easeFactor, equals(2.6));
      expect(first.nextReviewDate, equals(fixedNow.add(const Duration(days: 1))));

      // Second review (repetitions 1 -> 2, interval 6 days)
      final second = Sm2Engine.review(
        quality: 5,
        repetitions: first.repetitions,
        intervalDays: first.intervalDays,
        easeFactor: first.easeFactor,
        now: fixedNow,
      );
      expect(second.repetitions, equals(2));
      expect(second.intervalDays, equals(6));
      expect(second.easeFactor, equals(2.7));

      // Third review (repetitions 2 -> 3, interval = round(6 * 2.7) = 16 days)
      final third = Sm2Engine.review(
        quality: 4,
        repetitions: second.repetitions,
        intervalDays: second.intervalDays,
        easeFactor: second.easeFactor,
        now: fixedNow,
      );
      expect(third.repetitions, equals(3));
      expect(third.intervalDays, equals(16));
      expect(third.easeFactor, equals(2.7));
    });

    test('resets repetitions and interval when quality < 3', () {
      final result = Sm2Engine.review(
        quality: 1,
        repetitions: 4,
        intervalDays: 20,
        easeFactor: 2.5,
        now: fixedNow,
      );
      expect(result.repetitions, equals(0));
      expect(result.intervalDays, equals(1));
      expect(result.easeFactor, lessThan(2.5));
      expect(result.easeFactor, greaterThanOrEqualTo(Sm2Engine.minEaseFactor));
    });

    test('never lowers ease factor below 1.3', () {
      final result = Sm2Engine.review(
        quality: 0,
        repetitions: 0,
        intervalDays: 0,
        easeFactor: 1.3,
        now: fixedNow,
      );
      expect(result.easeFactor, equals(Sm2Engine.minEaseFactor));
    });

    test('computes correct Uzbek mastery labels', () {
      expect(
        Sm2Engine.masteryLabelUz(repetitions: 0, intervalDays: 0),
        equals('Yangi'),
      );
      expect(
        Sm2Engine.masteryLabelUz(repetitions: 1, intervalDays: 1),
        equals("O'rganilmoqda"),
      );
      expect(
        Sm2Engine.masteryLabelUz(repetitions: 3, intervalDays: 15),
        equals('Mustahkam'),
      );
      expect(
        Sm2Engine.masteryLabelUz(repetitions: 5, intervalDays: 30),
        equals('Yodlangan'),
      );
    });
  });
}
