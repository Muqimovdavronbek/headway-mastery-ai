import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/exercises_seed.dart';
import '../../../data/models/exercise_models.dart';
import '../../../providers/app_providers.dart';

/// Topic Grammar Drills screen ("Grammatika Mashqlari"):
/// Fill-in-the-blank, Multiple Choice, and Spot-the-Error questions.
class GrammarDrillsScreen extends ConsumerStatefulWidget {
  const GrammarDrillsScreen({this.topicId, this.book, super.key});

  final int? topicId;
  final int? book;

  @override
  ConsumerState<GrammarDrillsScreen> createState() =>
      _GrammarDrillsScreenState();
}

class _GrammarDrillsScreenState extends ConsumerState<GrammarDrillsScreen> {
  late List<GrammarExercise> _drills;
  int _index = 0;
  int? _selectedOption;
  int _correctCount = 0;

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  void _initSession() {
    final list = ExercisesSeed.grammarFor(
      topicId: widget.topicId,
      book: widget.book,
    );
    _drills = list.take(10).toList();
    _index = 0;
    _selectedOption = null;
    _correctCount = 0;
  }

  Future<void> _selectOption(int optIdx) async {
    if (_selectedOption != null || _index >= _drills.length) return;
    final q = _drills[_index];
    final isCorrect = optIdx == q.correctIndex;
    setState(() {
      _selectedOption = optIdx;
      if (isCorrect) _correctCount++;
    });

    if (isCorrect) {
      await ref.read(userProgressProvider.notifier).addXp(15);
    } else {
      await ref.read(mistakeBankProvider.notifier).addMistake(
            category: MistakeCategory.grammar,
            topicId: q.topicId,
            prompt: q.question,
            correctAnswer: q.options[q.correctIndex],
            userAnswer: q.options[optIdx],
            explanationUz: q.explanationUz,
          );
    }
  }

  Future<void> _next() async {
    setState(() {
      _index++;
      _selectedOption = null;
    });
    if (_index >= _drills.length && widget.topicId != null) {
      await ref.read(userProgressProvider.notifier).markPracticeCleared(
            topicId: widget.topicId!,
            grammar: true,
            xpReward: 40,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final finished = _index >= _drills.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammatika Mashqlari'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${(_index + 1).clamp(1, _drills.length)} / ${_drills.length}',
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
                          Icons.fact_check_rounded,
                          color: AppTheme.emerald,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Grammatika testi yakunlandi!',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Natija: $_correctCount / ${_drills.length} to‘g‘ri javob',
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
                                child: const Text('Qayta ishlash'),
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
          : _buildQuestion(context, _drills[_index]),
    );
  }

  Widget _buildQuestion(BuildContext context, GrammarExercise q) {
    final bookColor = AppTheme.bookColor(q.book);
    final answered = _selectedOption != null;
    final isCorrect = _selectedOption == q.correctIndex;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _index / _drills.length,
            minHeight: 8,
            color: bookColor,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: bookColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        q.typeLabelUz,
                        style: TextStyle(
                          color: bookColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${q.book}-kitob • Mavzu #${q.topicId}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  q.question,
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
        for (int i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: !answered
                  ? null
                  : (i == q.correctIndex
                      ? AppTheme.emerald.withValues(alpha: 0.2)
                      : (_selectedOption == i
                          ? AppTheme.rose.withValues(alpha: 0.2)
                          : null)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: !answered
                      ? Theme.of(context).colorScheme.outline
                      : (i == q.correctIndex
                          ? AppTheme.emerald
                          : (_selectedOption == i
                              ? AppTheme.rose
                              : Theme.of(context).colorScheme.outline)),
                  width: answered && (i == q.correctIndex || _selectedOption == i)
                      ? 2
                      : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: answered ? null : () => _selectOption(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            bookColor.withValues(alpha: 0.18),
                        child: Text(
                          String.fromCharCode(65 + i),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: bookColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (answered && i == q.correctIndex)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppTheme.emerald,
                        ),
                      if (answered &&
                          _selectedOption == i &&
                          i != q.correctIndex)
                        const Icon(Icons.cancel_rounded, color: AppTheme.rose),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 10),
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
                Text(
                  isCorrect
                      ? "Barakalla! To'g'ri javob! (+15 XP)"
                      : "Xato javob — Xatolar Bankiga saqlandi",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isCorrect ? AppTheme.emerald : AppTheme.rose,
                  ),
                ),
                const SizedBox(height: 6),
                Text('💡 ${q.explanationUz}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _next,
            child: Text(
              _index + 1 < _drills.length
                  ? 'Keyingi savol →'
                  : 'Natijani ko‘rish ✓',
            ),
          ),
        ],
      ],
    );
  }
}
