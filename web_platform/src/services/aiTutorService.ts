import { formatUnitTag } from '../data/curriculum';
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
}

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
  const primaryTopic = ctx.activeTopics[0] ?? null;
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
    const exampleUz =
      primaryTopic && primaryTopic.examples.length > 0
        ? primaryTopic.examples[0].uz
        : 'Men har kuni ingliz tilini mashq qilaman.';
    return {
      id,
      isUser: false,
      text:
        `⚡ **Tezkor Tarjima Mashqi • ${ctx.currentDay}-kun (${unitTag})**\n\n` +
        `Mavzu: *${topicTitle}*\n\n` +
        `Quyidagi gapni ingliz tiliga tarjima qilib yozing:\n🇺🇿 **"${exampleUz}"**\n\n` +
        `Javobingizni yuboring — darhol ball qo'yib, tahlil qilaman!`,
      timestamp: new Date().toISOString(),
      mode: 'quickTranslate',
      englishSpeechText: sampleEn,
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
      `Menga ingliz tilida bugungi mavzuga oid 1–2 ta gap yozib bering (yoki savol bering) — ` +
      `men xatolaringizni tekshirib, o‘zbek tilida tushuntirib beraman!\n\n` +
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
      ? `Rejim: USTOZ (Tushuntirish & Tekshirish). Foydalanuvchining har bir inglizcha gapini quyidagi aniq formatda tekshir:\n✅ To'g'ri variant: <tabiiy inglizcha gap>\n💡 Xato tahlili: <o'zbek tilida qisqa va aniq tushuntirish>\n🗣️ Davom ettirish savoli: <inglizcha qisqa savol + o'zbekcha yordam>`
      : ctx.mode === 'roleplay'
        ? `Rejim: SUHBAT (Roleplay — ${ctx.roleplayScenario?.titleUz ?? 'Kundalik suhbat'}). Tabiiy ingliz tilida suhbatdosh sifatida javob ber (2–3 gap), so'ng qisqa qavs ichida o'zbekcha 1 ta foydali maslahat yoki tuzatish qo'sh.`
        : `Rejim: TEZKOR TARJIMA. Foydalanuvchining tarjimasini 10 ballik tizimda bahola (masalan: 🎯 Ball: 9/10), ✅ Eng tabiiy inglizcha variantni ko'rsat, 💡 qisqa o'zbekcha izoh ber va bugungi mavzudan yana 1 ta yangi o'zbekcha gap ber!`;

  return `Siz "Headway Mastery AI" platformasining shaxsiy ingliz tili ustozisiz.
Barcha tushuntirishlar, rag'batlantirishlar va grammatik izohlar 100% tabiiy o'zbek tilida (lotin yozuvida) bo'lsin.
Inglizcha gap va misollar aniq va tabiiy ingliz tilida bo'lsin.

O'quvchi holati:
- Joriy kun: ${ctx.currentDay} / 25
- Faol mavzular: ${activeList}
- Yakunlangan mavzular: ${ctx.completedCount} / ${ctx.totalTopics}
- So'nggi xatolar: ${mistakesText}

${modeInstructions}
Javobingiz ixcham, samimiy va amaliy bo'lsin.`;
}

function quickGrammarPolish(input: string): string {
  if (!input.trim()) return 'I am learning English with Headway.';
  let text = input.trim();
  text = text.replace(/\bi am\b/gi, 'I am');
  text = text.replace(/\bi is\b/gi, 'I am');
  text = text.replace(/\bhe are\b/gi, 'he is');
  text = text.replace(/\bshe are\b/gi, 'she is');
  text = text.replace(/\bthey is\b/gi, 'they are');
  text = text.replace(/\bwe is\b/gi, 'we are');
  text = text.replace(/\bhe have\b/gi, 'he has');
  text = text.replace(/\bshe have\b/gi, 'she has');
  text = text.replace(/\bdid went\b/gi, 'went');
  text = text.replace(/\bdo not went\b/gi, 'did not go');
  text = text.replace(/\bdon't goes\b/gi, "doesn't go");
  text = text.replace(/\bi\b/g, 'I');
  if (text.length > 0) text = text[0].toUpperCase() + text.slice(1);
  if (!/[.!?]$/.test(text)) text += '.';
  return text;
}

function estimateQuickScore(raw: string, polished: string): number {
  if (raw.trim().split(/\s+/).length < 2) return 5;
  if (
    raw.toLowerCase().replace(/[.!?]/g, '') ===
    polished.toLowerCase().replace(/[.!?]/g, '')
  ) {
    return 10;
  }
  return 8;
}

function looksUzbek(text: string): boolean {
  const lower = text.toLowerCase();
  if (/[o‘g‘]|o'|g'|sh|ch/.test(lower) && /\b(men|siz|bu|va|uchun|bilan|xato|tahlil|izoh|gap|mavzu|to['‘’]g['‘’]ri|o['‘’]zbek|qoida|javob|ball|tarjima|yozing)\b/.test(lower)) {
    return true;
  }
  return /\b(o['‘’]zbekcha|xato tahlili|izoh:|davom ettirish savoli|ball:|keyingi gapni)\b/.test(
    lower,
  );
}

function stripUzbekParentheticals(text: string): string {
  return text
    .replace(/\((?:O['‘’]zbekcha|Uzbek|Tarjima)[^)]*\)/gi, '')
    .replace(/\([^)]*(?:o['‘’]|g['‘’]|qiling|bering|yozing|misol|masalan)[^)]*\)/gi, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function extractEnglishForTts(reply: string): string {
  const chunks: string[] = [];
  for (const line of reply.split('\n')) {
    const clean = line.replace(/\*\*/g, '').replace(/\*/g, '').trim();
    if (!clean) continue;
    if (clean.startsWith('💡') || clean.startsWith('🎯') || clean.startsWith('🇺🇿') || clean.startsWith('⚠️')) {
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

  // Fallback: keep only lines that look like English (never read Uzbek with an English voice)
  const englishLines = reply
    .split('\n')
    .map((l) => stripUzbekParentheticals(l.replace(/[*#✅💡🗣️🎯⚡🎭🇺🇿⚠️]/g, '').trim()))
    .filter((l) => l.length > 2 && !looksUzbek(l));
  return englishLines.slice(0, 3).join('. ');
}

function offlineTutorReply(
  userMessage: string,
  ctx: TutorLearningContext,
): AiTutorReply {
  const trimmed = userMessage.trim();
  const primary = ctx.activeTopics[0] ?? null;
  const topicTitle = primary?.titleUz ?? 'Ingliz tili';
  const example =
    primary && primary.examples.length > 0
      ? primary.examples[0]
      : {
          en: 'I practice English every day.',
          uz: 'Men har kuni ingliz tilini mashq qilaman.',
        };

  if (ctx.mode === 'roleplay') {
    const scenario = ctx.roleplayScenario ?? ROLEPLAY_SCENARIOS[0];
    const followUps: Record<string, string> = {
      cafe: 'Great choice! Would you like anything to eat with that, or just the drink?',
      directions:
        'Go straight ahead for two blocks, then turn left at the traffic lights. Are you walking or taking the bus?',
      interview:
        'That sounds impressive! Can you give me an example of a challenge you solved recently?',
      travel:
        'Thank you. How long are you planning to stay, and where will you be staying?',
      startup:
        'Interesting! Who are your target users and what tech stack are you using?',
    };
    const enReply =
      followUps[scenario.id] ??
      'That is really interesting! Could you tell me a bit more about it?';
    const polished = quickGrammarPolish(trimmed);
    const tip =
      polished !== trimmed
        ? `💡 Kichik maslahat: "${polished}" desangiz yanada tabiiyroq chiqadi.`
        : '💡 Ajoyib! Jumlangiz tushunarli va tabiiy chiqdi.';
    return {
      text: `🗣️ ${enReply}\n\n${tip}`,
      englishSpeechText: enReply,
      usedLiveGemini: false,
    };
  }

  if (ctx.mode === 'quickTranslate') {
    const polished = quickGrammarPolish(trimmed);
    const score = estimateQuickScore(trimmed, polished);
    const nextPrompts = [
      'Men har kuni ertalab kofe ichaman.',
      'U kecha kutubxonaga bordi.',
      'Hozir men ingliz tilini o‘rganyapman.',
      'Agar vaqtim bo‘lsa, kitob o‘qiyman.',
      'Ushbu loyiha allaqachon yakunlangan.',
    ];
    const nextUz =
      primary && primary.examples.length > 1
        ? primary.examples[1].uz
        : nextPrompts[Math.floor(Math.random() * nextPrompts.length)];
    const enNext =
      primary && primary.examples.length > 1 ? primary.examples[1].en : example.en;
    return {
      text:
        `🎯 **Ball: ${score}/10**\n` +
        `✅ To'g'ri variant: **${polished}**\n` +
        `💡 Izoh: So'z tartibi va fe'l shakliga e'tibor bering. Bugungi mavzu: *${topicTitle}*.\n\n` +
        `➡️ Keyingi gapni tarjima qiling:\n🇺🇿 **"${nextUz}"**`,
      englishSpeechText: `${polished}. ${enNext}`,
      usedLiveGemini: false,
    };
  }

  const polished = quickGrammarPolish(trimmed);
  const hasChange =
    polished.toLowerCase() !== trimmed.toLowerCase() && trimmed.length > 0;
  const analysis = hasChange
    ? `Kichik grammatik tuzatish kiritildi: bosh harf, 'to be' yoki fe'l shakli moslashtirildi. Bugungi qoida (${topicTitle}): ${primary?.grammarSummaryUz ?? ''}`
    : `Gap tuzilishi yaxshi! Bugungi mavzu (${topicTitle}) bo'yicha yana murakkabroq gap tuzib ko'ring. Formula: ${primary?.formulas[0] ?? 'Subject + Verb + Object'}.`;

  const followUpEn = 'Can you make one more sentence using today’s grammar rule?';

  return {
    text:
      `✅ **To'g'ri variant:** ${polished}\n\n` +
      `💡 **Xato tahlili:** ${analysis}\n\n` +
      `🗣️ **Davom ettirish savoli:** ${followUpEn}\n` +
      `*(O‘zbekcha: Bugungi qoidadan foydalanib yana bitta gap tuzib bera olasizmi?)*`,
    englishSpeechText: `${polished}. ${followUpEn}`,
    usedLiveGemini: false,
  };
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
    return offlineTutorReply(userMessage, context);
  }

  const systemPrompt = buildSystemPrompt(context);
  const recentHistory = history.slice(-8);
  const contents = [
    ...recentHistory.map((m) => ({
      role: m.isUser ? 'user' : 'model',
      parts: [{ text: m.text }],
    })),
    {
      role: 'user',
      parts: [{ text: userMessage }],
    },
  ];

  const models = ['gemini-2.5-flash-lite', 'gemini-2.5-flash', 'gemini-2.0-flash'];
  for (const model of models) {
    try {
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), 18000);
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${encodeURIComponent(apiKey)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          signal: controller.signal,
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: systemPrompt }] },
            contents,
            generationConfig: { temperature: 0.65, maxOutputTokens: 700 },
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
      }
    } catch {
      // Try next model or offline fallback
    }
  }

  const fallback = offlineTutorReply(userMessage, context);
  return {
    text: `⚠️ *Gemini serveriga ulanib bo‘lmadi (API kalit yoki internetni tekshiring). Oflayn AI Ustoz javob bermoqda:*\n\n${fallback.text}`,
    englishSpeechText: fallback.englishSpeechText,
    usedLiveGemini: false,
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
    const models = ['gemini-2.5-flash-lite', 'gemini-2.5-flash'];
    for (const model of models) {
      try {
        const prompt = `Generate 5 useful English vocabulary words for a student learning Headway Book ${topic.book} Unit ${topic.unit}: "${topic.titleUz}". Avoid these words: ${Array.from(existingWordsLower).slice(0, 25).join(', ')}. Return ONLY a valid JSON array of objects with keys: word, translationUz (natural Uzbek Latin), exampleEn, exampleUz, partOfSpeech (in Uzbek), phonetic.`;
        const res = await fetch(
          `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${encodeURIComponent(apiKey)}`,
          {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              contents: [{ parts: [{ text: prompt }] }],
              generationConfig: {
                temperature: 0.7,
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
        // Fallback to offline expansion pool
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
