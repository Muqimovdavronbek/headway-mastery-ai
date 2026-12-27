import { TOPICS, formatUnitTag } from '../data/curriculum';
import { buildInitialVocabDeck } from '../data/vocab';
import type {
  AiChatMessage,
  AiChatMode,
  MistakeItem,
  RoleplayScenario,
  TopicModel,
  VocabCard,
} from '../types';
import { SM2_DEFAULT_EASE_FACTOR } from '../utils/sm2';

export interface TutorLearningContext {
  currentDay: number;
  activeTopics: TopicModel[];
  completedCount: number;
  totalTopics: number;
  recentMistakes: MistakeItem[];
  mode: AiChatMode;
  roleplayScenario?: RoleplayScenario;
}

export interface AiTutorReply {
  text: string;
  englishSpeechText: string;
  usedLiveGemini: boolean;
  errorHint?: string;
}

const SEEDED_VOCAB = buildInitialVocabDeck();

export const ROLEPLAY_SCENARIOS: RoleplayScenario[] = [
  {
    id: 'cafe',
    titleUz: 'Kafeda buyurtma',
    subtitleUz: 'Qahva, taom va hisob so‘rash',
    openingEn:
      'Good morning! Welcome to Headway Cafe. What would you like to order today?',
    openingUz:
      "Xayrli tong! Headway kafesiga xush kelibsiz. Ingliz tilida buyurtma bering (masalan: I'd like a cappuccino, please).",
    iconName: 'coffee',
  },
  {
    id: 'directions',
    titleUz: "Yo'l so'rash",
    subtitleUz: 'Shahar bo‘ylab manzil topish',
    openingEn:
      'Hello! You look a bit lost. Can I help you find a place in the city?',
    openingUz:
      "Salom! Shaharda biror joyni qidiryapsizmi? Ingliz tilida yo'l so'rab ko'ring (masalan: Excuse me, how can I get to the station?).",
    iconName: 'map',
  },
  {
    id: 'interview',
    titleUz: 'Ish intervyusi',
    subtitleUz: "O'zingiz va tajribangiz haqida",
    openingEn:
      'Thanks for coming in today. Could you tell me a little about yourself and your strengths?',
    openingUz:
      "Intervyuga kelganingiz uchun rahmat. O'zingiz va kuchli tomonlaringiz haqida ingliz tilida 2–3 gap ayting.",
    iconName: 'work',
  },
  {
    id: 'travel',
    titleUz: 'Sayohat va aeroport',
    subtitleUz: 'Mehmonxona, reys va pasport nazorati',
    openingEn:
      'Welcome to London Heathrow! May I see your passport, and what is the purpose of your visit?',
    openingUz:
      'London aeroportiga xush kelibsiz! Tashrif maqsadingiz va qancha vaqt qolishingizni ingliz tilida ayting.',
    iconName: 'flight',
  },
  {
    id: 'startup',
    titleUz: 'IT / Startap suhbati',
    subtitleUz: 'Loyiha, texnologiya va jamoaviy ish',
    openingEn:
      'Hey! I heard you are building an exciting tech project. What problem does your product solve?',
    openingUz:
      'Salom! Siz qiziqarli IT loyiha ustida ishlayotgan ekansiz. Mahsulotingiz qanday muammoni hal qilishini ingliz tilida tushuntiring.',
    iconName: 'code',
  },
];

export const AI_MODES: { mode: AiChatMode; labelUz: string; subtitleUz: string }[] = [
  { mode: 'tutor', labelUz: 'Ustoz', subtitleUz: 'Tushuntirish & Tekshirish' },
  { mode: 'roleplay', labelUz: 'Suhbat', subtitleUz: 'Hayotiy Roleplay' },
  { mode: 'quickTranslate', labelUz: 'Tezkor Tarjima', subtitleUz: "O'zbekcha → Inglizcha" },
];

export function buildProactiveGreeting(
  ctx: TutorLearningContext,
  id: string,
): AiChatMessage {
  const primaryTopic = ctx.activeTopics[0] ?? TOPICS[0];
  const topicTitle = primaryTopic?.titleUz ?? 'Ingliz tili asoslari';
  const unitTag = primaryTopic ? formatUnitTag(primaryTopic) : '1-kitob, U1';
  const sampleEn =
    primaryTopic && primaryTopic.examples.length > 0
      ? primaryTopic.examples[0].en
      : 'Hello! I am ready to learn English today.';

  if (ctx.mode === 'roleplay') {
    const scenario = ctx.roleplayScenario ?? ROLEPLAY_SCENARIOS[0];
    return {
      id,
      isUser: false,
      text: `🎭 **Suhbat (Roleplay): ${scenario.titleUz}**\n\n🗣️ ${scenario.openingEn}\n\n💡 ${scenario.openingUz}`,
      timestamp: new Date().toISOString(),
      mode: 'roleplay',
      englishSpeechText: scenario.openingEn,
      isProactive: true,
    };
  }

  if (ctx.mode === 'quickTranslate') {
    const example =
      primaryTopic && primaryTopic.examples.length > 0
        ? primaryTopic.examples[0]
        : {
            en: 'I practice English every day.',
            uz: 'Men har kuni ingliz tilini mashq qilaman.',
          };
    return {
      id,
      isUser: false,
      text:
        `⚡ **Tezkor Tarjima Mashqi • ${ctx.currentDay}-kun (${unitTag})**\n\n` +
        `Mavzu: *${topicTitle}*\n\n` +
        `Quyidagi gapni ingliz tiliga tarjima qilib yozing:\n🇺🇿 **"${example.uz}"**\n\n` +
        `Javobingizni yuboring — darhol 10 ballik tizimda baholab tahlil qilaman!`,
      timestamp: new Date().toISOString(),
      mode: 'quickTranslate',
      englishSpeechText: example.en,
      isProactive: true,
    };
  }

  const mistakeHint =
    ctx.recentMistakes.length > 0
      ? `\n\n📌 So‘nggi xatolaringizdan biri: "${ctx.recentMistakes[0].correctAnswer}" — bugun shuni ham mustahkamlaymiz!`
      : '';

  return {
    id,
    isUser: false,
    text:
      `Salom! Bugun **${ctx.currentDay}-kun**: *${topicTitle}* (${unitTag}) mavzusidamiz. ` +
      `Hozirgacha **${ctx.completedCount}/${ctx.totalTopics}** mavzuni yakunladingiz! 🚀\n\n` +
      `Menga ingliz tilida gap yozing (xatolarini tahlil qilaman), grammatika qoidasi so‘rang yoki so‘z tarjimasini tekshiring!\n\n` +
      `✨ Namuna: *"${sampleEn}"*${mistakeHint}`,
    timestamp: new Date().toISOString(),
    mode: 'tutor',
    englishSpeechText: sampleEn,
    isProactive: true,
  };
}

function buildSystemPrompt(ctx: TutorLearningContext): string {
  const activeList = ctx.activeTopics
    .map((t) => `#${t.id} (${formatUnitTag(t)}): ${t.titleUz}`)
    .join('; ');
  const mistakesText =
    ctx.recentMistakes.length === 0
      ? 'Hozircha qayd etilgan xatolar yo‘q.'
      : ctx.recentMistakes
          .slice(0, 5)
          .map((m) => `[${m.category}] "${m.userAnswer}" -> "${m.correctAnswer}"`)
          .join('; ');

  const modeInstructions =
    ctx.mode === 'tutor'
      ? `Rejim: USTOZ (Tushuntirish & Tekshirish).
- Agar o'quvchi inglizcha gap yozsa, quyidagi aniq formatda javob ber:
✅ To'g'ri variant: <tabiiy inglizcha gap>
💡 Xato tahlili: <o'zbek tilida qisqa, aniq va samimiy tushuntirish>
🗣️ Davom ettirish savoli: <inglizcha qisqa savol>
- Agar o'quvchi o'zbek tilida savol bersa, yordam so'rasa yoki grammatika/tarjima so'rasa, tabiiy o'zbek tilida aniq, samimiy va amaliy javob ber, kerak bo'lsa 1-2 ta inglizcha misol keltir.`
      : ctx.mode === 'roleplay'
        ? `Rejim: SUHBAT (Roleplay — ${ctx.roleplayScenario?.titleUz ?? 'Kundalik suhbat'}). Tabiiy ingliz tilida suhbatdosh sifatida javob ber (2–3 gap, 🗣️ bilan boshla), so'ng alohida qatorda 💡 bilan o'zbekcha 1 ta foydali maslahat yoki grammatik tuzatish qo'sh.`
        : `Rejim: TEZKOR TARJIMA. Foydalanuvchining tarjimasini 10 ballik tizimda bahola (🎯 Ball: X/10), ✅ Eng tabiiy inglizcha variantni ko'rsat, 💡 qisqa o'zbekcha izoh ber va bugungi mavzudan yana 1 ta yangi o'zbekcha gap ber (🇺🇿 "..." formatida)!`;

  return `Siz "Headway Mastery AI" platformasining shaxsiy ingliz tili ustozisiz.
Barcha tushuntirishlar, rag'batlantirishlar va grammatik izohlar 100% tabiiy o'zbek tilida (lotin yozuvida) bo'lsin.
Inglizcha gap va misollar aniq va tabiiy ingliz tilida bo'lsin.

O'quvchi holati:
- Joriy kun: ${ctx.currentDay} / 25
- Faol mavzular: $activeList_placeholder
- Yakunlangan mavzular: ${ctx.completedCount} / ${ctx.totalTopics}
- So'nggi xatolar: ${mistakesText}

${modeInstructions}
Javobingiz ixcham, samimiy, aqlli va foydali bo'lsin.`.replace(
    '$activeList_placeholder',
    activeList,
  );
}

function looksUzbek(text: string): boolean {
  const lower = text.toLowerCase();
  if (
    /\b(o['‘’]zbekcha|xato tahlili|izoh:|davom ettirish savoli|ball:|keyingi gapni|tushuntir|qanday|nima|qoida|farqi|tarjima|salom|assalom|rahmat|yordam|mavzu|kerak|tushunmadim|bilmayman|yaxshi|arzimaydi|boshla|o['‘’]rgan|gapir)\b/.test(
      lower,
    )
  ) {
    return true;
  }
  if (
    /[o‘g‘]|o'|g'|sh|ch/.test(lower) &&
    /\b(men|siz|bu|va|uchun|bilan|xato|tahlil|izoh|gap|mavzu|to['‘’]g['‘’]ri|o['‘’]zbek|qoida|javob|ball|tarjima|yozing|misol|qachon|kerak|haqida|bo['‘’]yicha)\b/.test(
      lower,
    )
  ) {
    return true;
  }
  return false;
}

function stripUzbekParentheticals(text: string): string {
  return text
    .replace(/\((?:O['‘’]zbekcha|Uzbek|Tarjima)[^)]*\)/gi, '')
    .replace(
      /\([^)]*(?:o['‘’]|g['‘’]|qiling|bering|yozing|misol|masalan)[^)]*\)/gi,
      '',
    )
    .replace(/\s+/g, ' ')
    .trim();
}

export function extractEnglishForTts(reply: string): string {
  const chunks: string[] = [];
  for (const line of reply.split('\n')) {
    const clean = line.replace(/\*\*/g, '').replace(/\*/g, '').trim();
    if (!clean) continue;
    if (
      clean.startsWith('💡') ||
      clean.startsWith('🎯') ||
      clean.startsWith('🇺🇿') ||
      clean.startsWith('⚠️') ||
      clean.startsWith('🔑')
    ) {
      continue;
    }
    if (clean.startsWith('✅') || clean.startsWith('🗣️')) {
      const idx = clean.indexOf(':');
      const rawBody =
        idx !== -1 && idx + 1 < clean.length
          ? clean.slice(idx + 1).trim()
          : clean.replace(/^[✅🗣️]\s*/, '').trim();
      const englishOnly = stripUzbekParentheticals(rawBody);
      if (englishOnly && !looksUzbek(englishOnly)) {
        chunks.push(englishOnly);
      }
    }
  }
  if (chunks.length > 0) return chunks.join('. ');

  const englishLines = reply
    .split('\n')
    .map((l) =>
      stripUzbekParentheticals(
        l.replace(/[*#✅💡🗣️🎯⚡🎭🇺🇿⚠️🔑]/g, '').trim(),
      ),
    )
    .filter((l) => l.length > 2 && !looksUzbek(l));
  return englishLines.slice(0, 3).join('. ');
}

interface GrammarFixRule {
  pattern: RegExp;
  replacement: string;
  noteUz: string;
}

const GRAMMAR_RULES: GrammarFixRule[] = [
  { pattern: /\bi is\b/gi, replacement: 'I am', noteUz: "'I' olmoshi bilan har doim 'am' ishlatiladi ('I is' emas)." },
  { pattern: /\bi are\b/gi, replacement: 'I am', noteUz: "'I' bilan 'are' emas, 'am' ishlatiladi." },
  { pattern: /\b(he|she|it) are\b/gi, replacement: '$1 is', noteUz: "He/She/It (3-shaxs birlik) bilan 'is' ishlatiladi." },
  { pattern: /\b(you|we|they) is\b/gi, replacement: '$1 are', noteUz: "You/We/They bilan 'are' ishlatiladi." },
  { pattern: /\b(he|she|it) have\b/gi, replacement: '$1 has', noteUz: "He/She/It bilan 'have' emas, 'has' ishlatiladi." },
  { pattern: /\b(i|you|we|they) has\b/gi, replacement: '$1 have', noteUz: "I/You/We/They bilan 'have' ishlatiladi." },
  { pattern: /\b(he|she|it) don't\b/gi, replacement: "$1 doesn't", noteUz: "He/She/It inkor gapida 'doesn't' ishlatiladi." },
  { pattern: /\b(he|she|it) do not\b/gi, replacement: '$1 does not', noteUz: "He/She/It inkor gapida 'does not' ishlatiladi." },
  { pattern: /\b(i|you|we|they) doesn't\b/gi, replacement: "$1 don't", noteUz: "I/You/We/They bilan 'don't' ishlatiladi." },
  { pattern: /\bdid went\b/gi, replacement: 'went', noteUz: "Darak o‘tgan zamon gapida 'did' qo‘yilmaydi, to‘g‘ridan-to‘g‘ri V2 ('went') ishlatiladi." },
  { pattern: /\bdidn't went\b/gi, replacement: "didn't go", noteUz: "'didn't' dan keyin fe'lning asl shakli (V1: 'go') keladi." },
  { pattern: /\bdid not went\b/gi, replacement: 'did not go', noteUz: "'did not' dan keyin fe'lning asl shakli ('go') keladi." },
  { pattern: /\bdo not went\b/gi, replacement: 'did not go', noteUz: "O‘tgan zamon inkorida 'did not + V1' ishlatiladi." },
  { pattern: /\bdon't goes\b/gi, replacement: "doesn't go", noteUz: "'doesn't' dan keyin fe'lga -s qo‘shilmaydi ('doesn't go')." },
  { pattern: /\bdoesn't goes\b/gi, replacement: "doesn't go", noteUz: "'doesn't' dan keyin fe'l asl shaklida (V1) keladi." },
  { pattern: /\b(can|must|should|will|could|would) to ([a-z]+)\b/gi, replacement: '$1 $2', noteUz: "Modal fe'llardan (can, must, should, will) keyin 'to' ishlatilmaydi." },
  { pattern: /\bi am (go|work|study|live|like|want|know|speak)\b/gi, replacement: 'I $1', noteUz: "Doimiy harakat uchun Present Simple da 'am' qo‘yilmaydi (masalan: 'I study', hozirgi davomiy uchun esa 'I am studying')." },
  { pattern: /\b(i) (going|working|studying|learning|reading|writing|playing)\b/gi, replacement: 'I am $2', noteUz: "Present Continuous zamonida '-ing' fe'lidan oldin 'am' yordamchi fe'li kerak." },
  { pattern: /\b(he|she|it) (going|working|studying|learning|reading|writing|playing)\b/gi, replacement: '$1 is $2', noteUz: "Present Continuous zamonida He/She/It dan keyin 'is + V-ing' keladi." },
  { pattern: /\b(you|we|they) (going|working|studying|learning|reading|writing|playing)\b/gi, replacement: '$1 are $2', noteUz: "Present Continuous zamonida You/We/They dan keyin 'are + V-ing' keladi." },
  { pattern: /\bi have (\d+) years\b/gi, replacement: 'I am $1 years old', noteUz: "Ingliz tilida yosh 'have' bilan emas, 'to be' bilan aytiladi ('I am $1 years old')." },
  { pattern: /\bgo to home\b/gi, replacement: 'go home', noteUz: "'home' so‘zidan oldin 'to' predlogi qo‘yilmaydi ('go home')." },
  { pattern: /\blisten music\b/gi, replacement: 'listen to music', noteUz: "'listen' fe'li har doim 'to' predlogi bilan keladi ('listen to music')." },
  { pattern: /\bmarried with\b/gi, replacement: 'married to', noteUz: "'married' so‘zi 'to' predlogi bilan ishlatiladi ('married to')." },
  { pattern: /\bdepend from\b/gi, replacement: 'depend on', noteUz: "'depend' fe'li 'on' predlogi bilan ishlatiladi ('depend on')." },
  { pattern: /\bin (monday|tuesday|wednesday|thursday|friday|saturday|sunday)\b/gi, replacement: 'on $1', noteUz: "Hafta kunlari oldidan 'in' emas, 'on' predlogi ishlatiladi." },
  { pattern: /\bat the (morning|afternoon|evening)\b/gi, replacement: 'in the $1', noteUz: "Kun qismlari bilan 'in the morning/afternoon/evening' ishlatiladi." },
  { pattern: /\ba (apple|orange|engineer|architect|umbrella|hour|idea|office|example)\b/gi, replacement: 'an $1', noteUz: "Unli tovush bilan boshlanuvchi so‘zlardan oldin 'a' emas, 'an' artikli qo‘yiladi." },
  { pattern: /\bthere is (two|three|four|five|many|some|books|students|people)\b/gi, replacement: 'There are $1', noteUz: "Ko‘plikdagi otlar oldidan 'There are' ishlatiladi." },
  { pattern: /\b(he|she) (go|work|study|play|like|live|speak|read) (every|always|usually|often)\b/gi, replacement: '$1 $2s $3', noteUz: "Present Simple da He/She bilan fe'l oxiriga -s/-es qo‘shiladi." },
];

function analyzeEnglishGrammar(input: string): {
  polished: string;
  notes: string[];
} {
  let text = input.trim();
  const notes: string[] = [];

  for (const rule of GRAMMAR_RULES) {
    if (rule.pattern.test(text)) {
      text = text.replace(rule.pattern, rule.replacement);
      if (!notes.includes(rule.noteUz)) notes.push(rule.noteUz);
    }
  }

  if (/(^|\s)i(\s|'|$|[.,!?])/.test(text)) {
    text = text.replace(/(^|\s)i(?=\s|'|$|[.,!?])/g, '$1I');
  }

  if (text.length > 0) {
    text = text[0].toUpperCase() + text.slice(1);
  }
  if (text.length > 0 && !/[.!?]$/.test(text)) {
    text += '.';
  }
  return { polished: text, notes };
}

/**
 * Matches ONLY explicit grammar topic requests (never false-matches generic words
 * like "yordam" against "yordamchi fe'llari").
 */
function findExplicitGrammarTopic(query: string): TopicModel | null {
  const q = query.toLowerCase();
  const topicNumMatch = q.match(/(?:mavzu|topic|#)\s*(\d{1,2})\b/);
  if (topicNumMatch) {
    const id = Number(topicNumMatch[1]);
    return TOPICS.find((t) => t.id === id) ?? null;
  }

  const rules: Array<[RegExp, number]> = [
    [/present continuous|hozirgi davomiy/, 13],
    [/present simple|hozirgi oddiy/, 5],
    [/past continuous|o['‘’]tgan davomiy/, 29],
    [/past perfect/, 35],
    [/past simple|o['‘’]tgan zamon/, 10],
    [/present perfect/, 26],
    [/future perfect/, 48],
    [/be going to|going to|kelasi zamon/, 14],
    [/passive voice|\bpassive\b|majhul/, 36],
    [/conditional|shart gap/, 38],
    [/reported speech|o['‘’]zlashtirma/, 50],
    [/relative clause/, 43],
    [/\bused to\b/, 41],
    [/\bmodal\b|\bmust\b|\bhave to\b|\bshould\b/, 34],
    [/there is|there are/, 8],
    [/\bsome\b.*\bany\b|\bmuch\b.*\bmany\b/, 22],
    [/\barticle\b|\bartikl\b|\ba\/an\b/, 16],
    [/comparative|superlative|sifat daraja/, 23],
    [/\bfor\b.*\bsince\b|\bsince\b.*\bfor\b/, 32],
    [/gerund|infinitive/, 31],
    [/inversion|cleft/, 68],
    [/causative|have something done/, 64],
    [/phrasal verb/, 74],
    [/\bto be\b|\bam\/is\/are\b/, 1],
  ];

  for (const [regex, id] of rules) {
    if (regex.test(q)) {
      return TOPICS.find((t) => t.id === id) ?? null;
    }
  }
  return null;
}

function findMatchingVocab(query: string): VocabCard | null {
  const q = query
    .toLowerCase()
    .replace(/["'?!.,]/g, ' ')
    .replace(
      /\b(tarjima|tarjimasi|nima|degani|inglizcha|ozbekcha|o‘zbekcha|so‘z|soz|qanday|boladi|bo‘ladi|translate|meaning|of|the|word)\b/g,
      ' ',
    )
    .replace(/\s+/g, ' ')
    .trim();
  if (!q || q.length < 3) return null;

  const exactWord = SEEDED_VOCAB.find((v) => v.word.toLowerCase() === q);
  if (exactWord) return exactWord;

  // Match Uzbek translation using whole-word boundary
  const escaped = q.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const wordRegex = new RegExp(`(^|[\\s,/])${escaped}($|[\\s,/])`, 'i');
  return SEEDED_VOCAB.find((v) => wordRegex.test(v.translationUz)) ?? null;
}

const ROLEPLAY_TURNS: Record<string, string[]> = {
  cafe: [
    'Great choice! Would you like anything to eat with that, such as a croissant or a sandwich?',
    'Certainly! Would you like it hot or iced, and what size — regular or large?',
    'Sure thing! Your order comes to £6.50. Would you like to pay by card or cash?',
    'Thank you very much! Please take a seat, and we will bring it right over. Have a lovely day!',
  ],
  directions: [
    'Go straight ahead for two blocks, then turn left at the traffic lights. Are you walking or taking the bus?',
    'It is only about a five-minute walk from here. You will see a big library on your right.',
    'Yes, exactly! Cross the street right after the library and the entrance is in front of you.',
    'You are very welcome! Enjoy your time in the city!',
  ],
  interview: [
    'That sounds impressive! Can you tell me about a challenging project or problem you solved recently?',
    'Great approach! How do you usually handle tight deadlines or teamwork disagreements?',
    'Very clear answer. Where do you see yourself growing professionally over the next two years?',
    'Thank you for sharing! Do you have any questions for me about the team or the role?',
  ],
  travel: [
    'Thank you. How long are you planning to stay, and where will you be staying?',
    'Wonderful! Is this your first time visiting the United Kingdom?',
    'Everything looks in order. Here is your passport back — gate B12 is just down the hall to your left.',
    'Safe travels and enjoy your stay in London!',
  ],
  startup: [
    'Interesting! Who are your target users and what makes your product different from competitors?',
    'Nice! What tech stack are you using to build and scale it?',
    'Smart architecture. What is the next big milestone you want to achieve this month?',
    'Awesome vision! Wishing you and your team huge success with the launch!',
  ],
};

function estimateTranslationScore(userEn: string, expectedEn: string): number {
  const norm = (s: string) =>
    s
      .toLowerCase()
      .replace(/[’‘`]/g, "'")
      .replace(/[^a-z0-9'\s]/g, '')
      .split(/\s+/)
      .filter(Boolean);
  const uWords = norm(userEn);
  const eWords = norm(expectedEn);
  if (uWords.length === 0) return 2;
  if (uWords.join(' ') === eWords.join(' ')) return 10;

  const eSet = new Set(eWords);
  const overlap = uWords.filter((w) => eSet.has(w)).length;
  const ratio = overlap / Math.max(eWords.length, uWords.length);
  return Math.max(4, Math.min(9, Math.round(ratio * 10)));
}

function offlineTutorReply(
  userMessage: string,
  ctx: TutorLearningContext,
  history: AiChatMessage[],
): AiTutorReply {
  const trimmed = userMessage.trim();
  const lower = trimmed.toLowerCase();
  const primary = ctx.activeTopics[0] ?? TOPICS[0];
  const topicTitle = primary?.titleUz ?? 'Ingliz tili';
  const userTurnCount = history.filter((m) => m.isUser).length;

  // 1. Roleplay multi-turn progression
  if (ctx.mode === 'roleplay') {
    const scenario = ctx.roleplayScenario ?? ROLEPLAY_SCENARIOS[0];
    const turns = ROLEPLAY_TURNS[scenario.id] ?? ROLEPLAY_TURNS.cafe;
    const enReply = turns[userTurnCount % turns.length];
    const { polished, notes } = analyzeEnglishGrammar(trimmed);
    const tip =
      notes.length > 0
        ? `💡 Tuzatish: "${polished}" — ${notes[0]}`
        : polished.toLowerCase() !== trimmed.toLowerCase()
          ? `💡 Kichik maslahat: "${polished}" ko‘rinishida yozsangiz yanada to‘g‘ri bo‘ladi.`
          : '💡 Ajoyib! Jumlangiz tabiiy va tushunarli chiqdi.';
    return {
      text: `🗣️ ${enReply}\n\n${tip}`,
      englishSpeechText: enReply,
      usedLiveGemini: false,
    };
  }

  // 2. Quick Translate with real target comparison & rotating prompts
  if (ctx.mode === 'quickTranslate') {
    const lastAi = [...history].reverse().find((m) => !m.isUser);
    const targetEn =
      lastAi?.englishSpeechText ||
      primary?.examples[0]?.en ||
      'I practice English every day.';
    const { polished, notes } = analyzeEnglishGrammar(trimmed);
    const score = estimateTranslationScore(polished, targetEn);

    const bookExamples = TOPICS.filter((t) => t.book === primary.book).flatMap(
      (t) => t.examples,
    );
    const nextEx =
      bookExamples[(userTurnCount + 1) % Math.max(1, bookExamples.length)] ?? {
        en: 'I study English every morning.',
        uz: 'Men har kuni ertalab ingliz tilini o‘rganaman.',
      };

    const noteLine =
      notes.length > 0
        ? notes[0]
        : score >= 9
          ? 'Tarjimangiz juda aniq va tabiiy chiqdi! Barakalla!'
          : `Eng tabiiy variant bilan solishtirib ko‘ring — so‘z tartibi va zamonga e'tibor bering.`;

    return {
      text:
        `🎯 **Ball: ${score}/10**\n` +
        `✅ Eng tabiiy variant: **${targetEn}**\n` +
        `💡 Izoh: ${noteLine}\n\n` +
        `➡️ Keyingi gapni tarjima qiling:\n🇺🇿 **"${nextEx.uz}"**`,
      englishSpeechText: nextEx.en,
      usedLiveGemini: false,
    };
  }

  // 3. Intent: Help / How it works ("yordam", "yordam kerak", "help", "nima qila olasan")
  if (
    /\b(yordam|help|qanday ishlaydi|nima qila olasan|qanday foydalan|ko['‘’]mak)\b/i.test(
      lower,
    )
  ) {
    return {
      text:
        `Albatta, jon deb yordam beraman! 🤝 Mana hozir men bilan nimalar qilishingiz mumkin:\n\n` +
        `1️⃣ **Inglizcha gap tekshirish:** menga xohlagan inglizcha gapingizni yozing (masalan: *"He have a apple yesterday"*) — xatosini topib tushuntiraman.\n` +
        `2️⃣ **Grammatika qoidasi:** istalgan mavzuni so‘rang (masalan: *"Past Simple qoidasi"* yoki *"bugungi mavzu"*).\n` +
        `3️⃣ **Lug‘at tarjimasi:** so‘z yozing (masalan: *"engineer tarjimasi"* yoki *"journalist"*).\n` +
        `4️⃣ **Suhbat va Tarjima:** tepadan **Suhbat (Roleplay)** yoki **Tezkor Tarjima** rejimiga o‘ting.\n\n` +
        `🔑 *Eslatma: Hozir **Oflayn Ustoz** ishlayapti. Istalgan mavzuda erkin suhbatlashish uchun tepadagi **"Gemini AI ulash"** tugmasi orqali bepul API kalit ulang!*`,
      englishSpeechText: 'Hello! How can I help you practice English today?',
      usedLiveGemini: false,
    };
  }

  // 4. Intent: Greetings
  if (
    /^(salom|assalomu? alaykum|hello|hi|hey|qalaysan|qalaysiz|xayrli tong|xayrli kun)[\s!.?]*$/i.test(
      lower,
    )
  ) {
    const sample = primary.examples[0]?.en ?? 'I am learning English today.';
    return {
      text:
        `Salom! Yaxshimisiz? 😊 Bugun **${ctx.currentDay}-kun**: *${topicTitle}* (${formatUnitTag(primary)}) mavzusidamiz.\n\n` +
        `Menga ingliz tilida 1 ta gap yozib yuboring — xatolarini tekshirib beraman! Yoki *"bugungi mavzu"* deb yozing, qoidasini tushuntiraman.\n\n` +
        `🗣️ **Namuna:** "${sample}"`,
      englishSpeechText: `Hello! ${sample}`,
      usedLiveGemini: false,
    };
  }

  // 5. Intent: Thanks
  if (/^(rahmat|katta rahmat|tashakkur|thanks|thank you)[\s!.?]*$/i.test(lower)) {
    return {
      text:
        `Arzimaydi! 😊 Har kuni oz-ozdan mashq qilsangiz, 25 kunda katta natija ko‘rasiz.\n\n` +
        `🗣️ **Davom etamizmi?** Try writing one English sentence about your day!`,
      englishSpeechText: 'You are welcome! Try writing one English sentence about your day.',
      usedLiveGemini: false,
    };
  }

  // 6. Intent: Affirmation / Continue ("ha", "tushundim", "xo'p", "ok", "davom et", "keyingi")
  if (
    /^(ha|xo['‘’]p|ok|okay|tushundim|yaxshi|zo['‘’]r|davom et|keyingi|boshlaylik|tayyorman)[\s!.?]*$/i.test(
      lower,
    )
  ) {
    const challenges = [
      {
        uz: 'Ushbu gapdagi xatoni topib to‘g‘ri yozing: **"She have two brother."**',
        en: 'Try fixing this sentence: She have two brother.',
      },
      {
        uz: 'Quyidagi gapni ingliz tiliga tarjima qiling: **"Men har kuni ertalab ingliz tilini o‘rganaman."**',
        en: 'Translate into English: I study English every morning.',
      },
      {
        uz: 'Ushbu gapdagi xatoni tuzating: **"Yesterday I did went to the office."**',
        en: 'Try fixing this sentence: Yesterday I did went to the office.',
      },
      {
        uz: `Bugungi mavzu (*${topicTitle}*) bo‘yicha o‘zingizdan 1 ta inglizcha gap yozing!`,
        en: 'Now write one English sentence using today’s grammar rule.',
      },
    ];
    const picked = challenges[userTurnCount % challenges.length];
    return {
      text: `Ajoyib! 🔥 Keling amaliy mashq qilamiz:\n\n🎯 ${picked.uz}\n\nJavobingizni yozing — darhol tekshiraman!`,
      englishSpeechText: picked.en,
      usedLiveGemini: false,
    };
  }

  // 7. Intent: Short vague / confused Uzbek words ("nima", "nimaga", "tushunmadim", "yo'q")
  if (
    /^(nima|nimaga|nega|qanaqa|yo['‘’]q|tushunmadim|bilmayman|hm+|\?+)[\s!.?]*$/i.test(
      lower,
    )
  ) {
    return {
      text:
        `Hechqisi yo‘q, birga o‘rganamiz! 😊 Aynan nimada qiynalyapsiz?\n\n` +
        `• **"bugungi mavzu"** deb yozing — *${topicTitle}* qoidasini sodda tushuntirib beraman.\n` +
        `• **"yordam"** deb yozing — barcha imkoniyatlarni ko‘rsataman.\n` +
        `• Yoki ingliz tilida oddiy 1 ta gap yozing (masalan: *"I am a student."*), tekshirib beraman!\n\n` +
        `🔑 *To‘liq erkin AI suhbat uchun tepadagi **"Gemini AI ulash"** tugmasini bosing.*`,
      englishSpeechText: 'No worries! Let us practice step by step.',
      usedLiveGemini: false,
    };
  }

  // 8. Intent: Study plan / motivation / how to learn English
  if (
    /\b(reja|qanday o['‘’]rgan|ielts|speaking|listening|kunlik|necha kun|maslahat)\b/i.test(
      lower,
    )
  ) {
    return {
      text:
        `📈 **Sizning shaxsiy o‘qish rejangiz (${ctx.currentDay}-kun, ${ctx.completedCount}/${ctx.totalTopics} mavzu):**\n\n` +
        `1. Har kuni **Yo‘l xaritasidan 3 ta mavzu** videosini ko‘ring (15–20 daqiqa).\n` +
        `2. Har mavzudan so‘ng **Gap Tuzish** va **Grammatika** o‘yinini yechib yulduzcha oling.\n` +
        `3. Kechqurun **SM-2 Kartochkalar**da 10–15 ta so‘zni takrorlang va bu yerda **Suhbat (Roleplay)** qiling!\n\n` +
        `🗣️ **Hozir sinab ko‘ramizmi?** Write one sentence about your goal in English!`,
      englishSpeechText: 'Write one sentence about your English learning goal!',
      usedLiveGemini: false,
    };
  }

  // 9. Intent: Explicit "bugungi mavzu" or specific grammar topic
  if (/bugungi mavzu|shu mavzu/i.test(lower)) {
    const formulas = primary.formulas.map((f) => `• \`${f}\``).join('\n');
    const ex = primary.examples[0];
    const exBlock = ex ? `\n✅ **Misol:** ${ex.en}\n🇺🇿 *${ex.uz}*` : '';
    return {
      text:
        `📚 **Bugungi mavzu: ${primary.titleUz}** (${formatUnitTag(primary)})\n\n` +
        `💡 **Tushuntirish:** ${primary.grammarSummaryUz}\n\n` +
        `**Formulalar:**\n${formulas}${exBlock}\n\n` +
        `🗣️ **Mashq:** Now try making your own sentence using this rule!`,
      englishSpeechText: ex ? ex.en : 'Try making your own sentence using this rule.',
      usedLiveGemini: false,
    };
  }

  const isGrammarQuestion =
    /\b(qoida|qoidasi|tushuntir|nima|farqi|mavzu|misol|qanday|explain|rule|grammar|what is|how to use|difference)\b|\?$/i.test(
      lower,
    ) ||
    (trimmed.split(/\s+/).length <= 3 &&
      !/^(i|you|he|she|it|we|they)\b/i.test(lower));

  const explicitTopic = isGrammarQuestion ? findExplicitGrammarTopic(trimmed) : null;
  if (explicitTopic) {
    const formulas = explicitTopic.formulas.map((f) => `• \`${f}\``).join('\n');
    const ex = explicitTopic.examples[0];
    const exBlock = ex ? `\n✅ **Misol:** ${ex.en}\n🇺🇿 *${ex.uz}*` : '';
    return {
      text:
        `📚 **${explicitTopic.titleUz}** (${formatUnitTag(explicitTopic)})\n\n` +
        `💡 **Tushuntirish:** ${explicitTopic.grammarSummaryUz}\n\n` +
        `**Formulalar:**\n${formulas}${exBlock}\n\n` +
        `🗣️ **Mashq:** Can you make one sentence using this grammar rule?`,
      englishSpeechText: ex ? ex.en : 'Can you make one sentence using this grammar rule?',
      usedLiveGemini: false,
    };
  }

  // 10. Intent: Vocabulary lookup
  if (
    /tarjima|nima degani|qanday bo['‘’]ladi|meaning|translate/i.test(lower) ||
    trimmed.split(/\s+/).length === 1
  ) {
    const card = findMatchingVocab(trimmed);
    if (card) {
      return {
        text:
          `📘 **Lug‘at:** **${card.word}** ${card.phonetic} *(${card.partOfSpeech})*\n` +
          `🇺🇿 **Tarjimasi:** ${card.translationUz}\n\n` +
          `✅ **Misol:** ${card.exampleEn}\n` +
          `💡 *(${card.exampleUz})*\n\n` +
          `🗣️ **Mashq:** Can you write your own sentence using "${card.word}"?`,
        englishSpeechText: `${card.word}. ${card.exampleEn}`,
        usedLiveGemini: false,
      };
    }
  }

  // 11. Free-form Uzbek text when offline -> honest, helpful response (NO random topic dump!)
  if (looksUzbek(trimmed)) {
    return {
      text:
        `Tushundim! Hozir **Oflayn Ustoz** rejimi faol — u inglizcha gaplarni tekshirish, 74 ta Headway grammatika qoidasini tushuntirish va lug‘at qidirishga moslangan.\n\n` +
        `🔑 **Haqiqiy jonli Sun’iy Intellekt (Gemini AI)** bilan o‘zbek va ingliz tillarida istalgan mavzuda erkin gaplashish uchun tepadan **"Gemini AI ulash"** tugmasini bosib, Google AI Studio’dan bepul kalit kiriting!\n\n` +
        `💡 Hozircha menga inglizcha gap yozing (masalan: *"I study English every day"*) yoki *"Past Simple qoidasi"* deb so‘rang.`,
      englishSpeechText: 'Connect your free Gemini API key above for full live AI conversations!',
      usedLiveGemini: false,
    };
  }

  // 12. English sentence grammar analyzer
  const { polished, notes } = analyzeEnglishGrammar(trimmed);
  const analysis =
    notes.length > 0
      ? notes.join(' ')
      : polished.toLowerCase() !== trimmed.toLowerCase()
        ? `Gap ma'nosi to‘g‘ri! Faqat bosh harf yoki tinish belgisini moslashtirdik.`
        : `Barakalla! Gap grammatik jihatdan to‘g‘ri tuzildi! Bugungi mavzu (*${topicTitle}*) formulasi: \`${primary.formulas[0] ?? 'Subject + Verb + Object'}\`.`;

  const followUps = [
    'Great! Now can you turn that sentence into a question?',
    'Nice work! Can you write a negative version of that sentence?',
    'Well done! How would you say that in the past tense?',
    'Good job! Can you add a time expression like every day or yesterday?',
    'Awesome! Try making one more sentence about your daily routine.',
  ];
  const followUpEn = followUps[userTurnCount % followUps.length];

  return {
    text:
      `✅ **To'g'ri variant:** ${polished}\n\n` +
      `💡 **Xato tahlili:** ${analysis}\n\n` +
      `🗣️ **Davom ettirish savoli:** ${followUpEn}`,
    englishSpeechText: `${polished} ${followUpEn}`,
    usedLiveGemini: false,
  };
}

/**
 * Builds strictly valid alternating user/model contents for Gemini generateContent:
 * - Drops any leading 'model' turns (such as the proactive greeting)
 * - Merges consecutive turns of the same role
 * - Always starts with 'user' and ends with the new userMessage
 */
export function buildValidGeminiContents(
  history: AiChatMessage[],
  userMessage: string,
): Array<{ role: 'user' | 'model'; parts: Array<{ text: string }> }> {
  const recent = history.slice(-10);
  const firstUserIdx = recent.findIndex((m) => m.isUser);
  const trimmedHistory = firstUserIdx === -1 ? [] : recent.slice(firstUserIdx);

  const turns: Array<{ role: 'user' | 'model'; parts: Array<{ text: string }> }> = [];

  for (const msg of trimmedHistory) {
    const role: 'user' | 'model' = msg.isUser ? 'user' : 'model';
    const text = msg.text.trim();
    if (!text) continue;
    const prev = turns[turns.length - 1];
    if (prev && prev.role === role) {
      prev.parts[0].text += `\n\n${text}`;
    } else {
      turns.push({ role, parts: [{ text }] });
    }
  }

  const prev = turns[turns.length - 1];
  if (prev && prev.role === 'user') {
    prev.parts[0].text += `\n\n${userMessage}`;
  } else {
    turns.push({ role: 'user', parts: [{ text: userMessage }] });
  }

  return turns;
}

/**
 * Verifies a Gemini API key with a quick ping and returns { ok, model, error }.
 */
export async function testGeminiApiKey(
  rawKey: string,
): Promise<{ ok: boolean; model?: string; errorUz?: string }> {
  const apiKey = rawKey.trim();
  if (!apiKey) return { ok: false, errorUz: 'API kalit bo‘sh.' };

  const models = ['gemini-3.5-flash-lite', 'gemini-3.8-flash', 'gemini-2.5-flash'];
  let lastStatus = 0;
  let lastMsg = '';

  for (const model of models) {
    try {
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: JSON.stringify({
            contents: [{ role: 'user', parts: [{ text: 'Say OK' }] }],
            generationConfig: { maxOutputTokens: 16 },
          }),
        },
      );
      if (res.ok) return { ok: true, model };
      lastStatus = res.status;
      try {
        const j = await res.json();
        lastMsg = j?.error?.message ?? `HTTP ${res.status}`;
      } catch {
        lastMsg = `HTTP ${res.status}`;
      }
      if (res.status === 401 || res.status === 403) break;
    } catch (e) {
      lastMsg = e instanceof Error ? e.message : 'Tarmoq xatoligi';
    }
  }

  if (lastStatus === 401 || lastStatus === 403 || /api key/i.test(lastMsg)) {
    return {
      ok: false,
      errorUz: 'API kalit noto‘g‘ri. Google AI Studio’dan to‘g‘ri kalitni nusxalang.',
    };
  }
  if (lastStatus === 429) {
    return { ok: false, errorUz: 'API kalit limiti tugagan (429).' };
  }
  return { ok: false, errorUz: `Ulanishda xatolik: ${lastMsg}` };
}

export async function sendAiTutorMessage({
  userMessage,
  context,
  history,
  savedApiKey,
}: {
  userMessage: string;
  context: TutorLearningContext;
  history: AiChatMessage[];
  savedApiKey: string;
}): Promise<AiTutorReply> {
  const apiKey = savedApiKey.trim();
  if (!apiKey) {
    return offlineTutorReply(userMessage, context, history);
  }

  const systemPrompt = buildSystemPrompt(context);
  const contents = buildValidGeminiContents(history, userMessage);

  // Try modern Interactions API first, then classic generateContent with x-goog-api-key
  const interactionModels = ['gemini-3.5-flash-lite', 'gemini-3.8-flash'];
  const transcriptText = contents
    .map((t) => `${t.role === 'user' ? 'Student' : 'Tutor'}: ${t.parts[0].text}`)
    .join('\n\n');

  let lastErrorStatus = 0;
  let lastErrorMsg = '';

  for (const model of interactionModels) {
    try {
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), 18000);
      const res = await fetch(
        'https://generativelanguage.googleapis.com/v1beta/interactions',
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          signal: controller.signal,
          body: JSON.stringify({
            model,
            system_instruction: systemPrompt,
            input: transcriptText,
            generation_config: { max_output_tokens: 900 },
          }),
        },
      );
      clearTimeout(timer);

      if (res.ok) {
        const data = await res.json();
        const steps: Array<{
          type?: string;
          content?: Array<{ type?: string; text?: string }>;
        }> = data?.steps ?? [];
        const replyText = steps
          .filter((s) => s.type === 'model_output')
          .flatMap((s) => s.content ?? [])
          .filter((c) => c.type === 'text' && c.text)
          .map((c) => c.text ?? '')
          .join('\n')
          .trim();
        if (replyText) {
          return {
            text: replyText,
            englishSpeechText: extractEnglishForTts(replyText),
            usedLiveGemini: true,
          };
        }
      } else {
        lastErrorStatus = res.status;
        try {
          const errJson = await res.json();
          lastErrorMsg = errJson?.error?.message ?? `HTTP ${res.status}`;
        } catch {
          lastErrorMsg = `HTTP ${res.status}`;
        }
        if (res.status === 401 || res.status === 403) break;
      }
    } catch {
      // Fall through to generateContent
    }
  }

  // Fallback to v1beta generateContent (supports all current Flash models)
  const classicModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.6-flash',
    'gemini-2.5-flash',
  ];

  for (const model of classicModels) {
    if (lastErrorStatus === 401 || lastErrorStatus === 403) break;
    try {
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), 20000);
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          signal: controller.signal,
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: systemPrompt }] },
            contents,
            generationConfig: { maxOutputTokens: 900 },
          }),
        },
      );
      clearTimeout(timer);

      if (res.ok) {
        const data = await res.json();
        const parts: { text?: string }[] =
          data?.candidates?.[0]?.content?.parts ?? [];
        const replyText = parts
          .map((p) => p.text ?? '')
          .join('\n')
          .trim();
        if (replyText) {
          return {
            text: replyText,
            englishSpeechText: extractEnglishForTts(replyText),
            usedLiveGemini: true,
          };
        }
      } else {
        lastErrorStatus = res.status;
        try {
          const errJson = await res.json();
          lastErrorMsg = errJson?.error?.message ?? `HTTP ${res.status}`;
        } catch {
          lastErrorMsg = `HTTP ${res.status}`;
        }
        if (res.status === 400 && /api key/i.test(lastErrorMsg)) break;
        if (res.status === 401 || res.status === 403) break;
      }
    } catch (err) {
      lastErrorMsg = err instanceof Error ? err.message : 'Tarmoq xatoligi';
    }
  }

  const fallback = offlineTutorReply(userMessage, context, history);
  const reasonUz =
    lastErrorStatus === 401 ||
    lastErrorStatus === 403 ||
    /api key/i.test(lastErrorMsg)
      ? 'Gemini API kaliti noto‘g‘ri yoki faol emas — Profil bo‘limidan tekshiring.'
      : lastErrorStatus === 429
        ? 'Gemini API bepul limiti vaqtincha tugagan (birozdan so‘ng qayta urinib ko‘ring).'
        : `Gemini serveriga ulanib bo‘lmadi (${lastErrorMsg || 'internet aloqasini tekshiring'}).`;

  return {
    text: `⚠️ *${reasonUz} Hozircha ichki aqlli Ustoz javob bermoqda:*\n\n${fallback.text}`,
    englishSpeechText: fallback.englishSpeechText,
    usedLiveGemini: false,
    errorHint: reasonUz,
  };
}

export async function generateTopicVocabWithAi({
  topic,
  savedApiKey,
  existingWordsLower,
}: {
  topic: TopicModel;
  savedApiKey: string;
  existingWordsLower: Set<string>;
}): Promise<VocabCard[]> {
  const apiKey = savedApiKey.trim();
  if (apiKey) {
    const models = ['gemini-3.5-flash-lite', 'gemini-3.8-flash', 'gemini-2.5-flash'];
    for (const model of models) {
      try {
        const prompt = `Generate 5 useful English vocabulary words for a student learning Headway Book ${topic.book} Unit ${topic.unit}: "${topic.titleUz}". Avoid these words: ${Array.from(existingWordsLower).slice(0, 25).join(', ')}. Return ONLY a valid JSON array of objects with keys: word, translationUz (natural Uzbek Latin), exampleEn, exampleUz, partOfSpeech (in Uzbek), phonetic.`;
        const res = await fetch(
          `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
          {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: JSON.stringify({
              contents: [{ role: 'user', parts: [{ text: prompt }] }],
              generationConfig: {
                responseMimeType: 'application/json',
              },
            }),
          },
        );
        if (res.ok) {
          const data = await res.json();
          const rawText: string =
            data?.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
          const clean = rawText.replace(/```json/g, '').replace(/```/g, '').trim();
          const list = JSON.parse(clean) as Record<string, string>[];
          const nowMs = Date.now();
          const generated: VocabCard[] = [];
          list.forEach((item, idx) => {
            const word = (item.word ?? '').trim();
            if (!word || existingWordsLower.has(word.toLowerCase())) return;
            generated.push({
              id: `ai_${topic.id}_${nowMs}_${idx}`,
              word,
              translationUz: (item.translationUz ?? '').trim(),
              exampleEn: (item.exampleEn ?? '').trim(),
              exampleUz: (item.exampleUz ?? '').trim(),
              book: topic.book,
              topicId: topic.id,
              partOfSpeech: (item.partOfSpeech ?? "so'z").trim(),
              phonetic: (item.phonetic ?? '').trim(),
              isCustom: true,
              repetitions: 0,
              intervalDays: 0,
              easeFactor: SM2_DEFAULT_EASE_FACTOR,
              nextReviewAt: null,
              timesCorrect: 0,
              timesWrong: 0,
            });
          });
          if (generated.length > 0) return generated;
        }
      } catch {
        // Fallback to next model or offline pool
      }
    }
  }

  const offlinePool = [
    {
      word: 'achieve',
      uz: 'erishmoq',
      en: 'You can achieve fluency with daily practice.',
      exUz: 'Kundalik mashq bilan ravonlikka erishishingiz mumkin.',
      pos: "fe'l",
      ph: '/əˈtʃiːv/',
    },
    {
      word: 'confident',
      uz: 'o‘ziga ishongan',
      en: 'She feels confident speaking English at work.',
      exUz: 'U ishda inglizcha gapirishda o‘zini ishonchli his qiladi.',
      pos: 'sifat',
      ph: '/ˈkɒnfɪdənt/',
    },
    {
      word: 'schedule',
      uz: 'jadval, reja',
      en: 'I follow my 25-day study schedule closely.',
      exUz: 'Men 25 kunlik o‘qish jadvalimga qat’iy amal qilaman.',
      pos: 'ot',
      ph: '/ˈʃedjuːl/',
    },
    {
      word: 'improve',
      uz: 'yaxshilamoq',
      en: 'Listening every morning helps improve pronunciation.',
      exUz: 'Har kuni ertalab tinglash talaffuzni yaxshilashga yordam beradi.',
      pos: "fe'l",
      ph: '/ɪmˈpruːv/',
    },
    {
      word: 'essential',
      uz: 'zarur, muhim',
      en: 'Grammar and vocabulary are both essential.',
      exUz: 'Grammatika ham, lug‘at ham birdek muhim.',
      pos: 'sifat',
      ph: '/ɪˈsenʃl/',
    },
    {
      word: 'fluent',
      uz: 'ravon (so‘zlovchi)',
      en: 'He became fluent after six months of practice.',
      exUz: 'U olti oylik mashqdan so‘ng ravon gapiradigan bo‘ldi.',
      pos: 'sifat',
      ph: '/ˈfluːənt/',
    },
    {
      word: 'habit',
      uz: 'odat',
      en: 'Reading for ten minutes is a great daily habit.',
      exUz: 'O‘n daqiqa o‘qish — ajoyib kundalik odat.',
      pos: 'ot',
      ph: '/ˈhæbɪt/',
    },
    {
      word: 'milestone',
      uz: 'muhim marra',
      en: 'Finishing Book 3 is a major milestone.',
      exUz: '3-kitobni tugatish katta marradir.',
      pos: 'ot',
      ph: '/ˈmaɪlstəʊn/',
    },
  ];

  const nowMs = Date.now();
  const picked: VocabCard[] = [];
  for (let i = 0; i < offlinePool.length && picked.length < 5; i++) {
    const item = offlinePool[i];
    if (existingWordsLower.has(item.word.toLowerCase())) continue;
    picked.push({
      id: `offline_ai_${topic.id}_${nowMs}_${i}`,
      word: item.word,
      translationUz: item.uz,
      exampleEn: item.en,
      exampleUz: item.exUz,
      book: topic.book,
      topicId: topic.id,
      partOfSpeech: item.pos,
      phonetic: item.ph,
      isCustom: true,
      repetitions: 0,
      intervalDays: 0,
      easeFactor: SM2_DEFAULT_EASE_FACTOR,
      nextReviewAt: null,
      timesCorrect: 0,
      timesWrong: 0,
    });
  }
  return picked;
}
