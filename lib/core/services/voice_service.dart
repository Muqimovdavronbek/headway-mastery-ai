import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Unified voice service handling English Text-to-Speech (UK/US)
/// and Speech-to-Text speaking practice.
class VoiceService {
  VoiceService._();

  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _ttsReady = false;
  bool _sttInitialized = false;
  String _currentLocale = 'en-GB';

  bool get isListening => _stt.isListening;

  Future<void> initTts({String accent = 'en-GB'}) async {
    _currentLocale = accent;
    try {
      await _tts.setLanguage(_currentLocale);
      await _tts.setSpeechRate(kIsWeb ? 0.92 : 0.46);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ttsReady = true;
    } catch (_) {
      _ttsReady = false;
    }
  }

  Future<void> setAccent(String accent) async {
    _currentLocale = accent;
    try {
      await _tts.setLanguage(accent);
    } catch (_) {}
  }

  Future<void> speak(String text, {String? accent}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    try {
      if (!_ttsReady) {
        await initTts(accent: accent ?? _currentLocale);
      } else if (accent != null && accent != _currentLocale) {
        await setAccent(accent);
      }
      await _tts.stop();
      await _tts.speak(cleaned);
    } catch (_) {
      // Ignore on unsupported platforms.
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<bool> startListening({
    required ValueChanged<String> onResult,
    VoidCallback? onDone,
  }) async {
    try {
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              onDone?.call();
            }
          },
          onError: (_) => onDone?.call(),
        );
      }
      if (!_sttInitialized) return false;

      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: _currentLocale.replaceAll('-', '_'),
        ),
        onResult: (result) {
          onResult(result.recognizedWords);
        },
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }
}
