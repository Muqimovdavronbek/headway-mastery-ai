import 'package:flutter_test/flutter_test.dart';
import 'package:headway_mastery_ai/core/utils/sentence_validator.dart';

void main() {
  group('SentenceValidator', () {
    test('validates exact word order ignoring case and punctuation', () {
      final result = SentenceValidator.validate(
        selectedTiles: ['i', 'study', 'english', 'every', 'morning'],
        expectedSentence: 'I study English every morning.',
      );

      expect(result.isCorrect, isTrue);
      expect(result.matchedPrefixCount, equals(5));
      expect(result.feedbackUz, contains("to'g'ri"));
    });

    test('supports accepted alternative sentence phrasings', () {
      final result = SentenceValidator.validate(
        selectedTiles: ['Every', 'morning', 'I', 'study', 'English'],
        expectedSentence: 'I study English every morning',
        acceptedAlternatives: ['Every morning I study English'],
      );

      expect(result.isCorrect, isTrue);
    });

    test('reports wrong order and accurate matched prefix count', () {
      final result = SentenceValidator.validate(
        selectedTiles: ['I', 'study', 'morning', 'every', 'English'],
        expectedSentence: 'I study English every morning',
      );

      expect(result.isCorrect, isFalse);
      expect(result.matchedPrefixCount, equals(2));
      expect(result.feedbackUz, contains('Dastlabki 2 ta'));
    });

    test('detects incomplete sentence tile count', () {
      final result = SentenceValidator.validate(
        selectedTiles: ['I', 'study'],
        expectedSentence: 'I study English every morning',
      );

      expect(result.isCorrect, isFalse);
      expect(result.feedbackUz, contains("So'zlar soni mos kelmadi"));
    });
  });
}
