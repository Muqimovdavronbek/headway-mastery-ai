import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/curriculum_seed.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/exercise_models.dart';
import '../../data/models/topic_model.dart';
import '../../data/models/vocab_card_model.dart';
import '../../data/vocab_seed.dart';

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

  List<Map<String, dynamic>> _buildValidGeminiContents(
    List<AiChatMessage> history,
    String userMessage,
  ) {
    final recent =
        history.length > 10 ? history.sublist(history.length - 10) : history;
    final firstUserIdx = recent.indexWhere((m) => m.isUser);
    final trimmedHistory =
        firstUserIdx == -1 ? <AiChatMessage>[] : recent.sublist(firstUserIdx);

    final turns = <Map<String, dynamic>>[];
    for (final msg in trimmedHistory) {
      final role = msg.isUser ? 'user' : 'model';
      final text = msg.text.trim();
      if (text.isEmpty) continue;
      if (turns.isNotEmpty && turns.last['role'] == role) {
        final parts = turns.last['parts'] as List<dynamic>;
        final first = parts.first as Map<String, dynamic>;
        first['text'] = '${first['text']}\n\n$text';
      } else {
        turns.add({
          'role': role,
          'parts': [
            {'text': text},
          ],
        });
      }
    }

    if (turns.isNotEmpty && turns.last['role'] == 'user') {
      final parts = turns.last['parts'] as List<dynamic>;
      final first = parts.first as Map<String, dynamic>;
      first['text'] = '${first['text']}\n\n$userMessage';
    } else {
      turns.add({
        'role': 'user',
        'parts': [
          {'text': userMessage},
        ],
      });
    }
    return turns;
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
      return _offlineTutorReply(
        userMessage: userMessage,
        context: context,
        history: history,
      );
    }

    final systemPrompt = _buildSystemPrompt(context);
    final contents = _buildValidGeminiContents(history, userMessage);

    // Current live Gemini models (no deprecated sampling params like temperature!)
    const models = [
      'gemini-3.5-flash-lite',
      'gemini-3.8-flash',
      'gemini-3.6-flash',
      'gemini-2.5-flash',
    ];
    int lastStatus = 0;
    String lastErr = '';

    for (final model in models) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
        );
        final response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode({
                'systemInstruction': {
                  'parts': [
                    {'text': systemPrompt},
                  ],
                },
                'contents': contents,
                'generationConfig': {
                  'maxOutputTokens': 900,
                },
              }),
            )
            .timeout(const Duration(seconds: 20));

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
        } else {
          lastStatus = response.statusCode;
          try {
            final errData = jsonDecode(response.body) as Map<String, dynamic>;
            lastErr = errData['error']?['message']?.toString() ??
                'HTTP ${response.statusCode}';
          } catch (_) {
            lastErr = 'HTTP ${response.statusCode}';
          }
          if (lastStatus == 401 ||
              lastStatus == 403 ||
              (lastStatus == 400 &&
                  lastErr.toLowerCase().contains('api key'))) {
            break;
          }
        }
      } catch (e) {
        lastErr = e.toString();
      }
    }

    final fallback = _offlineTutorReply(
      userMessage: userMessage,
      context: context,
      history: history,
    );
    final reasonUz = (lastStatus == 401 ||
            lastStatus == 403 ||
            lastErr.toLowerCase().contains('api key'))
        ? 'Gemini API kaliti noto‘g‘ri yoki faol emas — Profil bo‘limidan tekshiring.'
        : lastStatus == 429
            ? 'Gemini API limiti vaqtincha tugagan (birozdan so‘ng qayta urinib ko‘ring).'
            : 'Gemini serveriga ulanib bo‘lmadi (internet aloqasini tekshiring).';

    return AiTutorReply(
      text:
          '⚠️ *$reasonUz Hozircha ichki aqlli Ustoz javob bermoqda:*\n\n${fallback.text}',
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
      const vocabModels = ['gemini-3.5-flash-lite', 'gemini-3.8-flash', 'gemini-2.5-flash'];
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
                      'role': 'user',
                      'parts': [
                        {'text': prompt},
                      ],
                    },
                  ],
                  'generationConfig': {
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
    List<AiChatMessage> history = const [],
  }) {
    final trimmed = userMessage.trim();
    final lower = trimmed.toLowerCase();
    final primary = context.activeTopics.isNotEmpty
        ? context.activeTopics.first
        : CurriculumSeed.topics.first;
    final topicTitle = primary.titleUz;
    final userTurnCount = history.where((m) => m.isUser).length;

    if (context.mode == AiChatMode.roleplay) {
      final scenario = context.roleplayScenario ?? roleplayScenarios.first;
      const roleplayTurns = {
        'cafe': [
          'Great choice! Would you like anything to eat with that, such as a croissant or a sandwich?',
          'Certainly! Would you like it hot or iced, and what size — regular or large?',
          'Sure thing! Your order comes to £6.50. Would you like to pay by card or cash?',
          'Thank you very much! Please take a seat, and we will bring it right over.',
        ],
        'directions': [
          'Go straight ahead for two blocks, then turn left at the traffic lights. Are you walking or taking the bus?',
          'It is only about a five-minute walk from here. You will see a big library on your right.',
          'Yes, exactly! Cross the street right after the library and the entrance is in front of you.',
          'You are very welcome! Enjoy your time in the city!',
        ],
        'interview': [
          'That sounds impressive! Can you tell me about a challenging problem you solved recently?',
          'Great approach! How do you usually handle tight deadlines or teamwork?',
          'Very clear answer. Where do you see yourself growing over the next two years?',
          'Thank you for sharing! Do you have any questions for me about the team?',
        ],
        'travel': [
          'Thank you. How long are you planning to stay, and where will you be staying?',
          'Wonderful! Is this your first time visiting the United Kingdom?',
          'Everything looks in order. Here is your passport back — gate B12 is down the hall to your left.',
          'Safe travels and enjoy your stay in London!',
        ],
        'startup': [
          'Interesting! Who are your target users and what makes your product different?',
          'Nice! What tech stack are you using to build and scale it?',
          'Smart architecture. What is the next big milestone you want to achieve this month?',
          'Awesome vision! Wishing you and your team huge success with the launch!',
        ],
      };
      final turns = roleplayTurns[scenario.id] ?? roleplayTurns['cafe']!;
      final enReply = turns[userTurnCount % turns.length];
      final polished = _quickGrammarPolish(trimmed);
      final tip = polished.toLowerCase() != trimmed.toLowerCase()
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
      final bookExamples = CurriculumSeed.byBook(primary.book)
          .expand((t) => t.examples)
          .toList();
      final nextEx = bookExamples.isNotEmpty
          ? bookExamples[(userTurnCount + 1) % bookExamples.length]
          : const TopicExample(
              en: 'I study English every morning.',
              uz: 'Men har kuni ertalab ingliz tilini o‘rganaman.',
            );
      return AiTutorReply(
        text:
            '🎯 **Ball: $score/10**\n'
            "✅ To'g'ri variant: **$polished**\n"
            "💡 Izoh: So'z tartibi va fe'l shakliga e'tibor bering. Bugungi mavzu: *$topicTitle*.\n\n"
            '➡️ Keyingi gapni tarjima qiling:\n🇺🇿 **"${nextEx.uz}"**',
        englishSpeechText: nextEx.en,
        usedLiveGemini: false,
      );
    }

    // Tutor mode: help intent ("yordam", "yordam kerak", "help")
    if (RegExp(r"\b(yordam|help|qanday ishlaydi|nima qila olasan|ko['‘’]mak)\b",
            caseSensitive: false)
        .hasMatch(lower)) {
      return const AiTutorReply(
        text:
            'Albatta, jon deb yordam beraman! 🤝 Mana hozir men bilan nimalar qilishingiz mumkin:\n\n'
            '1️⃣ **Inglizcha gap tekshirish:** menga inglizcha gap yozing — xatosini topib tushuntiraman.\n'
            '2️⃣ **Grammatika qoidasi:** istalgan mavzuni so‘rang (masalan: *"Past Simple qoidasi"* yoki *"bugungi mavzu"*).\n'
            '3️⃣ **Lug‘at tarjimasi:** so‘z yozing (masalan: *"engineer tarjimasi"*).\n'
            '4️⃣ **Suhbat va Tarjima:** yuqoridan **Suhbat** yoki **Tezkor Tarjima** rejimiga o‘ting.\n\n'
            '🔑 *Eslatma: To‘liq jonli Gemini AI uchun Profil → Gemini AI API Kaliti bo‘limidan bepul kalit ulang!*',
        englishSpeechText: 'Hello! How can I help you practice English today?',
        usedLiveGemini: false,
      );
    }

    // Tutor mode: greetings
    if (RegExp(r'^(salom|assalomu? alaykum|hello|hi|hey|qalaysan|qalaysiz)[\s!.?]*$',
            caseSensitive: false)
        .hasMatch(lower)) {
      final sample = primary.examples.isNotEmpty
          ? primary.examples.first.en
          : 'I am learning English today.';
      return AiTutorReply(
        text:
            'Salom! Yaxshimisiz? 😊 Bugun **${context.currentDay}-kun**: *$topicTitle* (${primary.unitTag}) mavzusidamiz.\n\n'
            'Menga ingliz tilida 1 ta gap yozing — xatolarini tekshirib beraman! Yoki *"bugungi mavzu"* deb yozing.\n\n'
            '🗣️ **Namuna:** "$sample"',
        englishSpeechText: 'Hello! $sample',
        usedLiveGemini: false,
      );
    }

    // Tutor mode: short vague / confused words ("nima", "yo'q", "tushunmadim")
    if (RegExp(r"^(nima|nimaga|nega|qanaqa|yo['‘’]q|tushunmadim|bilmayman|hm+|\?+)[\s!.?]*$",
            caseSensitive: false)
        .hasMatch(lower)) {
      return AiTutorReply(
        text:
            'Hechqisi yo‘q, birga o‘rganamiz! 😊 Aynan nimada qiynalyapsiz?\n\n'
            '• **"bugungi mavzu"** deb yozing — *$topicTitle* qoidasini sodda tushuntirib beraman.\n'
            '• **"yordam"** deb yozing — barcha imkoniyatlarni ko‘rsataman.\n'
            '• Yoki ingliz tilida oddiy 1 ta gap yozing (masalan: *"I am a student."*), tekshirib beraman!',
        englishSpeechText: 'No worries! Let us practice step by step.',
        usedLiveGemini: false,
      );
    }

    // Tutor mode: thanks
    if (RegExp(r'^(rahmat|katta rahmat|tashakkur|thanks|thank you)[\s!.?]*$',
            caseSensitive: false)
        .hasMatch(lower)) {
      return const AiTutorReply(
        text:
            'Arzimaydi! 😊 Har kuni oz-ozdan mashq qilsangiz, 25 kunda katta natija ko‘rasiz.\n\n'
            '🗣️ **Davom etamizmi?** Try writing one English sentence about your day!',
        englishSpeechText:
            'You are welcome! Try writing one English sentence about your day.',
        usedLiveGemini: false,
      );
    }

    // Tutor mode: vocab lookup
    if (RegExp(r"tarjima|nima degani|meaning|translate", caseSensitive: false)
            .hasMatch(lower) ||
        trimmed.split(RegExp(r'\s+')).length == 1) {
      final cleanWord = lower
          .replaceAll(RegExp(r'["?!.,]'), ' ')
          .replaceAll(
              RegExp(r'\b(tarjima|tarjimasi|nima|degani|meaning|translate)\b'),
              ' ')
          .trim();
      if (cleanWord.length >= 3) {
        final deck = VocabSeed.buildInitialDeck();
        final found = deck.where(
          (v) => v.word.toLowerCase() == cleanWord,
        );
        if (found.isNotEmpty) {
          final card = found.first;
          return AiTutorReply(
            text:
                '📘 **Lug‘at:** **${card.word}** ${card.phonetic} *(${card.partOfSpeech})*\n'
                '🇺🇿 **Tarjimasi:** ${card.translationUz}\n\n'
                '✅ **Misol:** ${card.exampleEn}\n'
                '💡 *(${card.exampleUz})*\n\n'
                '🗣️ **Mashq:** Can you write your own sentence using "${card.word}"?',
            englishSpeechText: '${card.word}. ${card.exampleEn}',
            usedLiveGemini: false,
          );
        }
      }
    }

    // Tutor mode: explicit grammar topic or "bugungi mavzu"
    if (RegExp(r'bugungi mavzu|shu mavzu', caseSensitive: false).hasMatch(lower)) {
      final formulas = primary.formulas.map((f) => '• $f').join('\n');
      final ex = primary.examples.isNotEmpty ? primary.examples.first : null;
      final exBlock = ex != null ? '\n✅ **Misol:** ${ex.en}\n🇺🇿 *${ex.uz}*' : '';
      return AiTutorReply(
        text:
            '📚 **Bugungi mavzu: ${primary.titleUz}** (${primary.unitTag})\n\n'
            '💡 **Tushuntirish:** ${primary.grammarSummaryUz}\n\n'
            '**Formulalar:**\n$formulas$exBlock\n\n'
            '🗣️ **Mashq:** Now try making your own sentence using this rule!',
        englishSpeechText:
            ex != null ? ex.en : 'Now try making your own sentence using this rule.',
        usedLiveGemini: false,
      );
    }

    // Tutor mode: free-form Uzbek message when offline
    if (_looksUzbek(trimmed)) {
      return const AiTutorReply(
        text:
            'Tushundim! Hozir **Oflayn Ustoz** rejimi faol — u inglizcha gaplarni tekshirish va grammatika qoidalarini ko‘rsatishga moslangan.\n\n'
            '🔑 **Haqiqiy jonli Gemini AI** bilan erkin suhbatlashish uchun Profil → Gemini AI API Kaliti bo‘limidan bepul kalit ulang!\n\n'
            '💡 Hozircha menga inglizcha gap yozing yoki *"bugungi mavzu"* / *"yordam"* deb yozing.',
        englishSpeechText:
            'Connect your free Gemini API key in Profile for full live AI conversations!',
        usedLiveGemini: false,
      );
    }

    // Tutor mode offline English analysis with rotating follow-ups
    final polished = _quickGrammarPolish(trimmed);
    final hasChange =
        polished.toLowerCase() != trimmed.toLowerCase() && trimmed.isNotEmpty;
    final analysis = hasChange
        ? "Kichik grammatik tuzatish kiritildi: bosh harf, 'to be' yoki fe'l shakli moslashtirildi. Bugungi qoida ($topicTitle): ${primary.grammarSummaryUz}"
        : "Barakalla! Gap grammatik jihatdan yaxshi tuzildi. Bugungi mavzu ($topicTitle) formulasi: ${primary.formulas.isNotEmpty ? primary.formulas.first : 'Subject + Verb + Object'}.";

    const followUps = [
      'Great! Now can you turn that sentence into a question?',
      'Nice work! Can you write a negative version of that sentence?',
      'Well done! How would you say that in the past tense?',
      'Good job! Can you add a time expression like every day or yesterday?',
      'Awesome! Try making one more sentence about your daily routine.',
    ];
    final followUpEn = followUps[userTurnCount % followUps.length];

    return AiTutorReply(
      text:
          "✅ **To'g'ri variant:** $polished\n\n"
          '💡 **Xato tahlili:** $analysis\n\n'
          '🗣️ **Davom ettirish savoli:** $followUpEn',
      englishSpeechText: '$polished $followUpEn',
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
