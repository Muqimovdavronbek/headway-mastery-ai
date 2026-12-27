import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../../data/models/chat_message_model.dart';
import '../../data/models/exercise_models.dart';
import '../../data/models/topic_model.dart';
import '../../data/models/vocab_card_model.dart';

/// Context snapshot injected into every AI Tutor prompt.
class TutorLearningContext {
  const TutorLearningContext({
    required this.currentDay,
    required this.activeTopics,
    required this.completedCount,
    required this.totalTopics,
    required this.recentMistakes,
    required this.mode,
    this.roleplayScenario,
  });

  final int currentDay;
  final List<TopicModel> activeTopics;
  final int completedCount;
  final int totalTopics;
  final List<MistakeItem> recentMistakes;
  final AiChatMode mode;
  final RoleplayScenario? roleplayScenario;
}

class AiTutorReply {
  const AiTutorReply({
    required this.text,
    required this.englishSpeechText,
    required this.usedLiveGemini,
  });

  final String text;
  final String englishSpeechText;
  final bool usedLiveGemini;
}

/// Gemini REST API client with a smart built-in offline Uzbek/English fallback tutor.
class AiTutorService {
  static const String envApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static const List<RoleplayScenario> roleplayScenarios = [
    RoleplayScenario(
      id: 'cafe',
      titleUz: 'Kafeda buyurtma',
      subtitleUz: 'Qahva, taom va hisob so‘rash',
      openingEn:
          'Good morning! Welcome to Headway Cafe. What would you like to order today?',
      openingUz:
          "Xayrli tong! Headway kafesiga xush kelibsiz. Ingliz tilida buyurtma bering (masalan: I'd like a cappuccino, please).",
      iconName: 'coffee',
    ),
    RoleplayScenario(
      id: 'directions',
      titleUz: "Yo'l so'rash",
      subtitleUz: 'Shahar bo‘ylab manzil topish',
      openingEn:
          'Hello! You look a bit lost. Can I help you find a place in the city?',
      openingUz:
          "Salom! Shaharda biror joyni qidiryapsizmi? Ingliz tilida yo'l so'rab ko'ring (masalan: Excuse me, how can I get to the station?).",
      iconName: 'map',
    ),
    RoleplayScenario(
      id: 'interview',
      titleUz: 'Ish intervyusi',
      subtitleUz: "O'zingiz va tajribangiz haqida",
      openingEn:
          'Thanks for coming in today. Could you tell me a little about yourself and your strengths?',
      openingUz:
          "Intervyuga kelganingiz uchun rahmat. O'zingiz va kuchli tomonlaringiz haqida ingliz tilida 2–3 gap ayting.",
      iconName: 'work',
    ),
    RoleplayScenario(
      id: 'travel',
      titleUz: 'Sayohat va aeroport',
      subtitleUz: 'Mehmonxona, reys va pasport nazorati',
      openingEn:
          'Welcome to London Heathrow! May I see your passport, and what is the purpose of your visit?',
      openingUz:
          "London aeroportiga xush kelibsiz! Tashrif maqsadingiz va qancha vaqt qolishingizni ingliz tilida ayting.",
      iconName: 'flight',
    ),
    RoleplayScenario(
      id: 'startup',
      titleUz: 'IT / Startap suhbati',
      subtitleUz: 'Loyiha, texnologiya va jamoaviy ish',
      openingEn:
          'Hey! I heard you are building an exciting tech project. What problem does your product solve?',
      openingUz:
          "Salom! Siz qiziqarli IT loyiha ustida ishlayotgan ekansiz. Mahsulotingiz qanday muammoni hal qilishini ingliz tilida tushuntiring.",
      iconName: 'code',
    ),
  ];

  String resolveApiKey(String savedKey) {
    if (savedKey.trim().isNotEmpty) return savedKey.trim();
    return envApiKey.trim();
  }

  /// Builds a proactive daily greeting tied to the user's current day & active topic.
  AiChatMessage buildProactiveGreeting({
    required TutorLearningContext context,
    required String id,
  }) {
    final primaryTopic =
        context.activeTopics.isNotEmpty ? context.activeTopics.first : null;
    final topicTitle = primaryTopic?.titleUz ?? "Ingliz tili asoslari";
    final unitTag = primaryTopic?.unitTag ?? '1-kitob, U1';
    final sampleEn = primaryTopic != null && primaryTopic.examples.isNotEmpty
        ? primaryTopic.examples.first.en
        : 'Hello! I am ready to learn English today.';

    String text;
    if (context.mode == AiChatMode.roleplay) {
      final scenario = context.roleplayScenario ?? roleplayScenarios.first;
      text =
          '🎭 **Suhbat (Roleplay): ${scenario.titleUz}**\n\n'
          '🗣️ ${scenario.openingEn}\n\n'
          '💡 ${scenario.openingUz}';
      return AiChatMessage(
        id: id,
        isUser: false,
        text: text,
        timestamp: DateTime.now(),
        mode: AiChatMode.roleplay,
        englishSpeechText: scenario.openingEn,
        isProactive: true,
      );
    }

    if (context.mode == AiChatMode.quickTranslate) {
      final exampleUz = primaryTopic != null && primaryTopic.examples.isNotEmpty
          ? primaryTopic.examples.first.uz
          : 'Men har kuni ingliz tilini mashq qilaman.';
      text =
          '⚡ **Tezkor Tarjima Mashqi • ${context.currentDay}-kun ($unitTag)**\n\n'
          'Mavzu: *$topicTitle*\n\n'
          'Quyidagi gapni ingliz tiliga tarjima qilib yozing:\n'
          '🇺🇿 **"$exampleUz"**\n\n'
          "Javobingizni yuboring — darhol ball qo'yib, tahlil qilaman!";
      return AiChatMessage(
        id: id,
        isUser: false,
        text: text,
        timestamp: DateTime.now(),
        mode: AiChatMode.quickTranslate,
        englishSpeechText: sampleEn,
        isProactive: true,
      );
    }

    final mistakeHint = context.recentMistakes.isNotEmpty
        ? '\n\n📌 So‘nggi xatolaringizdan biri: "${context.recentMistakes.first.correctAnswer}" — bugun shuni ham mustahkamlaymiz!'
        : '';

    text =
        'Salom! Bugun **${context.currentDay}-kun**: *$topicTitle* ($unitTag) mavzusidamiz. '
        'Hozirgacha **${context.completedCount}/${context.totalTopics}** mavzuni yakunladingiz! 🚀\n\n'
        "Menga ingliz tilida bugungi mavzuga oid 1–2 ta gap yozib bering (yoki savol bering) — "
        'men xatolaringizni tekshirib, o‘zbek tilida tushuntirib beraman!\n\n'
        '✨ Namuna: *"$sampleEn"*$mistakeHint';

    return AiChatMessage(
      id: id,
      isUser: false,
      text: text,
      timestamp: DateTime.now(),
      mode: AiChatMode.tutor,
      englishSpeechText: sampleEn,
      isProactive: true,
    );
  }

  /// Sends user message to Gemini API if API key is configured, otherwise uses
  /// the intelligent offline Uzbek/English fallback tutor.
  Future<AiTutorReply> sendMessage({
    required String userMessage,
    required TutorLearningContext context,
    required List<AiChatMessage> history,
    required String savedApiKey,
  }) async {
    final apiKey = resolveApiKey(savedApiKey);
    if (apiKey.isEmpty) {
      return _offlineTutorReply(userMessage: userMessage, context: context);
    }

    final systemPrompt = _buildSystemPrompt(context);
    final recentHistory =
        history.length > 8 ? history.sublist(history.length - 8) : history;

    final contents = <Map<String, dynamic>>[
      for (final msg in recentHistory)
        {
          'role': msg.isUser ? 'user' : 'model',
          'parts': [
            {'text': msg.text},
          ],
        },
      {
        'role': 'user',
        'parts': [
          {'text': userMessage},
        ],
      },
    ];

    const models = ['gemini-3.5-flash-lite', 'gemini-3.5-flash', 'gemini-2.5-flash'];
    for (final model in models) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
        );
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'systemInstruction': {
                  'parts': [
                    {'text': systemPrompt},
                  ],
                },
                'contents': contents,
                'generationConfig': {
                  'temperature': 0.65,
                  'maxOutputTokens': 700,
                },
              }),
            )
            .timeout(const Duration(seconds: 18));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = (candidates.first['content']?['parts']
                    as List<dynamic>?) ??
                const [];
            final replyText = parts
                .map((p) => (p as Map<String, dynamic>)['text']?.toString() ?? '')
                .join('\n')
                .trim();
            if (replyText.isNotEmpty) {
              return AiTutorReply(
                text: replyText,
                englishSpeechText: _extractEnglishForTts(replyText),
                usedLiveGemini: true,
              );
            }
          }
        }
      } catch (_) {
        // Fall through to secondary model or offline tutor.
      }
    }

    final fallback = _offlineTutorReply(
      userMessage: userMessage,
      context: context,
    );
    return AiTutorReply(
      text:
          '⚠️ *Gemini serveriga ulanib bo‘lmadi (API kalit yoki internetni tekshiring). Oflayn AI Ustoz javob bermoqda:*\n\n${fallback.text}',
      englishSpeechText: fallback.englishSpeechText,
      usedLiveGemini: false,
    );
  }

  /// Generates 5 fresh topic-aligned vocabulary cards using Gemini API (or offline bank).
  Future<List<VocabCardModel>> generateTopicVocab({
    required TopicModel topic,
    required String savedApiKey,
    required Set<String> existingWordsLower,
  }) async {
    final apiKey = resolveApiKey(savedApiKey);
    if (apiKey.isNotEmpty) {
      const vocabModels = ['gemini-3.5-flash-lite', 'gemini-3.5-flash'];
      for (final model in vocabModels) {
        try {
          final uri = Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
          );
          final prompt =
              'Generate 5 useful English vocabulary words for a student learning '
              'Headway Book ${topic.book} Unit ${topic.unit}: "${topic.titleUz}". '
              'Avoid these words: ${existingWordsLower.take(25).join(', ')}. '
              'Return ONLY a valid JSON array of objects with keys: '
              'word, translationUz (natural Uzbek Latin), exampleEn, exampleUz, partOfSpeech (in Uzbek), phonetic.';

          final response = await http
              .post(
                uri,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'contents': [
                    {
                      'parts': [
                        {'text': prompt},
                      ],
                    },
                  ],
                  'generationConfig': {
                    'temperature': 0.7,
                    'responseMimeType': 'application/json',
                  },
                }),
              )
              .timeout(const Duration(seconds: 18));

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body) as Map<String, dynamic>;
            final text = data['candidates']?[0]?['content']?['parts']?[0]?['text']
                ?.toString();
            if (text != null && text.isNotEmpty) {
              final clean = text
                  .replaceAll('```json', '')
                  .replaceAll('```', '')
                  .trim();
              final list = jsonDecode(clean) as List<dynamic>;
              final nowMs = DateTime.now().millisecondsSinceEpoch;
              final generated = <VocabCardModel>[];
              for (int i = 0; i < list.length; i++) {
                final item = list[i] as Map<String, dynamic>;
                final word = (item['word'] ?? '').toString().trim();
                if (word.isEmpty ||
                    existingWordsLower.contains(word.toLowerCase())) {
                  continue;
                }
                generated.add(
                  VocabCardModel(
                    id: 'ai_${topic.id}_${nowMs}_$i',
                    word: word,
                    translationUz: (item['translationUz'] ?? '').toString().trim(),
                    exampleEn: (item['exampleEn'] ?? '').toString().trim(),
                    exampleUz: (item['exampleUz'] ?? '').toString().trim(),
                    book: topic.book,
                    topicId: topic.id,
                    partOfSpeech:
                        (item['partOfSpeech'] ?? "so'z").toString().trim(),
                    phonetic: (item['phonetic'] ?? '').toString().trim(),
                    isCustom: true,
                  ),
                );
              }
              if (generated.isNotEmpty) return generated;
            }
          }
        } catch (_) {
          // Fall through to next model or offline curated expansion words.
        }
      }
    }

    return _offlineGeneratedWords(topic, existingWordsLower);
  }

  String _buildSystemPrompt(TutorLearningContext ctx) {
    final activeList = ctx.activeTopics
        .map((t) => '#${t.id} (${t.unitTag}): ${t.titleUz}')
        .join('; ');
    final mistakesText = ctx.recentMistakes.isEmpty
        ? 'Hozircha qayd etilgan xatolar yo‘q.'
        : ctx.recentMistakes
            .take(5)
            .map((m) =>
                '[${m.categoryLabelUz}] "${m.userAnswer}" -> "${m.correctAnswer}"')
            .join('; ');

    final modeInstructions = switch (ctx.mode) {
      AiChatMode.tutor =>
        'Rejim: USTOZ (Tushuntirish & Tekshirish). '
            "Foydalanuvchining har bir inglizcha gapini quyidagi aniq formatda tekshir:\n"
            "✅ To'g'ri variant: <tabiiy inglizcha gap>\n"
            "💡 Xato tahlili: <o'zbek tilida qisqa va aniq tushuntirish>\n"
            "🗣️ Davom ettirish savoli: <inglizcha qisqa savol + o'zbekcha yordam>",
      AiChatMode.roleplay =>
        'Rejim: SUHBAT (Roleplay — ${ctx.roleplayScenario?.titleUz ?? "Kundalik suhbat"}). '
            "Tabiiy ingliz tilida suhbatdosh sifatida javob ber (2–3 gap), so'ng qisqa qavs ichida o'zbekcha 1 ta foydali maslahat yoki tuzatish qo'sh.",
      AiChatMode.quickTranslate =>
        'Rejim: TEZKOR TARJIMA. '
            "Foydalanuvchining tarjimasini 10 ballik tizimda bahola (masalan: 🎯 Ball: 9/10), "
            "✅ Eng tabiiy inglizcha variantni ko'rsat, 💡 qisqa o'zbekcha izoh ber va bugungi mavzudan yana 1 ta yangi o'zbekcha gap ber!",
    };

    return '''
Siz "Headway Mastery AI" ilovasining shaxsiy ingliz tili ustozisiz.
Barcha tushuntirishlar, rag'batlantirishlar va grammatik izohlar 100% tabiiy o'zbek tilida (lotin yozuvida) bo'lsin.
Inglizcha gap va misollar aniq va tabiiy ingliz tilida bo'lsin.

O'quvchi holati:
- Joriy kun: ${ctx.currentDay} / 25
- Faol mavzular: $activeList
- Yakunlangan mavzular: ${ctx.completedCount} / ${ctx.totalTopics}
- So'nggi xatolar: $mistakesText

$modeInstructions
Javobingiz ixcham, samimiy va amaliy bo'lsin.
''';
  }

  AiTutorReply _offlineTutorReply({
    required String userMessage,
    required TutorLearningContext context,
  }) {
    final trimmed = userMessage.trim();
    final primary =
        context.activeTopics.isNotEmpty ? context.activeTopics.first : null;
    final topicTitle = primary?.titleUz ?? 'Ingliz tili';
    final example = primary != null && primary.examples.isNotEmpty
        ? primary.examples.first
        : const TopicExample(
            en: 'I practice English every day.',
            uz: 'Men har kuni ingliz tilini mashq qilaman.',
          );

    if (context.mode == AiChatMode.roleplay) {
      final scenario = context.roleplayScenario ?? roleplayScenarios.first;
      final followUps = {
        'cafe':
            'Great choice! Would you like anything to eat with that, or just the drink?',
        'directions':
            'Go straight ahead for two blocks, then turn left at the traffic lights. Are you walking or taking the bus?',
        'interview':
            'That sounds impressive! Can you give me an example of a challenge you solved recently?',
        'travel':
            'Thank you. How long are you planning to stay, and where will you be staying?',
        'startup':
            'Interesting! Who are your target users and what tech stack are you using?',
      };
      final enReply = followUps[scenario.id] ??
          'That is really interesting! Could you tell me a bit more about it?';
      final polished = _quickGrammarPolish(trimmed);
      final tip = polished != trimmed
          ? '💡 Kichik maslahat: "$polished" desangiz yanada tabiiyroq chiqadi.'
          : '💡 Ajoyib! Jumlangiz tushunarli va tabiiy chiqdi.';
      return AiTutorReply(
        text: '🗣️ $enReply\n\n$tip',
        englishSpeechText: enReply,
        usedLiveGemini: false,
      );
    }

    if (context.mode == AiChatMode.quickTranslate) {
      final polished = _quickGrammarPolish(trimmed);
      final score = _estimateQuickScore(trimmed, polished);
      final nextPrompts = [
        'Men har kuni ertalab kofe ichaman.',
        'U kecha kutubxonaga bordi.',
        'Hozir men ingliz tilini o‘rganyapman.',
        'Agar vaqtim bo‘lsa, kitob o‘qiyman.',
        'Ushbu loyiha allaqachon yakunlangan.',
      ];
      final nextUz =
          primary != null && primary.examples.length > 1
              ? primary.examples[1].uz
              : nextPrompts[Random().nextInt(nextPrompts.length)];
      final enNext = primary != null && primary.examples.length > 1
          ? primary.examples[1].en
          : example.en;
      return AiTutorReply(
        text:
            '🎯 **Ball: $score/10**\n'
            "✅ To'g'ri variant: **$polished**\n"
            "💡 Izoh: So'z tartibi va fe'l shakliga e'tibor bering. Bugungi mavzu: *$topicTitle*.\n\n"
            '➡️ Keyingi gapni tarjima qiling:\n🇺🇿 **"$nextUz"**',
        englishSpeechText: '$polished. $enNext',
        usedLiveGemini: false,
      );
    }

    // Tutor mode offline analysis
    final polished = _quickGrammarPolish(trimmed);
    final hasChange =
        polished.toLowerCase() != trimmed.toLowerCase() && trimmed.isNotEmpty;
    final analysis = hasChange
        ? "Kichik grammatik tuzatish kiritildi: bosh harf, 'to be' yoki fe'l shakli moslashtirildi. Bugungi qoida ($topicTitle): ${primary?.grammarSummaryUz ?? ''}"
        : "Gap tuzilishi yaxshi! Bugungi mavzu ($topicTitle) bo'yicha yana murakkabroq gap tuzib ko'ring. Formula: ${primary?.formulas.isNotEmpty == true ? primary!.formulas.first : 'Subject + Verb + Object'}.";

    const followUpEn = 'Can you make one more sentence using today’s grammar rule?';

    return AiTutorReply(
      text:
          "✅ **To'g'ri variant:** $polished\n\n"
          '💡 **Xato tahlili:** $analysis\n\n'
          '🗣️ **Davom ettirish savoli:** $followUpEn\n'
          '*(O‘zbekcha: Bugungi qoidadan foydalanib yana bitta gap tuzib bera olasizmi?)*',
      englishSpeechText: '$polished. $followUpEn',
      usedLiveGemini: false,
    );
  }

  String _quickGrammarPolish(String input) {
    if (input.isEmpty) return 'I am learning English with Headway.';
    var text = input.trim();
    text = text.replaceAll(RegExp(r'\bi am\b', caseSensitive: false), 'I am');
    text = text.replaceAll(RegExp(r'\bi is\b', caseSensitive: false), 'I am');
    text = text.replaceAll(RegExp(r'\bhe are\b', caseSensitive: false), 'he is');
    text =
        text.replaceAll(RegExp(r'\bshe are\b', caseSensitive: false), 'she is');
    text =
        text.replaceAll(RegExp(r'\bthey is\b', caseSensitive: false), 'they are');
    text = text.replaceAll(RegExp(r'\bwe is\b', caseSensitive: false), 'we are');
    text = text.replaceAll(
        RegExp(r'\bhe have\b', caseSensitive: false), 'he has');
    text = text.replaceAll(
        RegExp(r'\bshe have\b', caseSensitive: false), 'she has');
    text = text.replaceAll(
        RegExp(r'\bdid went\b', caseSensitive: false), 'went');
    text = text.replaceAll(
        RegExp(r'\bdo not went\b', caseSensitive: false), 'did not go');
    text = text.replaceAll(
        RegExp(r"\bdon't goes\b", caseSensitive: false), "doesn't go");
    text = text.replaceAll(RegExp(r'\bi\b'), 'I');

    if (text.isNotEmpty) {
      text = text[0].toUpperCase() + text.substring(1);
    }
    if (!text.endsWith('.') && !text.endsWith('?') && !text.endsWith('!')) {
      text = '$text.';
    }
    return text;
  }

  int _estimateQuickScore(String raw, String polished) {
    if (raw.split(RegExp(r'\s+')).length < 2) return 5;
    if (raw.toLowerCase().replaceAll(RegExp(r'[.!?]'), '') ==
        polished.toLowerCase().replaceAll(RegExp(r'[.!?]'), '')) {
      return 10;
    }
    return 8;
  }

  bool _looksUzbek(String text) {
    final lower = text.toLowerCase();
    if (RegExp(r"\b(o['‘’]zbekcha|xato tahlili|izoh:|davom ettirish savoli|ball:|keyingi gapni)\b")
        .hasMatch(lower)) {
      return true;
    }
    if (RegExp(r"[o‘g‘]|o'|g'|sh|ch").hasMatch(lower) &&
        RegExp(r"\b(men|siz|bu|va|uchun|bilan|xato|tahlil|izoh|gap|mavzu|to['‘’]g['‘’]ri|o['‘’]zbek|qoida|javob|ball|tarjima|yozing)\b")
            .hasMatch(lower)) {
      return true;
    }
    return false;
  }

  String _stripUzbekParentheticals(String text) {
    return text
        .replaceAll(
          RegExp(r"\((?:O['‘’]zbekcha|Uzbek|Tarjima)[^)]*\)", caseSensitive: false),
          '',
        )
        .replaceAll(
          RegExp(r"\([^)]*(?:o['‘’]|g['‘’]|qiling|bering|yozing|misol|masalan)[^)]*\)",
              caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _extractEnglishForTts(String reply) {
    final lines = reply.split('\n');
    final englishChunks = <String>[];
    for (final line in lines) {
      final clean = line.replaceAll('**', '').replaceAll('*', '').trim();
      if (clean.isEmpty) continue;
      if (clean.startsWith('💡') ||
          clean.startsWith('🎯') ||
          clean.startsWith('🇺🇿') ||
          clean.startsWith('⚠️')) {
        continue;
      }
      if (clean.startsWith('✅') || clean.startsWith('🗣️')) {
        final idx = clean.indexOf(':');
        final rawBody = idx != -1 && idx + 1 < clean.length
            ? clean.substring(idx + 1).trim()
            : clean.replaceAll(RegExp(r'^[✅🗣️]\s*'), '').trim();
        final englishOnly = _stripUzbekParentheticals(rawBody);
        if (englishOnly.isNotEmpty && !_looksUzbek(englishOnly)) {
          englishChunks.add(englishOnly);
        }
      }
    }
    if (englishChunks.isNotEmpty) {
      return englishChunks.join('. ');
    }
    final fallbackLines = lines
        .map((l) => _stripUzbekParentheticals(
            l.replaceAll(RegExp(r'[*#✅💡🗣️🎯⚡🎭🇺🇿⚠️]'), '').trim()))
        .where((l) => l.length > 2 && !_looksUzbek(l))
        .take(3)
        .toList();
    return fallbackLines.join('. ');
  }

  List<VocabCardModel> _offlineGeneratedWords(
    TopicModel topic,
    Set<String> existingWordsLower,
  ) {
    final pool = <Map<String, String>>[
      {
        'word': 'achieve',
        'uz': 'erishmoq',
        'en': 'You can achieve fluency with daily practice.',
        'exUz': 'Kundalik mashq bilan ravonlikka erishishingiz mumkin.',
        'pos': "fe'l",
        'ph': '/əˈtʃiːv/',
      },
      {
        'word': 'confident',
        'uz': 'o‘ziga ishongan',
        'en': 'She feels confident speaking English at work.',
        'exUz': 'U ishda inglizcha gapirishda o‘zini ishonchli his qiladi.',
        'pos': 'sifat',
        'ph': '/ˈkɒnfɪdənt/',
      },
      {
        'word': 'schedule',
        'uz': 'jadval, reja',
        'en': 'I follow my 25-day study schedule closely.',
        'exUz': 'Men 25 kunlik o‘qish jadvalimga qat’iy amal qilaman.',
        'pos': 'ot',
        'ph': '/ˈʃedjuːl/',
      },
      {
        'word': 'improve',
        'uz': 'yaxshilamoq',
        'en': 'Listening every morning helps improve pronunciation.',
        'exUz': 'Har kuni ertalab tinglash talaffuzni yaxshilashga yordam beradi.',
        'pos': "fe'l",
        'ph': '/ɪmˈpruːv/',
      },
      {
        'word': 'essential',
        'uz': 'zarur, muhim',
        'en': 'Grammar and vocabulary are both essential.',
        'exUz': 'Grammatika ham, lug‘at ham birdek muhim.',
        'pos': 'sifat',
        'ph': '/ɪˈsenʃl/',
      },
      {
        'word': 'fluent',
        'uz': 'ravon (so‘zlovchi)',
        'en': 'He became fluent after six months of practice.',
        'exUz': 'U olti oylik mashqdan so‘ng ravon gapiradigan bo‘ldi.',
        'pos': 'sifat',
        'ph': '/ˈfluːənt/',
      },
      {
        'word': 'habit',
        'uz': 'odat',
        'en': 'Reading for ten minutes is a great daily habit.',
        'exUz': 'O‘n daqiqa o‘qish — ajoyib kundalik odat.',
        'pos': 'ot',
        'ph': '/ˈhæbɪt/',
      },
      {
        'word': 'opportunity',
        'uz': 'imkoniyat',
        'en': 'Learning English opens new global opportunities.',
        'exUz': 'Ingliz tilini o‘rganish yangi global imkoniyatlar ochadi.',
        'pos': 'ot',
        'ph': '/ˌɒpəˈtjuːnəti/',
      },
    ];

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final picked = <VocabCardModel>[];
    for (int i = 0; i < pool.length && picked.length < 5; i++) {
      final item = pool[i];
      if (existingWordsLower.contains(item['word']!.toLowerCase())) continue;
      picked.add(
        VocabCardModel(
          id: 'offline_ai_${topic.id}_${nowMs}_$i',
          word: item['word']!,
          translationUz: item['uz']!,
          exampleEn: item['en']!,
          exampleUz: item['exUz']!,
          book: topic.book,
          topicId: topic.id,
          partOfSpeech: item['pos']!,
          phonetic: item['ph']!,
          isCustom: true,
        ),
      );
    }
    return picked;
  }
}
