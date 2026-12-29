import 'package:flutter_test/flutter_test.dart';
import 'package:headway_mastery_ai/data/curriculum_seed.dart';
import 'package:headway_mastery_ai/data/exercises_seed.dart';
import 'package:headway_mastery_ai/data/library_resources_seed.dart';
import 'package:headway_mastery_ai/data/media_catalog_seed.dart';
import 'package:headway_mastery_ai/data/playlists_seed.dart';
import 'package:headway_mastery_ai/data/portfolio_seed.dart';
import 'package:headway_mastery_ai/data/reading_seed.dart';
import 'package:headway_mastery_ai/data/vocab_seed.dart';
import 'package:headway_mastery_ai/data/wordlist_seed.dart';

void main() {
  group('Curriculum Integrity (25 Days / 74 Topics)', () {
    test('contains exactly 74 topics across exactly 25 days', () {
      expect(CurriculumSeed.topics.length, equals(74));

      final uniqueDays = CurriculumSeed.topics.map((t) => t.day).toSet();
      expect(uniqueDays.length, equals(25));
      for (int day = 1; day <= 25; day++) {
        expect(uniqueDays.contains(day), isTrue, reason: 'Missing Day $day');
      }
    });

    test('has sequential topic IDs 1..74 and correct daily counts', () {
      for (int i = 0; i < CurriculumSeed.topics.length; i++) {
        expect(CurriculumSeed.topics[i].id, equals(i + 1));
      }

      for (int day = 1; day <= 25; day++) {
        final dayTopics = CurriculumSeed.byDay(day);
        final expectedCount = (day == 9) ? 2 : 3;
        expect(
          dayTopics.length,
          equals(expectedCount),
          reason: 'Day $day should have $expectedCount topics',
        );
      }
    });

    test('every topic has non-empty YouTube IDs, summary, formulas, and examples', () {
      for (final topic in CurriculumSeed.topics) {
        expect(topic.book, inInclusiveRange(1, 6));
        expect(topic.titleUz.trim(), isNotEmpty);
        expect(topic.videoIds, isNotEmpty, reason: 'Topic ${topic.id} missing videos');
        for (final vid in topic.videoIds) {
          expect(vid.trim().length, greaterThanOrEqualTo(8));
        }
        expect(topic.grammarSummaryUz.trim(), isNotEmpty);
        expect(topic.formulas, isNotEmpty);
        expect(topic.examples, isNotEmpty);
      }
    });

    test('verifies key milestone YouTube IDs match curriculum specification', () {
      expect(
        CurriculumSeed.byId(1).videoIds,
        equals(['XrubUxqWjF8', 'n-uTwzzVnsg', '9MBizZIpoR0', 'BzAVs2BWZKw']),
      );
      expect(
        CurriculumSeed.byId(26).videoIds,
        equals(['qteyWMVWkuQ', 'Wm-nn9KxcM0']),
      );
      expect(
        CurriculumSeed.byId(45).videoIds,
        equals(['v5T8FzPg_G8']),
      );
      expect(
        CurriculumSeed.byId(74).videoIds,
        equals(['JvPmwo2Liq8', '1B3g4TULsXQ']),
      );
    });

    test('seeds rich vocabulary, exercises, and playlists across all 6 books', () {
      final deck = VocabSeed.buildInitialDeck();
      expect(deck.length, greaterThanOrEqualTo(120));
      for (int book = 1; book <= 6; book++) {
        final count = deck.where((c) => c.book == book).length;
        expect(count, greaterThanOrEqualTo(15), reason: 'Book $book needs >= 15 words');
      }

      expect(ExercisesSeed.allSentences.length, greaterThanOrEqualTo(140));
      expect(ExercisesSeed.allGrammarDrills.length, greaterThanOrEqualTo(200));
      expect(PlaylistsSeed.all.length, equals(15));
    });

    test('includes complete Headway 5e readings, wordlist, portfolio, and library', () {
      expect(ReadingSeed.all.length, equals(33));
      expect(ReadingSeed.forBook(1).length, equals(21));
      expect(ReadingSeed.forBook(2).length, equals(12));
      for (final r in ReadingSeed.all) {
        expect(r.textEn.trim(), isNotEmpty);
        expect(r.questions.length, equals(3));
      }

      expect(WordlistSeed.all.length, greaterThanOrEqualTo(950));
      expect(PortfolioSeed.all.length, equals(311));
      expect(LibraryResourcesSeed.all.length, equals(12));
      for (final res in LibraryResourcesSeed.all) {
        expect(res.url, startsWith('https://drive.google.com/'));
      }

      // Verify all 405 extracted offline Headway 5e media files
      expect(MediaCatalogSeed.all.length, equals(405));
      expect(MediaCatalogSeed.books.length, equals(7));
      expect(MediaCatalogSeed.readingPdfs.length, equals(21));
      expect(MediaCatalogSeed.videos.length, equals(28));
      expect(MediaCatalogSeed.audios.length, equals(349));
    });
  });
}
