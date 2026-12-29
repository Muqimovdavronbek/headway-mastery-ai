/// A key vocabulary highlight inside a Headway 5th Edition reading passage.
class ReadingKeyWord {
  const ReadingKeyWord({required this.en, required this.uz});

  final String en;
  final String uz;
}

/// Multiple-choice comprehension question attached to a reading passage.
class ReadingQuestion {
  const ReadingQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanationUz,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanationUz;
}

/// Official Headway 5th Edition Reading Passage with Dyslexic-friendly text
/// and interactive comprehension quiz.
class ReadingPassage {
  const ReadingPassage({
    required this.id,
    required this.book,
    required this.unit,
    required this.topicId,
    required this.pageRef,
    required this.titleEn,
    required this.titleUz,
    required this.categoryUz,
    required this.textEn,
    required this.summaryUz,
    required this.keyWords,
    required this.questions,
  });

  final String id;
  final int book;
  final int unit;
  final int topicId;
  final String pageRef;
  final String titleEn;
  final String titleUz;
  final String categoryUz;
  final String textEn;
  final String summaryUz;
  final List<ReadingKeyWord> keyWords;
  final List<ReadingQuestion> questions;
}
