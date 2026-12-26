import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sentence_validator.dart';
import '../../../data/exercises_seed.dart';
import '../../../data/models/exercise_models.dart';
import '../../../providers/app_providers.dart';

/// Interactive Sentence Builder game ("Gap Tuzish O'yini").
class SentenceBuilderScreen extends ConsumerStatefulWidget {
  const SentenceBuilderScreen({this.topicId, this.book, super.key});

  final int? topicId;
  final int? book;

  @override
  ConsumerState<SentenceBuilderScreen> createState() =>
      _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState extends ConsumerState<SentenceBuilderScreen> {
  late List<SentenceExercise> _exercises;
  int _index = 0;
  List<String> _wordPool = [];
  final List<int> _selectedIndices = [];
  SentenceValidationResult? _result;
  int _correctCount = 0;

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  void _initSession() {
    final list = ExercisesSeed.sentencesFor(
      topicId: widget.topicId,
      book: widget.book,
    );
    _exercises = list.take(8).toList();
    _index = 0;
    _correctCount = 0;
    _loadCurrent();
  }

  void _loadCurrent() {
    _selectedIndices.clear();
    _result = null;
    if (_index >= _exercises.length) return;
    final current = _exercises[_index];
    final tokens = [
      ...SentenceValidator.tokenize(current.expectedEn),
      ...current.extraDistractors,
    ]..shuffle();
    _wordPool = tokens;
  }

  Future<void> _checkSentence() async {
    if (_index >= _exercises.length) return;
    final current = _exercises[_index];
    final selectedWords = _selectedIndices.map((i) => _wordPool[i]).toList();

    final validation = SentenceValidator.validate(
      selectedTiles: selectedWords,
      expectedSentence: current.expectedEn,
      acceptedAlternatives: current.acceptedAlternatives,
    );

    setState(() => _result = validation);

    if (validation.isCorrect) {
      _correctCount++;
      await VoiceService.instance.speak(
        current.expectedEn,
        accent: ref.read(userProgressProvider).ttsAccent,
      );
      await ref.read(userProgressProvider.notifier).addXp(20);
    } else {
      await ref.read(mistakeBankProvider.notifier).addMistake(
            category: MistakeCategory.sentence,
            topicId: current.topicId,
            prompt: current.promptUz,
            correctAnswer: current.expectedEn,
            userAnswer: validation.assembledSentence,
            explanationUz: current.explanationUz,
          );
    }
  }

  Future<void> _next() async {
    setState(() {
      _index++;
      _loadCurrent();
    });
    if (_index >= _exercises.length && widget.topicId != null) {
      await ref.read(userProgressProvider.notifier).markPracticeCleared(
            topicId: widget.topicId!,
            sentence: true,
            xpReward: 40,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = ref.watch(userProgressProvider).ttsAccent;
    final finished = _index >= _exercises.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gap Tuzish O'yini"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${(_index + 1).clamp(1, _exercises.length)} / ${_exercises.length}',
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
                          Icons.emoji_events_rounded,
                          color: AppTheme.amber,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Gap tuzish sessiyasi tugadi!',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'To‘g‘ri tuzilgan gaplar: $_correctCount / ${_exercises.length}',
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
                                child: const Text('Yana mashq'),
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
          : _buildStage(context, _exercises[_index], accent),
    );
  }

  Widget _buildStage(
    BuildContext context,
    SentenceExercise exercise,
    String accent,
  ) {
    final bookColor = AppTheme.bookColor(exercise.book);
    final isCorrect = _result?.isCorrect ?? false;

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _index / _exercises.length,
              minHeight: 8,
              color: bookColor,
            ),
          ),
          const SizedBox(height: 16),

          // Uzbek Prompt Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: bookColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${exercise.book}-kitob • Mavzu #${exercise.topicId}',
                      style: TextStyle(
                        color: bookColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Ingliz tilida gap tuzing:',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '🇺🇿 ${exercise.promptUz}',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Assembled Sentence Area (tap tile to undo)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            constraints: const BoxConstraints(minHeight: 104),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _result == null
                    ? Theme.of(context).colorScheme.outline
                    : (isCorrect ? AppTheme.emerald : AppTheme.rose),
                width: _result != null ? 2 : 1,
              ),
            ),
            child: _selectedIndices.isEmpty
                ? Center(
                    child: Text(
                      'Pastdagi so‘zlarni ketma-ket bosing (olib tashlash uchun ustiga bosing)',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (int pos = 0; pos < _selectedIndices.length; pos++)
                        ActionChip(
                          backgroundColor:
                              AppTheme.indigo.withValues(alpha: 0.18),
                          side: const BorderSide(color: AppTheme.indigo),
                          label: Text(
                            _wordPool[_selectedIndices[pos]],
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          onPressed: _result?.isCorrect == true
                              ? null
                              : () => setState(() {
                                    _selectedIndices.removeAt(pos);
                                    _result = null;
                                  }),
                        ),
                    ],
                  ),
          ),

          const SizedBox(height: 16),

          // Shuffled Word Tiles
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < _wordPool.length; i++)
                Opacity(
                  opacity: _selectedIndices.contains(i) ? 0.25 : 1.0,
                  child: ActionChip(
                    label: Text(
                      _wordPool[i],
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    onPressed:
                        (_result?.isCorrect == true || _selectedIndices.contains(i))
                            ? null
                            : () => setState(() {
                                  _selectedIndices.add(i);
                                  _result = null;
                                }),
                  ),
                ),
            ],
          ),

          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (isCorrect ? AppTheme.emerald : AppTheme.rose)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCorrect ? AppTheme.emerald : AppTheme.rose,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        color: isCorrect ? AppTheme.emerald : AppTheme.rose,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _result!.feedbackUz,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: isCorrect ? AppTheme.emerald : AppTheme.rose,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'To‘g‘ri gapni tinglash',
                        onPressed: () => VoiceService.instance.speak(
                          exercise.expectedEn,
                          accent: accent,
                        ),
                        icon: const Icon(Icons.volume_up_rounded),
                      ),
                    ],
                  ),
                  if (!isCorrect) ...[
                    const SizedBox(height: 4),
                    Text(
                      "To'g'ri variant: ${exercise.expectedEn}",
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '💡 ${exercise.explanationUz}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],

          const Spacer(),

          Row(
            children: [
              OutlinedButton(
                onPressed: _selectedIndices.isEmpty
                    ? null
                    : () => setState(() {
                          _selectedIndices.clear();
                          _result = null;
                        }),
                child: const Text('Tozalash'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _result != null
                      ? _next
                      : (_selectedIndices.isNotEmpty ? _checkSentence : null),
                  child: Text(
                    _result != null
                        ? (_index + 1 < _exercises.length
                            ? 'Keyingi gap →'
                            : 'Yakunlash ✓')
                        : 'Tekshirish',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
