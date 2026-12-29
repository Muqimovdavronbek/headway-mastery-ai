/// Progress state for a single topic (1..74).
class TopicProgress {
  const TopicProgress({
    required this.topicId,
    this.watchedVideoIds = const {},
    this.vocabCleared = false,
    this.grammarCleared = false,
    this.sentenceCleared = false,
    this.notes = '',
    this.completedAt,
  });

  final int topicId;
  final Set<String> watchedVideoIds;
  final bool vocabCleared;
  final bool grammarCleared;
  final bool sentenceCleared;
  final String notes;
  final DateTime? completedAt;

  bool hasWatchedAllVideos(List<String> topicVideoIds) {
    if (topicVideoIds.isEmpty) return true;
    return topicVideoIds.every(watchedVideoIds.contains);
  }

  /// Star count (0..3):
  /// 1 = at least one video watched (or all watched)
  /// 2 = vocab cleared
  /// 3 = grammar or sentence cleared
  int starCount(List<String> topicVideoIds) {
    int stars = 0;
    if (watchedVideoIds.isNotEmpty) stars++;
    if (vocabCleared) stars++;
    if (grammarCleared || sentenceCleared) stars++;
    return stars;
  }

  /// A topic is completed when all its videos are watched OR at least 2 stars
  /// are earned (e.g., watched video + completed practice).
  bool isCompleted(List<String> topicVideoIds) {
    if (completedAt != null) return true;
    return hasWatchedAllVideos(topicVideoIds) &&
        (vocabCleared || grammarCleared || sentenceCleared);
  }

  TopicProgress copyWith({
    Set<String>? watchedVideoIds,
    bool? vocabCleared,
    bool? grammarCleared,
    bool? sentenceCleared,
    String? notes,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TopicProgress(
      topicId: topicId,
      watchedVideoIds: watchedVideoIds ?? this.watchedVideoIds,
      vocabCleared: vocabCleared ?? this.vocabCleared,
      grammarCleared: grammarCleared ?? this.grammarCleared,
      sentenceCleared: sentenceCleared ?? this.sentenceCleared,
      notes: notes ?? this.notes,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'topicId': topicId,
        'watchedVideoIds': watchedVideoIds.toList(),
        'vocabCleared': vocabCleared,
        'grammarCleared': grammarCleared,
        'sentenceCleared': sentenceCleared,
        'notes': notes,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TopicProgress.fromJson(Map<String, dynamic> json) {
    return TopicProgress(
      topicId: (json['topicId'] as num).toInt(),
      watchedVideoIds: (json['watchedVideoIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toSet(),
      vocabCleared: json['vocabCleared'] as bool? ?? false,
      grammarCleared: json['grammarCleared'] as bool? ?? false,
      sentenceCleared: json['sentenceCleared'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}

/// Customizable daily notification schedule and nagging logic.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = true,
    this.persistentNaggingEnabled = true,
    this.morningHour = 8,
    this.morningMinute = 0,
    this.middayHour = 13,
    this.middayMinute = 0,
    this.eveningHour = 18,
    this.eveningMinute = 0,
    this.reviewHour = 20,
    this.reviewMinute = 30,
  });

  final bool enabled;
  final bool persistentNaggingEnabled;
  final int morningHour;
  final int morningMinute;
  final int middayHour;
  final int middayMinute;
  final int eveningHour;
  final int eveningMinute;
  final int reviewHour;
  final int reviewMinute;

  ReminderSettings copyWith({
    bool? enabled,
    bool? persistentNaggingEnabled,
    int? morningHour,
    int? morningMinute,
    int? middayHour,
    int? middayMinute,
    int? eveningHour,
    int? eveningMinute,
    int? reviewHour,
    int? reviewMinute,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      persistentNaggingEnabled:
          persistentNaggingEnabled ?? this.persistentNaggingEnabled,
      morningHour: morningHour ?? this.morningHour,
      morningMinute: morningMinute ?? this.morningMinute,
      middayHour: middayHour ?? this.middayHour,
      middayMinute: middayMinute ?? this.middayMinute,
      eveningHour: eveningHour ?? this.eveningHour,
      eveningMinute: eveningMinute ?? this.eveningMinute,
      reviewHour: reviewHour ?? this.reviewHour,
      reviewMinute: reviewMinute ?? this.reviewMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'persistentNaggingEnabled': persistentNaggingEnabled,
        'morningHour': morningHour,
        'morningMinute': morningMinute,
        'middayHour': middayHour,
        'middayMinute': middayMinute,
        'eveningHour': eveningHour,
        'eveningMinute': eveningMinute,
        'reviewHour': reviewHour,
        'reviewMinute': reviewMinute,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      enabled: json['enabled'] as bool? ?? true,
      persistentNaggingEnabled:
          json['persistentNaggingEnabled'] as bool? ?? true,
      morningHour: (json['morningHour'] as num?)?.toInt() ?? 8,
      morningMinute: (json['morningMinute'] as num?)?.toInt() ?? 0,
      middayHour: (json['middayHour'] as num?)?.toInt() ?? 13,
      middayMinute: (json['middayMinute'] as num?)?.toInt() ?? 0,
      eveningHour: (json['eveningHour'] as num?)?.toInt() ?? 18,
      eveningMinute: (json['eveningMinute'] as num?)?.toInt() ?? 0,
      reviewHour: (json['reviewHour'] as num?)?.toInt() ?? 20,
      reviewMinute: (json['reviewMinute'] as num?)?.toInt() ?? 30,
    );
  }
}

/// Top-level user progress, preferences, streaks, and settings state.
class UserProgressState {
  const UserProgressState({
    this.totalXp = 0,
    this.streakDays = 1,
    this.activeDates = const {},
    this.topicProgress = const {},
    this.freeExploreMode = false,
    this.isDarkMode = true,
    this.geminiApiKey = '',
    this.ttsAccent = 'en-GB',
    this.ttsSpeed = 0.80,
    this.reminderSettings = const ReminderSettings(),
    this.lastProactiveDate = '',
    this.celebratedMissionDay = 0,
    this.completedReadingIds = const {},
    this.portfolioRatings = const {},
  });

  final int totalXp;
  final int streakDays;
  final Set<String> activeDates; // yyyy-MM-dd
  final Map<int, TopicProgress> topicProgress;
  final bool freeExploreMode;
  final bool isDarkMode;
  final String geminiApiKey;
  final String ttsAccent; // 'en-GB' or 'en-US'
  final double ttsSpeed; // 0.65 (Sekin), 0.80 (O'rtacha), 0.95 (Tabiiy)
  final ReminderSettings reminderSettings;
  final String lastProactiveDate; // yyyy-MM-dd
  final int celebratedMissionDay;
  final Set<String> completedReadingIds;
  final Map<String, int> portfolioRatings;

  TopicProgress progressFor(int topicId) =>
      topicProgress[topicId] ?? TopicProgress(topicId: topicId);

  UserProgressState copyWith({
    int? totalXp,
    int? streakDays,
    Set<String>? activeDates,
    Map<int, TopicProgress>? topicProgress,
    bool? freeExploreMode,
    bool? isDarkMode,
    String? geminiApiKey,
    String? ttsAccent,
    double? ttsSpeed,
    ReminderSettings? reminderSettings,
    String? lastProactiveDate,
    int? celebratedMissionDay,
    Set<String>? completedReadingIds,
    Map<String, int>? portfolioRatings,
  }) {
    return UserProgressState(
      totalXp: totalXp ?? this.totalXp,
      streakDays: streakDays ?? this.streakDays,
      activeDates: activeDates ?? this.activeDates,
      topicProgress: topicProgress ?? this.topicProgress,
      freeExploreMode: freeExploreMode ?? this.freeExploreMode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
      ttsAccent: ttsAccent ?? this.ttsAccent,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
      reminderSettings: reminderSettings ?? this.reminderSettings,
      lastProactiveDate: lastProactiveDate ?? this.lastProactiveDate,
      celebratedMissionDay: celebratedMissionDay ?? this.celebratedMissionDay,
      completedReadingIds: completedReadingIds ?? this.completedReadingIds,
      portfolioRatings: portfolioRatings ?? this.portfolioRatings,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalXp': totalXp,
        'streakDays': streakDays,
        'activeDates': activeDates.toList(),
        'topicProgress': topicProgress.map(
          (key, value) => MapEntry(key.toString(), value.toJson()),
        ),
        'freeExploreMode': freeExploreMode,
        'isDarkMode': isDarkMode,
        'geminiApiKey': geminiApiKey,
        'ttsAccent': ttsAccent,
        'ttsSpeed': ttsSpeed,
        'reminderSettings': reminderSettings.toJson(),
        'lastProactiveDate': lastProactiveDate,
        'celebratedMissionDay': celebratedMissionDay,
        'completedReadingIds': completedReadingIds.toList(),
        'portfolioRatings': portfolioRatings,
      };

  factory UserProgressState.fromJson(Map<String, dynamic> json) {
    final rawTopics = json['topicProgress'] as Map<String, dynamic>? ?? {};
    final parsedTopics = <int, TopicProgress>{};
    for (final entry in rawTopics.entries) {
      final id = int.tryParse(entry.key);
      if (id != null && entry.value is Map<String, dynamic>) {
        parsedTopics[id] = TopicProgress.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    return UserProgressState(
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 1,
      activeDates: (json['activeDates'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toSet(),
      topicProgress: parsedTopics,
      freeExploreMode: json['freeExploreMode'] as bool? ?? false,
      isDarkMode: json['isDarkMode'] as bool? ?? true,
      geminiApiKey: json['geminiApiKey'] as String? ?? '',
      ttsAccent: json['ttsAccent'] as String? ?? 'en-GB',
      ttsSpeed: (json['ttsSpeed'] as num?)?.toDouble() ?? 0.80,
      reminderSettings: json['reminderSettings'] is Map<String, dynamic>
          ? ReminderSettings.fromJson(
              json['reminderSettings'] as Map<String, dynamic>,
            )
          : const ReminderSettings(),
      lastProactiveDate: json['lastProactiveDate'] as String? ?? '',
      celebratedMissionDay:
          (json['celebratedMissionDay'] as num?)?.toInt() ?? 0,
      completedReadingIds:
          (json['completedReadingIds'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toSet(),
      portfolioRatings: (json['portfolioRatings'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}
