/// Result of validating a user-constructed English sentence.
class SentenceValidationResult {
  const SentenceValidationResult({
    required this.isCorrect,
    required this.assembledSentence,
    required this.expectedSentence,
    required this.matchedPrefixCount,
    required this.feedbackUz,
  });

  final bool isCorrect;
  final String assembledSentence;
  final String expectedSentence;
  final int matchedPrefixCount;
  final String feedbackUz;
}

/// Pure validator for the Interactive Sentence Builder game.
class SentenceValidator {
  SentenceValidator._();

  /// Normalizes punctuation, whitespace, and casing for fair comparison.
  static String normalize(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r"[’‘`]"), "'")
        .replaceAll(RegExp(r'[.,!?;:"]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Splits a sentence into clean word tokens.
  static List<String> tokenize(String sentence) {
    return sentence
        .trim()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
  }

  /// Validates the user's selected word tiles against the target sentence
  /// (and optional accepted alternative variants).
  static SentenceValidationResult validate({
    required List<String> selectedTiles,
    required String expectedSentence,
    List<String> acceptedAlternatives = const [],
  }) {
    final assembled = selectedTiles.join(' ').trim();
    final normalizedUser = normalize(assembled);

    final allExpected = [expectedSentence, ...acceptedAlternatives];
    for (final candidate in allExpected) {
      if (normalizedUser == normalize(candidate)) {
        return SentenceValidationResult(
          isCorrect: true,
          assembledSentence: assembled,
          expectedSentence: expectedSentence,
          matchedPrefixCount: selectedTiles.length,
          feedbackUz: "Ajoyib! Gap grammatik jihatdan to'g'ri tuzildi.",
        );
      }
    }

    final expectedTokens = tokenize(expectedSentence);
    int matched = 0;
    for (int i = 0;
        i < selectedTiles.length && i < expectedTokens.length;
        i++) {
      if (normalize(selectedTiles[i]) == normalize(expectedTokens[i])) {
        matched++;
      } else {
        break;
      }
    }

    String feedback;
    if (selectedTiles.length != expectedTokens.length) {
      feedback =
          "So'zlar soni mos kelmadi. Barcha kerakli so'zlarni to'g'ri tartibda joylashtiring.";
    } else if (matched == 0) {
      feedback =
          "Gap boshlanishida so'z tartibiga e'tibor bering (Ega + Fe'l + To'ldiruvchi).";
    } else {
      feedback =
          "Dastlabki $matched ta so'z to'g'ri, keyingi qismdagi so'z tartibini tekshiring.";
    }

    return SentenceValidationResult(
      isCorrect: false,
      assembledSentence: assembled,
      expectedSentence: expectedSentence,
      matchedPrefixCount: matched,
      feedbackUz: feedback,
    );
  }
}
