import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vocab_card_model.dart';
import '../../../providers/app_providers.dart';

/// Word Scramble game ("Harflarni Yig'"): tap scrambled letters to spell
/// the English word from its Uzbek meaning + TTS audio hint.
class WordScrambleGameScreen extends ConsumerStatefulWidget {
  const WordScrambleGameScreen({this.book, super.key});

  final int? book;

  @override
  ConsumerState<WordScrambleGameScreen> createState() =>
      _WordScrambleGameScreenState();
}

class _WordScrambleGameScreenState
    extends ConsumerState<WordScrambleGameScreen> {
  late List<VocabCardModel> _words;
  int _index = 0;
  List<String> _scrambled = [];
  final List<int> _pickedIndices = [];
  String? _feedback;
  bool _solved = false;
  int _correctCount = 0;

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  void _initSession() {
    final deck = ref.read(vocabProvider);
    var pool = widget.book != null && widget.book! > 0
        ? deck.where((c) => c.book == widget.book).toList()
        : [...deck];
    pool = pool
        .where((c) => !c.word.contains(' ') && c.word.length >= 4 && c.word.length <= 12)
        .toList();
    if (pool.isEmpty) pool = [...deck];
    pool.shuffle();
    _words = pool.take(10).toList();
    _index = 0;
    _correctCount = 0;
    _loadWord();
  }

  void _loadWord() {
    _pickedIndices.clear();
    _feedback = null;
    _solved = false;
    if (_index >= _words.length) return;
    final letters = _words[_index].word.toLowerCase().split('');
    _scrambled = [...letters]..shuffle();
    // Avoid accidentally matching original order.
    if (_scrambled.join() == letters.join() && _scrambled.length > 1) {
      final first = _scrambled.removeAt(0);
      _scrambled.add(first);
    }
  }

  String get _assembled => _pickedIndices.map((i) => _scrambled[i]).join();

  Future<void> _checkWord() async {
    final target = _words[_index];
    if (_assembled.toLowerCase() == target.word.toLowerCase()) {
      setState(() {
        _solved = true;
        _correctCount++;
        _feedback = "To'g'ri! \"${target.word}\" — +15 XP ⚡";
      });
      await VoiceService.instance.speak(
        target.word,
        accent: ref.read(userProgressProvider).ttsAccent,
      );
      await ref.read(vocabProvider.notifier).reviewCard(target.id, 5);
      await ref.read(userProgressProvider.notifier).addXp(15);
    } else {
      setState(() {
        _feedback =
            "Harflar tartibi mos kelmadi. Qaytadan urinib ko‘ring yoki audio yordamdan foydalaning!";
      });
    }
  }

  void _useHint() {
    final target = _words[_index].word.toLowerCase();
    final nextPos = _pickedIndices.length;
    if (nextPos >= target.length) return;
    final neededChar = target[nextPos];
    for (int i = 0; i < _scrambled.length; i++) {
      if (!_pickedIndices.contains(i) && _scrambled[i] == neededChar) {
        setState(() {
          _pickedIndices.add(i);
          _feedback = null;
        });
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = ref.watch(userProgressProvider).ttsAccent;
    final finished = _index >= _words.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Harflarni Yig'"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${(_index + 1).clamp(1, _words.length)} / ${_words.length}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: finished
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.spellcheck_rounded,
                          color: AppTheme.emerald,
                          size: 62,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Ajoyib imlo mahorati! 🎉',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'To‘g‘ri yig‘ilgan so‘zlar: $_correctCount / ${_words.length}',
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Orqaga'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => setState(_initSession),
                                child: const Text('Yana o‘ynash'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : _buildPlayStage(context, _words[_index], accent),
    );
  }

  Widget _buildPlayStage(
    BuildContext context,
    VocabCardModel card,
    String accent,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'O‘zbekcha ma’nosi:',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.translationUz,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.emerald,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '(${card.partOfSpeech} • ${card.word.length} harf)',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => VoiceService.instance.speak(
                          card.word,
                          accent: accent,
                        ),
                        icon: const Icon(Icons.volume_up_rounded),
                        label: const Text('Audio yordam'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _solved ? null : _useHint,
                        icon: const Icon(Icons.lightbulb_outline_rounded,
                            size: 18),
                        label: const Text('1 harf ochish'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Answer Slots
          Container(
            constraints: const BoxConstraints(minHeight: 74),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _solved
                    ? AppTheme.emerald
                    : Theme.of(context).colorScheme.outline,
                width: _solved ? 2 : 1,
              ),
            ),
            child: _pickedIndices.isEmpty
                ? Center(
                    child: Text(
                      'Pastdagi harflarni bosib so‘z yig‘ing...',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                : Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (int pos = 0; pos < _pickedIndices.length; pos++)
                        GestureDetector(
                          onTap: _solved
                              ? null
                              : () => setState(() {
                                    _pickedIndices.removeAt(pos);
                                    _feedback = null;
                                  }),
                          child: Container(
                            width: 42,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppTheme.indigo.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.indigo),
                            ),
                            child: Text(
                              _scrambled[_pickedIndices[pos]].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),

          if (_feedback != null) ...[
            const SizedBox(height: 12),
            Text(
              _feedback!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _solved ? AppTheme.emerald : AppTheme.rose,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          const SizedBox(height: 22),

          // Scrambled Letter Tiles
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (int i = 0; i < _scrambled.length; i++)
                Opacity(
                  opacity: _pickedIndices.contains(i) ? 0.25 : 1.0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: (_solved || _pickedIndices.contains(i))
                        ? null
                        : () => setState(() {
                              _pickedIndices.add(i);
                              _feedback = null;
                            }),
                    child: Container(
                      width: 48,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      child: Text(
                        _scrambled[i].toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const Spacer(),

          Row(
            children: [
              OutlinedButton(
                onPressed: _solved
                    ? null
                    : () => setState(() {
                          _pickedIndices.clear();
                          _feedback = null;
                        }),
                child: const Text('Tozalash'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _solved
                      ? () => setState(() {
                            _index++;
                            _loadWord();
                          })
                      : (_pickedIndices.length == _scrambled.length
                          ? _checkWord
                          : null),
                  child: Text(_solved ? 'Keyingi so‘z →' : 'Tekshirish'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
