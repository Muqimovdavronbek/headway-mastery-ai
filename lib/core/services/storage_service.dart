import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/chat_message_model.dart';
import '../../data/models/exercise_models.dart';
import '../../data/models/user_progress_model.dart';
import '../../data/models/vocab_card_model.dart';

/// Offline-first local persistence layer backed by Hive.
class StorageService {
  static const String _boxName = 'headway_mastery_box_v1';
  static const String _progressKey = 'user_progress';
  static const String _vocabKey = 'vocab_cards';
  static const String _mistakesKey = 'mistake_bank';
  static const String _chatKey = 'ai_chat_history';

  Box<String>? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  UserProgressState loadUserProgress() {
    final raw = _box?.get(_progressKey);
    if (raw == null || raw.isEmpty) {
      return const UserProgressState();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProgressState.fromJson(map);
    } catch (_) {
      return const UserProgressState();
    }
  }

  Future<void> saveUserProgress(UserProgressState state) async {
    await _box?.put(_progressKey, jsonEncode(state.toJson()));
  }

  List<VocabCardModel>? loadVocabCards() {
    final raw = _box?.get(_vocabKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(VocabCardModel.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveVocabCards(List<VocabCardModel> cards) async {
    final encoded = jsonEncode(cards.map((c) => c.toJson()).toList());
    await _box?.put(_vocabKey, encoded);
  }

  List<MistakeItem> loadMistakes() {
    final raw = _box?.get(_mistakesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(MistakeItem.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveMistakes(List<MistakeItem> mistakes) async {
    final encoded = jsonEncode(mistakes.map((m) => m.toJson()).toList());
    await _box?.put(_mistakesKey, encoded);
  }

  List<AiChatMessage> loadChatHistory() {
    final raw = _box?.get(_chatKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(AiChatMessage.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveChatHistory(List<AiChatMessage> messages) async {
    final trimmed = messages.length > 80
        ? messages.sublist(messages.length - 80)
        : messages;
    final encoded = jsonEncode(trimmed.map((m) => m.toJson()).toList());
    await _box?.put(_chatKey, encoded);
  }
}
