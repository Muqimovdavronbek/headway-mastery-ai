import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Unified voice service handling natural English Text-to-Speech (UK/US)
/// with neural voice selection, learner-friendly speed control, and
/// patient Speech-to-Text speaking practice.
class VoiceService {
  VoiceService._();

  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _ttsReady = false;
  bool _sttInitialized = false;
  String _currentLocale = 'en-GB';
  double _userSpeed = 0.80; // 0.65 (Sekin), 0.80 (O'rtacha), 0.95 (Tabiiy)

  bool get isListening => _stt.isListening;
  double get currentSpeed => _userSpeed;

  static const List<String> _naturalKeywords = [
    'natural',
    'neural',
    'network',
    'wavenet',
    'enhanced',
    'premium',
    'siri',
    'google',
    'aria',
    'jenny',
    'sonia',
    'libby',
    'samantha',
    'daniel',
    'serena',
    'karen',
  ];

  static const List<String> _roboticKeywords = [
    'espeak',
    'mbrola',
    'festival',
    'speech-dispatcher',
    'eloquence',
    'compact',
  ];

  double _platformSpeechRate(double speed, {bool slow = false}) {
    final effective = slow ? (speed * 0.78).clamp(0.55, 0.90) : speed.clamp(0.55, 1.10);
    if (kIsWeb) {
      return effective;
    }
    // On Android/iOS flutter_tts, 0.5 ~= 1.0x native speed.
    // Mapping 0.80 -> ~0.38 produces a calm, crystal-clear learner pace.
    return (effective * 0.48).clamp(0.26, 0.56);
  }

  /// Strips markdown, emojis, and Uzbek parenthetical hints so TTS reads
  /// only crisp, natural English.
  static String sanitizeEnglishSpeech(String raw) {
    return raw
        .replaceAll(RegExp(r"\((?:O['‘’]zbekcha|Uzbek|Tarjima)[^)]*\)", caseSensitive: false), ' ')
        .replaceAll(RegExp(r'[*_`#~^|]'), '')
        .replaceAll(RegExp(r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s*→\s*'), ', ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> initTts({String accent = 'en-GB', double speed = 0.80}) async {
    _currentLocale = accent;
    _userSpeed = speed.clamp(0.55, 1.10);
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        try {
          final engines = await _tts.getEngines;
          if (engines is List && engines.contains('com.google.android.tts')) {
            await _tts.setEngine('com.google.android.tts');
          }
        } catch (_) {}
      }
      await _tts.setLanguage(_currentLocale);
      await _selectBestVoice(_currentLocale);
      await _tts.setSpeechRate(_platformSpeechRate(_userSpeed));
      await _tts.setVolume(1.0);
      await _tts.setPitch(0.98);
      _ttsReady = true;
    } catch (_) {
      _ttsReady = false;
    }
  }

  Future<void> _selectBestVoice(String accent) async {
    try {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is! List || rawVoices.isEmpty) return;

      final target = accent.toLowerCase().replaceAll('_', '-');
      Map<String, String>? bestVoice;
      int bestScore = -9999;

      for (final item in rawVoices) {
        if (item is! Map) continue;
        final name = (item['name'] ?? '').toString();
        final locale = (item['locale'] ?? '').toString();
        if (name.isEmpty || locale.isEmpty) continue;

        final normLocale = locale.toLowerCase().replaceAll('_', '-');
        if (!normLocale.startsWith('en')) continue;

        final lowerName = name.toLowerCase();
        int score = 0;

        if (normLocale == target) {
          score += 70;
        } else if (normLocale.startsWith('en-gb') || normLocale.startsWith('en-us')) {
          score += 30;
        } else {
          score += 10;
        }

        if (_roboticKeywords.any(lowerName.contains)) {
          score -= 140;
        }
        for (final kw in _naturalKeywords) {
          if (lowerName.contains(kw)) score += 40;
        }
        // Android Google high-quality neural voices often end in -network or -local with x-
        if (lowerName.contains('-x-') && lowerName.contains('-network')) {
          score += 65;
        } else if (lowerName.contains('-x-') && lowerName.contains('-local')) {
          score += 45;
        }

        if (score > bestScore) {
          bestScore = score;
          bestVoice = {'name': name, 'locale': locale};
        }
      }

      if (bestVoice != null) {
        await _tts.setVoice(bestVoice);
      }
    } catch (_) {
      // Gracefully keep language default if voice enumeration is unsupported.
    }
  }

  Future<void> setAccent(String accent) async {
    _currentLocale = accent;
    try {
      await _tts.setLanguage(accent);
      await _selectBestVoice(accent);
    } catch (_) {}
  }

  Future<void> setSpeed(double speed) async {
    _userSpeed = speed.clamp(0.55, 1.10);
    try {
      await _tts.setSpeechRate(_platformSpeechRate(_userSpeed));
    } catch (_) {}
  }

  Future<void> speak(
    String text, {
    String? accent,
    bool slow = false,
  }) async {
    final cleaned = sanitizeEnglishSpeech(text);
    if (cleaned.isEmpty) return;
    try {
      if (!_ttsReady) {
        await initTts(accent: accent ?? _currentLocale, speed: _userSpeed);
      } else if (accent != null && accent != _currentLocale) {
        await setAccent(accent);
      }
      await _tts.stop();
      await _tts.setSpeechRate(_platformSpeechRate(_userSpeed, slow: slow));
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
      // Stop TTS first so the microphone doesn't pick up app playback.
      await stopSpeaking();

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
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          partialResults: true,
          listenMode: ListenMode.dictation,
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
