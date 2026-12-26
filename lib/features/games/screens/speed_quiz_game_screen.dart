import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vocab_card_model.dart';
import '../../../providers/app_providers.dart';

/// 4-option multiple-choice Speed Quiz ("Tezkor Test") with countdown timer
/// and streak multiplier.
class SpeedQuizGameScreen extends ConsumerStatefulWidget {
  const SpeedQuizGameScreen({this.book, super.key});

  final int? book;

  @override
  ConsumerState<SpeedQuizGameScreen> createState() =>
      _SpeedQuizGameScreenState();
}

class _SpeedQuizGameScreenState extends ConsumerState<SpeedQuizGameScreen> {
  static const int _secondsPerQuestion = 12;

  late List<VocabCardModel> _questions;
  List<String> _options = [];
  int _index = 0;
  int _secondsLeft = _secondsPerQuestion;
  int _streak = 0;
  int _bestStreak = 0;
  int _score = 0;
  int _earnedXp = 0;
  String? _selectedOption;
  bool _answered = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initQuiz() {
    _timer?.cancel();
    final deck = ref.read(vocabProvider);
    var pool = widget.book != null && widget.book! > 0
        ? deck.where((c) => c.book == widget.book).toList()
        : [...deck];
    if (pool.length < 4) pool = [...deck];
    pool.shuffle();

    _questions = pool.take(10).toList();
    _index = 0;
    _streak = 0;
    _bestStreak = 0;
    _score = 0;
    _earnedXp = 0;
    _loadQuestion();
  }

  void _loadQuestion() {
    _timer?.cancel();
    if (_index >= _questions.length) {
      if (_earnedXp > 0) {
        ref.read(userProgressProvider.notifier).addXp(_earnedXp);
      }
      return;
    }

    final current = _questions[_index];
    final deck = ref.read(vocabProvider);
    final distractors = deck
        .where((c) => c.id != current.id)
        .map((c) => c.translationUz)
        .toSet()
        .toList()
      ..shuffle();

    _options = [current.translationUz, ...distractors.take(3)]..shuffle();
    _selectedOption = null;
    _answered = false;
    _secondsLeft = _secondsPerQuestion;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _answered) return;
      if (_secondsLeft <= 1) {
        _submitAnswer('');
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _submitAnswer(String option) async {
    if (_answered || _index >= _questions.length) return;
    _timer?.cancel();
    final current = _questions[_index];
    final isCorrect = option == current.translationUz;

    setState(() {
      _answered = true;
      _selectedOption = option;
      if (isCorrect) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
        final multiplier = (_streak >= 3) ? 2 : 1;
        _earnedXp += 10 * multiplier;
      } else {
        _streak = 0;
      }
    });

    await ref
        .read(vocabProvider.notifier)
        .reviewCard(current.id, isCorrect ? 5 : 1);

    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    setState(() {
      _index++;
      _loadQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = ref.watch(userProgressProvider).ttsAccent;
    final finished = _index >= _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tezkor Test'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '🔥 x$_streak  •  ⚡ $_earnedXp XP',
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
                          Icons.bolt_rounded,
                          color: AppTheme.violet,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Test yakunlandi!',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'To‘g‘ri javoblar: $_score / ${_questions.length}\nEng uzun seriya: $_bestStreak ketma-ket',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '+$_earnedXp XP qo‘shildi! ⚡',
                          style: const TextStyle(
                            color: AppTheme.emerald,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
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
                                onPressed: () => setState(_initQuiz),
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
          : _buildQuestionView(context, _questions[_index], accent),
    );
  }

  Widget _buildQuestionView(
    BuildContext context,
    VocabCardModel card,
    String accent,
  ) {
    final timerRatio = _secondsLeft / _secondsPerQuestion;
    final timerColor = _secondsLeft <= 4 ? AppTheme.rose : AppTheme.emerald;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Savol ${_index + 1} / ${_questions.length}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '⏱ $_secondsLeft soniya',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: timerColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: timerRatio,
              minHeight: 8,
              color: timerColor,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Ushbu so‘zning tarjimasini toping:',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    card.word,
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (card.phonetic.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(card.phonetic),
                  ],
                  const SizedBox(height: 12),
                  IconButton.filledTonal(
                    onPressed: () => VoiceService.instance.speak(
                      card.word,
                      accent: accent,
                    ),
                    icon: const Icon(Icons.volume_up_rounded),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (final option in _options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionButton(
                label: option,
                answered: _answered,
                isCorrect: option == card.translationUz,
                isSelected: _selectedOption == option,
                onTap: () => _submitAnswer(option),
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color? bg;
    Color border = Theme.of(context).colorScheme.outline;

    if (answered) {
      if (isCorrect) {
        bg = AppTheme.emerald.withValues(alpha: 0.22);
        border = AppTheme.emerald;
      } else if (isSelected) {
        bg = AppTheme.rose.withValues(alpha: 0.22);
        border = AppTheme.rose;
      }
    }

    return Card(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: answered && isCorrect ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: answered ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              if (answered && isCorrect)
                const Icon(Icons.check_circle_rounded, color: AppTheme.emerald),
              if (answered && isSelected && !isCorrect)
                const Icon(Icons.cancel_rounded, color: AppTheme.rose),
            ],
          ),
        ),
      ),
    );
  }
}
