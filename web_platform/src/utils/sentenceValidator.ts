export interface SentenceValidationResult {
  isCorrect: boolean;
  assembledSentence: string;
  expectedSentence: string;
  matchedPrefixCount: number;
  feedbackUz: string;
}

export function normalizeSentence(input: string): string {
  return input
    .trim()
    .toLowerCase()
    .replace(/[’‘`]/g, "'")
    .replace(/[.,!?;:"]/g, '')
    .replace(/\s+/g, ' ');
}

export function tokenizeSentence(sentence: string): string[] {
  return sentence
    .trim()
    .split(/\s+/)
    .filter((token) => token.length > 0);
}

export function validateSentence({
  selectedTiles,
  expectedSentence,
  acceptedAlternatives = [],
}: {
  selectedTiles: string[];
  expectedSentence: string;
  acceptedAlternatives?: string[];
}): SentenceValidationResult {
  const assembled = selectedTiles.join(' ').trim();
  const normalizedUser = normalizeSentence(assembled);
  const allExpected = [expectedSentence, ...acceptedAlternatives];

  for (const candidate of allExpected) {
    if (normalizedUser === normalizeSentence(candidate)) {
      return {
        isCorrect: true,
        assembledSentence: assembled,
        expectedSentence,
        matchedPrefixCount: selectedTiles.length,
        feedbackUz: "Ajoyib! Gap grammatik jihatdan to'g'ri tuzildi.",
      };
    }
  }

  const expectedTokens = tokenizeSentence(expectedSentence);
  let matched = 0;
  for (let i = 0; i < selectedTiles.length && i < expectedTokens.length; i++) {
    if (normalizeSentence(selectedTiles[i]) === normalizeSentence(expectedTokens[i])) {
      matched++;
    } else {
      break;
    }
  }

  let feedbackUz: string;
  if (selectedTiles.length !== expectedTokens.length) {
    feedbackUz =
      "So'zlar soni mos kelmadi. Barcha kerakli so'zlarni to'g'ri tartibda joylashtiring.";
  } else if (matched === 0) {
    feedbackUz =
      "Gap boshlanishida so'z tartibiga e'tibor bering (Ega + Fe'l + To'ldiruvchi).";
  } else {
    feedbackUz = `Dastlabki ${matched} ta so'z to'g'ri, keyingi qismdagi so'z tartibini tekshiring.`;
  }

  return {
    isCorrect: false,
    assembledSentence: assembled,
    expectedSentence,
    matchedPrefixCount: matched,
    feedbackUz,
  };
}
