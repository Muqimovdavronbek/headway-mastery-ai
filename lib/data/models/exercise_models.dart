/// Interactive sentence-building puzzle.
class SentenceExercise {
  const SentenceExercise({
    required this.id,
    required this.topicId,
    required this.book,
    required this.promptUz,
    required this.expectedEn,
    required this.explanationUz,
    this.acceptedAlternatives = const [],
    this.extraDistractors = const [],
  });

  final String id;
  final int topicId;
  final int book;
  final String promptUz;
  final String expectedEn;
  final String explanationUz;
  final List<String> acceptedAlternatives;
  final List<String> extraDistractors;
}

enum GrammarDrillType { fillInBlank, multipleChoice, spotTheError }

/// Grammar drill question mapped to a Headway topic.
class GrammarExercise {
  const GrammarExercise({
    required this.id,
    required this.topicId,
    required this.book,
    required this.type,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanationUz,
  });

  final String id;
  final int topicId;
  final int book;
  final GrammarDrillType type;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanationUz;

  String get typeLabelUz {
    switch (type) {
      case GrammarDrillType.fillInBlank:
        return "Bo'sh joyni to'ldiring";
      case GrammarDrillType.multipleChoice:
        return "To'g'ri javobni tanlang";
      case GrammarDrillType.spotTheError:
        return 'Xatoni toping';
    }
  }
}

enum MistakeCategory { vocab, sentence, grammar }

/// Missed exercise or vocabulary card stored in the Mistake Bank.
class MistakeItem {
  const MistakeItem({
    required this.id,
    required this.category,
    required this.topicId,
    required this.prompt,
    required this.correctAnswer,
    required this.userAnswer,
    required this.explanationUz,
    required this.createdAt,
  });

  final String id;
  final MistakeCategory category;
  final int topicId;
  final String prompt;
  final String correctAnswer;
  final String userAnswer;
  final String explanationUz;
  final DateTime createdAt;

  String get categoryLabelUz {
    switch (category) {
      case MistakeCategory.vocab:
        return "Lug'at";
      case MistakeCategory.sentence:
        return 'Gap tuzish';
      case MistakeCategory.grammar:
        return 'Grammatika';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'topicId': topicId,
        'prompt': prompt,
        'correctAnswer': correctAnswer,
        'userAnswer': userAnswer,
        'explanationUz': explanationUz,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MistakeItem.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'grammar';
    final category = MistakeCategory.values.firstWhere(
      (e) => e.name == categoryName,
      orElse: () => MistakeCategory.grammar,
    );
    return MistakeItem(
      id: json['id'] as String,
      category: category,
      topicId: (json['topicId'] as num?)?.toInt() ?? 1,
      prompt: json['prompt'] as String? ?? '',
      correctAnswer: json['correctAnswer'] as String? ?? '',
      userAnswer: json['userAnswer'] as String? ?? '',
      explanationUz: json['explanationUz'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
