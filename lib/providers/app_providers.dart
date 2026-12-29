import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/services/ai_tutor_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/voice_service.dart';
import '../core/utils/sm2_engine.dart';
import '../data/curriculum_seed.dart';
import '../data/models/chat_message_model.dart';
import '../data/models/exercise_models.dart';
import '../data/models/topic_model.dart';
import '../data/models/user_progress_model.dart';
import '../data/models/vocab_card_model.dart';
import '../data/vocab_seed.dart';

const _uuid = Uuid();

String todayDateKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService must be overridden in main.dart');
});

final aiTutorServiceProvider = Provider<AiTutorService>((ref) {
  return AiTutorService();
});

/// Derived curriculum & mission metrics computed from UserProgressState.
class RoadmapMetrics {
  const RoadmapMetrics({
    required this.completedCount,
    required this.currentDay,
    required this.todayTopics,
    required this.completedTodayCount,
    required this.isTodayMissionComplete,
    required this.completedTopicIds,
  });

  final int completedCount;
  final int currentDay;
  final List<TopicModel> todayTopics;
  final int completedTodayCount;
  final bool isTodayMissionComplete;
  final Set<int> completedTopicIds;
}

class UserProgressNotifier extends StateNotifier<UserProgressState> {
  UserProgressNotifier(this._storage) : super(_storage.loadUserProgress()) {
    _ensureTodayActivityInitialized();
  }

  final StorageService _storage;

  /// Holds the day number when a daily mission was JUST completed so UI can show
  /// the celebratory streak modal once.
  int? pendingCelebrationDay;

  void _ensureTodayActivityInitialized() {
    final today = todayDateKey();
    if (!state.activeDates.contains(today)) {
      final updatedDates = {...state.activeDates, today};
      final newStreak = _calculateStreak(updatedDates);
      state = state.copyWith(
        activeDates: updatedDates,
        streakDays: newStreak,
      );
      _storage.saveUserProgress(state);
    }
    VoiceService.instance.initTts(
      accent: state.ttsAccent,
      speed: state.ttsSpeed,
    );
    _syncNotifications();
  }

  int _calculateStreak(Set<String> dates) {
    if (dates.isEmpty) return 1;
    var streak = 0;
    var cursor = DateTime.now();
    while (true) {
      final key = todayDateKey(cursor);
      if (dates.contains(key)) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak == 0 ? 1 : streak;
  }

  RoadmapMetrics computeMetrics([UserProgressState? target]) {
    final s = target ?? state;
    final completedIds = <int>{};
    for (final topic in CurriculumSeed.topics) {
      final tp = s.progressFor(topic.id);
      if (tp.isCompleted(topic.videoIds)) {
        completedIds.add(topic.id);
      }
    }

    var currentDay = CurriculumSeed.totalDays;
    for (var day = 1; day <= CurriculumSeed.totalDays; day++) {
      final dayTopics = CurriculumSeed.byDay(day);
      final allDone = dayTopics.every((t) => completedIds.contains(t.id));
      if (!allDone) {
        currentDay = day;
        break;
      }
    }

    final todayTopics = CurriculumSeed.byDay(currentDay);
    final completedTodayCount =
        todayTopics.where((t) => completedIds.contains(t.id)).length;
    final isTodayComplete =
        todayTopics.isNotEmpty && completedTodayCount == todayTopics.length;

    return RoadmapMetrics(
      completedCount: completedIds.length,
      currentDay: currentDay,
      todayTopics: todayTopics,
      completedTodayCount: completedTodayCount,
      isTodayMissionComplete: isTodayComplete,
      completedTopicIds: completedIds,
    );
  }

  bool isTopicUnlocked(int topicId) {
    if (state.freeExploreMode || topicId <= 1) return true;
    final metrics = computeMetrics();
    if (metrics.completedTopicIds.contains(topicId)) return true;
    final topic = CurriculumSeed.byId(topicId);
    if (topic.day <= metrics.currentDay) return true;
    return metrics.completedTopicIds.contains(topicId - 1);
  }

  Future<void> _persistAndSync({RoadmapMetrics? beforeMetrics}) async {
    final today = todayDateKey();
    final updatedDates = {...state.activeDates, today};
    final streak = _calculateStreak(updatedDates);
    state = state.copyWith(activeDates: updatedDates, streakDays: streak);

    final after = computeMetrics();
    if (beforeMetrics != null) {
      final dayBefore = beforeMetrics.currentDay;
      final beforeTopics = CurriculumSeed.byDay(dayBefore);
      final dayWasDone = beforeTopics
          .every((t) => beforeMetrics.completedTopicIds.contains(t.id));
      final dayNowDone =
          beforeTopics.every((t) => after.completedTopicIds.contains(t.id));

      if (!dayWasDone && dayNowDone && state.celebratedMissionDay != dayBefore) {
        pendingCelebrationDay = dayBefore;
        state = state.copyWith(
          celebratedMissionDay: dayBefore,
          totalXp: state.totalXp + 100, // Daily mission bonus XP!
        );
        await NotificationService.instance.cancelTodayNagging(
          settings: state.reminderSettings,
          currentDay: dayBefore,
          totalTodayCount: beforeTopics.length,
        );
      }
    }

    await _storage.saveUserProgress(state);
    await _syncNotifications();
  }

  Future<void> _syncNotifications() async {
    final m = computeMetrics();
    final todayComplete =
        m.isTodayMissionComplete || state.celebratedMissionDay == m.currentDay;
    await NotificationService.instance.syncSchedule(
      settings: state.reminderSettings,
      isTodayMissionComplete: todayComplete,
      currentDay: m.currentDay,
      completedTodayCount: m.completedTodayCount,
      totalTodayCount: m.todayTopics.length,
    );
  }

  void consumePendingCelebration() {
    pendingCelebrationDay = null;
  }

  Future<void> addXp(int xp) async {
    if (xp <= 0) return;
    state = state.copyWith(totalXp: state.totalXp + xp);
    await _persistAndSync();
  }

  Future<bool> toggleVideoWatched(int topicId, String videoId) async {
    final before = computeMetrics();
    final topic = CurriculumSeed.byId(topicId);
    final current = state.progressFor(topicId);
    final updatedVideos = {...current.watchedVideoIds};
    var added = false;

    if (updatedVideos.contains(videoId)) {
      updatedVideos.remove(videoId);
    } else {
      updatedVideos.add(videoId);
      added = true;
    }

    var updatedTopic = current.copyWith(watchedVideoIds: updatedVideos);
    if (updatedTopic.hasWatchedAllVideos(topic.videoIds) &&
        updatedTopic.completedAt == null &&
        (updatedTopic.vocabCleared ||
            updatedTopic.grammarCleared ||
            updatedTopic.sentenceCleared)) {
      updatedTopic = updatedTopic.copyWith(completedAt: DateTime.now());
    }

    final map = Map<int, TopicProgress>.from(state.topicProgress);
    map[topicId] = updatedTopic;

    state = state.copyWith(
      topicProgress: map,
      totalXp: added ? state.totalXp + 25 : state.totalXp,
    );
    await _persistAndSync(beforeMetrics: before);
    return added;
  }

  Future<void> markPracticeCleared({
    required int topicId,
    bool vocab = false,
    bool grammar = false,
    bool sentence = false,
    int xpReward = 35,
  }) async {
    final before = computeMetrics();
    final topic = CurriculumSeed.byId(topicId);
    final current = state.progressFor(topicId);
    var updated = current.copyWith(
      vocabCleared: vocab ? true : current.vocabCleared,
      grammarCleared: grammar ? true : current.grammarCleared,
      sentenceCleared: sentence ? true : current.sentenceCleared,
    );

    if (updated.hasWatchedAllVideos(topic.videoIds) &&
        updated.completedAt == null) {
      updated = updated.copyWith(completedAt: DateTime.now());
    }

    final map = Map<int, TopicProgress>.from(state.topicProgress);
    map[topicId] = updated;

    state = state.copyWith(
      topicProgress: map,
      totalXp: state.totalXp + xpReward,
    );
    await _persistAndSync(beforeMetrics: before);
  }

  Future<void> toggleTopicCompleted(int topicId) async {
    final before = computeMetrics();
    final topic = CurriculumSeed.byId(topicId);
    final current = state.progressFor(topicId);
    final alreadyDone = current.isCompleted(topic.videoIds);

    final updated = alreadyDone
        ? current.copyWith(
            clearCompletedAt: true,
            watchedVideoIds: {},
          )
        : current.copyWith(
            watchedVideoIds: topic.videoIds.toSet(),
            completedAt: DateTime.now(),
          );

    final map = Map<int, TopicProgress>.from(state.topicProgress);
    map[topicId] = updated;

    state = state.copyWith(
      topicProgress: map,
      totalXp: alreadyDone ? state.totalXp : state.totalXp + 50,
    );
    await _persistAndSync(beforeMetrics: before);
  }

  Future<void> saveTopicNote(int topicId, String note) async {
    final current = state.progressFor(topicId);
    if (current.notes == note) return;
    final map = Map<int, TopicProgress>.from(state.topicProgress);
    map[topicId] = current.copyWith(notes: note);
    state = state.copyWith(topicProgress: map);
    await _storage.saveUserProgress(state);
  }

  Future<void> markReadingCompleted(String readingId, int topicId) async {
    final before = computeMetrics();
    final alreadyDone = state.completedReadingIds.contains(readingId);
    final updatedIds = {...state.completedReadingIds, readingId};
    final currentTp = state.progressFor(topicId);
    final map = Map<int, TopicProgress>.from(state.topicProgress);
    map[topicId] = currentTp.copyWith(vocabCleared: true);

    state = state.copyWith(
      completedReadingIds: updatedIds,
      topicProgress: map,
      totalXp: alreadyDone ? state.totalXp : state.totalXp + 30,
    );
    await _persistAndSync(beforeMetrics: before);
  }

  Future<void> ratePortfolioItem(String itemId, int rating) async {
    final clamped = rating.clamp(1, 4);
    final isFirst = !state.portfolioRatings.containsKey(itemId);
    final nextRatings = Map<String, int>.from(state.portfolioRatings);
    nextRatings[itemId] = clamped;
    state = state.copyWith(
      portfolioRatings: nextRatings,
      totalXp: isFirst ? state.totalXp + 5 : state.totalXp,
    );
    await _storage.saveUserProgress(state);
  }

  Future<void> setFreeExploreMode(bool enabled) async {
    state = state.copyWith(freeExploreMode: enabled);
    await _storage.saveUserProgress(state);
  }

  Future<void> setDarkMode(bool dark) async {
    state = state.copyWith(isDarkMode: dark);
    await _storage.saveUserProgress(state);
  }

  Future<void> setGeminiApiKey(String apiKey) async {
    state = state.copyWith(geminiApiKey: apiKey.trim());
    await _storage.saveUserProgress(state);
  }

  Future<void> setTtsAccent(String accent) async {
    state = state.copyWith(ttsAccent: accent);
    await VoiceService.instance.setAccent(accent);
    await _storage.saveUserProgress(state);
  }

  Future<void> setTtsSpeed(double speed) async {
    final clamped = speed.clamp(0.55, 1.10);
    state = state.copyWith(ttsSpeed: clamped);
    await VoiceService.instance.setSpeed(clamped);
    await _storage.saveUserProgress(state);
  }

  Future<void> updateReminderSettings(ReminderSettings settings) async {
    state = state.copyWith(reminderSettings: settings);
    await _storage.saveUserProgress(state);
    await _syncNotifications();
  }

  Future<void> markProactiveGreetedToday() async {
    final today = todayDateKey();
    if (state.lastProactiveDate == today) return;
    state = state.copyWith(lastProactiveDate: today);
    await _storage.saveUserProgress(state);
  }
}

final userProgressProvider =
    StateNotifierProvider<UserProgressNotifier, UserProgressState>((ref) {
  return UserProgressNotifier(ref.watch(storageServiceProvider));
});

final roadmapMetricsProvider = Provider<RoadmapMetrics>((ref) {
  final state = ref.watch(userProgressProvider);
  final notifier = ref.read(userProgressProvider.notifier);
  return notifier.computeMetrics(state);
});

// ==================== MISTAKE BANK ====================

class MistakeBankNotifier extends StateNotifier<List<MistakeItem>> {
  MistakeBankNotifier(this._storage) : super(_storage.loadMistakes());

  final StorageService _storage;

  Future<void> addMistake({
    required MistakeCategory category,
    required int topicId,
    required String prompt,
    required String correctAnswer,
    required String userAnswer,
    required String explanationUz,
  }) async {
    final exists = state.any(
      (m) =>
          m.prompt.toLowerCase() == prompt.toLowerCase() &&
          m.correctAnswer.toLowerCase() == correctAnswer.toLowerCase(),
    );
    if (exists) return;

    final item = MistakeItem(
      id: _uuid.v4(),
      category: category,
      topicId: topicId,
      prompt: prompt,
      correctAnswer: correctAnswer,
      userAnswer: userAnswer,
      explanationUz: explanationUz,
      createdAt: DateTime.now(),
    );
    state = [item, ...state];
    await _storage.saveMistakes(state);
  }

  Future<void> removeMistake(String id) async {
    state = state.where((m) => m.id != id).toList();
    await _storage.saveMistakes(state);
  }

  Future<void> clearAll() async {
    state = const [];
    await _storage.saveMistakes(state);
  }
}

final mistakeBankProvider =
    StateNotifierProvider<MistakeBankNotifier, List<MistakeItem>>((ref) {
  return MistakeBankNotifier(ref.watch(storageServiceProvider));
});

// ==================== VOCABULARY SM-2 DECK ====================

class VocabNotifier extends StateNotifier<List<VocabCardModel>> {
  VocabNotifier(this._storage, this._ref) : super(_loadInitial(_storage));

  final StorageService _storage;
  final Ref _ref;

  static List<VocabCardModel> _loadInitial(StorageService storage) {
    final seeded = VocabSeed.buildInitialDeck();
    final saved = storage.loadVocabCards();
    if (saved != null && saved.isNotEmpty) {
      // Auto-merge newly added Headway 5e seed words without losing SM-2 progress.
      final existingIds = saved.map((c) => c.id).toSet();
      final existingKeys =
          saved.map((c) => '${c.word.toLowerCase()}__${c.book}').toSet();
      final additions = seeded.where((c) {
        return !existingIds.contains(c.id) &&
            !existingKeys.contains('${c.word.toLowerCase()}__${c.book}');
      }).toList();
      if (additions.isNotEmpty) {
        final merged = [...saved, ...additions];
        storage.saveVocabCards(merged);
        return merged;
      }
      return saved;
    }
    storage.saveVocabCards(seeded);
    return seeded;
  }

  /// Applies SM-2 review rating (quality 0..5).
  /// quality >= 3 -> remembered; quality < 3 -> forgot (also adds to Mistake Bank).
  Future<void> reviewCard(String cardId, int quality) async {
    final index = state.indexWhere((c) => c.id == cardId);
    if (index == -1) return;

    final card = state[index];
    final sm2 = Sm2Engine.review(
      quality: quality,
      repetitions: card.repetitions,
      intervalDays: card.intervalDays,
      easeFactor: card.easeFactor,
    );

    final updated = card.copyWith(
      repetitions: sm2.repetitions,
      intervalDays: sm2.intervalDays,
      easeFactor: sm2.easeFactor,
      nextReviewAt: sm2.nextReviewDate,
      timesCorrect: quality >= 3 ? card.timesCorrect + 1 : card.timesCorrect,
      timesWrong: quality < 3 ? card.timesWrong + 1 : card.timesWrong,
    );

    final nextList = [...state];
    nextList[index] = updated;
    state = nextList;
    await _storage.saveVocabCards(state);

    if (quality >= 3) {
      await _ref.read(userProgressProvider.notifier).addXp(8);
    } else {
      await _ref.read(mistakeBankProvider.notifier).addMistake(
            category: MistakeCategory.vocab,
            topicId: card.topicId,
            prompt: "${card.word} — o'zbekcha tarjimasi nima?",
            correctAnswer: card.translationUz,
            userAnswer: 'Yana takrorlash kerak',
            explanationUz:
                'Namuna: "${card.exampleEn}" (${card.exampleUz})',
          );
    }
  }

  Future<void> addCustomWord({
    required String word,
    required String translationUz,
    required String exampleEn,
    required String exampleUz,
    required int book,
    required int topicId,
    String partOfSpeech = "so'z",
    String phonetic = '',
  }) async {
    final card = VocabCardModel(
      id: 'custom_${_uuid.v4()}',
      word: word.trim(),
      translationUz: translationUz.trim(),
      exampleEn: exampleEn.trim(),
      exampleUz: exampleUz.trim(),
      book: book,
      topicId: topicId,
      partOfSpeech: partOfSpeech,
      phonetic: phonetic.trim(),
      isCustom: true,
    );
    state = [card, ...state];
    await _storage.saveVocabCards(state);
    await _ref.read(userProgressProvider.notifier).addXp(10);
  }

  Future<int> generateAiWordsForTopic(TopicModel topic) async {
    final existingLower = state.map((c) => c.word.toLowerCase()).toSet();
    final apiKey = _ref.read(userProgressProvider).geminiApiKey;
    final generated = await _ref.read(aiTutorServiceProvider).generateTopicVocab(
          topic: topic,
          savedApiKey: apiKey,
          existingWordsLower: existingLower,
        );
    if (generated.isEmpty) return 0;
    state = [...generated, ...state];
    await _storage.saveVocabCards(state);
    return generated.length;
  }

  Future<void> deleteCustomWord(String id) async {
    state = state.where((c) => !(c.id == id && c.isCustom)).toList();
    await _storage.saveVocabCards(state);
  }
}

final vocabProvider =
    StateNotifierProvider<VocabNotifier, List<VocabCardModel>>((ref) {
  return VocabNotifier(ref.watch(storageServiceProvider), ref);
});

// ==================== AI TUTOR CHAT ====================

class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.mode = AiChatMode.tutor,
    this.roleplayScenario,
    this.focusedTopicId,
    this.isSending = false,
  });

  final List<AiChatMessage> messages;
  final AiChatMode mode;
  final RoleplayScenario? roleplayScenario;
  final int? focusedTopicId;
  final bool isSending;

  AiChatState copyWith({
    List<AiChatMessage>? messages,
    AiChatMode? mode,
    RoleplayScenario? roleplayScenario,
    int? focusedTopicId,
    bool clearFocusedTopic = false,
    bool? isSending,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      mode: mode ?? this.mode,
      roleplayScenario: roleplayScenario ?? this.roleplayScenario,
      focusedTopicId:
          clearFocusedTopic ? null : (focusedTopicId ?? this.focusedTopicId),
      isSending: isSending ?? this.isSending,
    );
  }
}

class AiChatNotifier extends StateNotifier<AiChatState> {
  AiChatNotifier(this._storage, this._ref)
      : super(
          AiChatState(
            messages: _storage.loadChatHistory(),
            roleplayScenario: AiTutorService.roleplayScenarios.first,
          ),
        );

  final StorageService _storage;
  final Ref _ref;

  TutorLearningContext _buildContext({
    AiChatMode? modeOverride,
    RoleplayScenario? scenarioOverride,
    int? topicIdOverride,
  }) {
    final metrics = _ref.read(roadmapMetricsProvider);
    final mistakes = _ref.read(mistakeBankProvider);
    final focusId = topicIdOverride ?? state.focusedTopicId;
    final activeTopics = focusId != null
        ? [CurriculumSeed.byId(focusId), ...metrics.todayTopics]
        : metrics.todayTopics;

    return TutorLearningContext(
      currentDay: metrics.currentDay,
      activeTopics: activeTopics,
      completedCount: metrics.completedCount,
      totalTopics: CurriculumSeed.totalTopics,
      recentMistakes: mistakes,
      mode: modeOverride ?? state.mode,
      roleplayScenario: scenarioOverride ??
          state.roleplayScenario ??
          AiTutorService.roleplayScenarios.first,
    );
  }

  /// Automatically initiates a proactive daily greeting once per day or on first open.
  Future<void> ensureProactiveDailyCheckIn() async {
    final progress = _ref.read(userProgressProvider);
    final today = todayDateKey();
    if (state.messages.isEmpty || progress.lastProactiveDate != today) {
      final ctx = _buildContext();
      final greeting = _ref.read(aiTutorServiceProvider).buildProactiveGreeting(
            context: ctx,
            id: _uuid.v4(),
          );
      state = state.copyWith(messages: [...state.messages, greeting]);
      await _storage.saveChatHistory(state.messages);
      await _ref
          .read(userProgressProvider.notifier)
          .markProactiveGreetedToday();
    }
  }

  Future<void> setMode(AiChatMode mode) async {
    if (state.mode == mode) return;
    state = state.copyWith(mode: mode);
    await startNewPractice(mode: mode);
  }

  Future<void> selectRoleplayScenario(RoleplayScenario scenario) async {
    state = state.copyWith(
      mode: AiChatMode.roleplay,
      roleplayScenario: scenario,
    );
    await startNewPractice(mode: AiChatMode.roleplay, scenario: scenario);
  }

  Future<void> startNewPractice({
    AiChatMode? mode,
    RoleplayScenario? scenario,
    int? topicId,
  }) async {
    final targetMode = mode ?? state.mode;
    final targetScenario = scenario ??
        state.roleplayScenario ??
        AiTutorService.roleplayScenarios.first;
    state = state.copyWith(
      mode: targetMode,
      roleplayScenario: targetScenario,
      focusedTopicId: topicId ?? state.focusedTopicId,
    );

    final ctx = _buildContext(
      modeOverride: targetMode,
      scenarioOverride: targetScenario,
      topicIdOverride: topicId,
    );
    final greeting = _ref.read(aiTutorServiceProvider).buildProactiveGreeting(
          context: ctx,
          id: _uuid.v4(),
        );

    state = state.copyWith(messages: [...state.messages, greeting]);
    await _storage.saveChatHistory(state.messages);
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || state.isSending) return;

    final userMsg = AiChatMessage(
      id: _uuid.v4(),
      isUser: true,
      text: text,
      timestamp: DateTime.now(),
      mode: state.mode,
    );

    final historyBefore = [...state.messages];
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isSending: true,
    );
    await _storage.saveChatHistory(state.messages);

    final ctx = _buildContext();
    final apiKey = _ref.read(userProgressProvider).geminiApiKey;
    final reply = await _ref.read(aiTutorServiceProvider).sendMessage(
          userMessage: text,
          context: ctx,
          history: historyBefore,
          savedApiKey: apiKey,
        );

    final aiMsg = AiChatMessage(
      id: _uuid.v4(),
      isUser: false,
      text: reply.text,
      timestamp: DateTime.now(),
      mode: state.mode,
      englishSpeechText: reply.englishSpeechText,
    );

    state = state.copyWith(
      messages: [...state.messages, aiMsg],
      isSending: false,
    );
    await _storage.saveChatHistory(state.messages);
    await _ref.read(userProgressProvider.notifier).addXp(10);
  }

  Future<void> clearChat() async {
    state = state.copyWith(messages: const []);
    await _storage.saveChatHistory(const []);
    await startNewPractice();
  }
}

final aiChatProvider =
    StateNotifierProvider<AiChatNotifier, AiChatState>((ref) {
  return AiChatNotifier(ref.watch(storageServiceProvider), ref);
});
