enum AiChatMode {
  tutor,
  roleplay,
  quickTranslate,
}

extension AiChatModeX on AiChatMode {
  String get labelUz {
    switch (this) {
      case AiChatMode.tutor:
        return 'Ustoz';
      case AiChatMode.roleplay:
        return 'Suhbat';
      case AiChatMode.quickTranslate:
        return 'Tezkor Tarjima';
    }
  }

  String get subtitleUz {
    switch (this) {
      case AiChatMode.tutor:
        return 'Tushuntirish & Tekshirish';
      case AiChatMode.roleplay:
        return 'Hayotiy Roleplay';
      case AiChatMode.quickTranslate:
        return "O'zbekcha → Inglizcha";
    }
  }
}

class RoleplayScenario {
  const RoleplayScenario({
    required this.id,
    required this.titleUz,
    required this.subtitleUz,
    required this.openingEn,
    required this.openingUz,
    required this.iconName,
  });

  final String id;
  final String titleUz;
  final String subtitleUz;
  final String openingEn;
  final String openingUz;
  final String iconName;
}

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    required this.mode,
    this.englishSpeechText,
    this.isProactive = false,
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final AiChatMode mode;
  final String? englishSpeechText;
  final bool isProactive;

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'mode': mode.name,
        'englishSpeechText': englishSpeechText,
        'isProactive': isProactive,
      };

  factory AiChatMessage.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String? ?? 'tutor';
    final mode = AiChatMode.values.firstWhere(
      (e) => e.name == modeName,
      orElse: () => AiChatMode.tutor,
    );
    return AiChatMessage(
      id: json['id'] as String,
      isUser: json['isUser'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      mode: mode,
      englishSpeechText: json['englishSpeechText'] as String?,
      isProactive: json['isProactive'] as bool? ?? false,
    );
  }
}
