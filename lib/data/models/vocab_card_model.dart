import '../../core/utils/sm2_engine.dart';

/// Vocabulary card tracked by SM-2 Spaced Repetition.
class VocabCardModel {
  const VocabCardModel({
    required this.id,
    required this.word,
    required this.translationUz,
    required this.exampleEn,
    required this.exampleUz,
    required this.book,
    required this.topicId,
    this.partOfSpeech = 'so‘z',
    this.phonetic = '',
    this.isCustom = false,
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = Sm2Engine.defaultEaseFactor,
    this.nextReviewAt,
    this.timesCorrect = 0,
    this.timesWrong = 0,
  });

  final String id;
  final String word;
  final String translationUz;
  final String exampleEn;
  final String exampleUz;
  final int book;
  final int topicId;
  final String partOfSpeech;
  final String phonetic;
  final bool isCustom;
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final DateTime? nextReviewAt;
  final int timesCorrect;
  final int timesWrong;

  String get masteryLabelUz => Sm2Engine.masteryLabelUz(
        repetitions: repetitions,
        intervalDays: intervalDays,
      );

  bool get isDue {
    if (nextReviewAt == null) return true;
    return !DateTime.now().isBefore(nextReviewAt!);
  }

  VocabCardModel copyWith({
    String? id,
    String? word,
    String? translationUz,
    String? exampleEn,
    String? exampleUz,
    int? book,
    int? topicId,
    String? partOfSpeech,
    String? phonetic,
    bool? isCustom,
    int? repetitions,
    int? intervalDays,
    double? easeFactor,
    DateTime? nextReviewAt,
    int? timesCorrect,
    int? timesWrong,
  }) {
    return VocabCardModel(
      id: id ?? this.id,
      word: word ?? this.word,
      translationUz: translationUz ?? this.translationUz,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleUz: exampleUz ?? this.exampleUz,
      book: book ?? this.book,
      topicId: topicId ?? this.topicId,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      phonetic: phonetic ?? this.phonetic,
      isCustom: isCustom ?? this.isCustom,
      repetitions: repetitions ?? this.repetitions,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      timesWrong: timesWrong ?? this.timesWrong,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'word': word,
        'translationUz': translationUz,
        'exampleEn': exampleEn,
        'exampleUz': exampleUz,
        'book': book,
        'topicId': topicId,
        'partOfSpeech': partOfSpeech,
        'phonetic': phonetic,
        'isCustom': isCustom,
        'repetitions': repetitions,
        'intervalDays': intervalDays,
        'easeFactor': easeFactor,
        'nextReviewAt': nextReviewAt?.toIso8601String(),
        'timesCorrect': timesCorrect,
        'timesWrong': timesWrong,
      };

  factory VocabCardModel.fromJson(Map<String, dynamic> json) {
    return VocabCardModel(
      id: json['id'] as String,
      word: json['word'] as String,
      translationUz: json['translationUz'] as String,
      exampleEn: json['exampleEn'] as String? ?? '',
      exampleUz: json['exampleUz'] as String? ?? '',
      book: (json['book'] as num?)?.toInt() ?? 1,
      topicId: (json['topicId'] as num?)?.toInt() ?? 1,
      partOfSpeech: json['partOfSpeech'] as String? ?? "so'z",
      phonetic: json['phonetic'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? false,
      repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
      intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 0,
      easeFactor:
          (json['easeFactor'] as num?)?.toDouble() ?? Sm2Engine.defaultEaseFactor,
      nextReviewAt: json['nextReviewAt'] != null
          ? DateTime.tryParse(json['nextReviewAt'] as String)
          : null,
      timesCorrect: (json['timesCorrect'] as num?)?.toInt() ?? 0,
      timesWrong: (json['timesWrong'] as num?)?.toInt() ?? 0,
    );
  }
}
