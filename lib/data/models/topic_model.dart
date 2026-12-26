/// Represents a single topic in the 25-day, 74-topic Headway curriculum.
class TopicModel {
  const TopicModel({
    required this.id,
    required this.day,
    required this.book,
    required this.unit,
    required this.titleUz,
    required this.videoIds,
    required this.grammarSummaryUz,
    required this.formulas,
    required this.examples,
  });

  final int id; // 1..74
  final int day; // 1..25
  final int book; // 1..6
  final int unit; // 1..14
  final String titleUz;
  final List<String> videoIds;
  final String grammarSummaryUz;
  final List<String> formulas;
  final List<TopicExample> examples;

  String get unitTag => '$book-kitob, U$unit';
}

/// Example sentence pair for a topic's grammar cheat-sheet.
class TopicExample {
  const TopicExample({required this.en, required this.uz});

  final String en;
  final String uz;
}
