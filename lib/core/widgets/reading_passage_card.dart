import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/exercise_models.dart';
import '../../data/models/reading_model.dart';
import '../../providers/app_providers.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';

/// Interactive Headway 5th Edition Reading Passage widget with Dyslexic-friendly
/// mode, TTS playback, key vocabulary chips, and comprehension quiz.
class ReadingPassageCard extends ConsumerStatefulWidget {
  const ReadingPassageCard({
    required this.passage,
    this.initiallyExpandQuiz = false,
    super.key,
  });

  final ReadingPassage passage;
  final bool initiallyExpandQuiz;

  @override
  ConsumerState<ReadingPassageCard> createState() => _ReadingPassageCardState();
}

class _ReadingPassageCardState extends ConsumerState<ReadingPassageCard> {
  bool _dyslexicMode = false;
  late bool _showQuiz;
  final Map<int, int> _answers = {};

  @override
  void initState() {
    super.initState();
    _showQuiz = widget.initiallyExpandQuiz;
  }

  Future<void> _selectOption(int qIdx, int optIdx) async {
    if (_answers.containsKey(qIdx)) return;
    final q = widget.passage.questions[qIdx];
    setState(() => _answers[qIdx] = optIdx);

    if (optIdx != q.correctIndex) {
      await ref.read(mistakeBankProvider.notifier).addMistake(
            category: MistakeCategory.grammar,
            topicId: widget.passage.topicId,
            prompt: "[O'qish: ${widget.passage.titleEn}] ${q.question}",
            correctAnswer: q.options[q.correctIndex],
            userAnswer: q.options[optIdx],
            explanationUz: q.explanationUz,
          );
    }

    if (_answers.length == widget.passage.questions.length) {
      final score = widget.passage.questions.asMap().entries.where((entry) {
        return _answers[entry.key] == entry.value.correctIndex;
      }).length;
      final alreadyDone = ref
          .read(userProgressProvider)
          .completedReadingIds
          .contains(widget.passage.id);
      if (!alreadyDone) {
        await ref
            .read(userProgressProvider.notifier)
            .markReadingCompleted(widget.passage.id, widget.passage.topicId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Matn testi yakunlandi ($score/${widget.passage.questions.length})! +30 XP 🎉',
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProgressProvider);
    final isCompleted =
        userState.completedReadingIds.contains(widget.passage.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookColor = AppTheme.bookColor(widget.passage.book);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badges
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: bookColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${widget.passage.book}-kitob • U${widget.passage.unit} • ${widget.passage.pageRef}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: bookColor,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.passage.categoryUz,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isCompleted)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.emerald.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '✓ O‘qilgan',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.emerald,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.passage.titleEn,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              '🇺🇿 ${widget.passage.titleUz}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),

            // Audio + Dyslexic Controls
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => VoiceService.instance.speak(
                    widget.passage.textEn,
                    accent: userState.ttsAccent,
                  ),
                  icon: const Icon(Icons.volume_up_rounded, size: 18),
                  label: const Text('Tinglash'),
                ),
                FilterChip(
                  selected: _dyslexicMode,
                  selectedColor: AppTheme.amber.withValues(alpha: 0.25),
                  avatar: const Icon(Icons.visibility_rounded, size: 16),
                  label: const Text('Qulay shrift'),
                  onSelected: (v) => setState(() => _dyslexicMode = v),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Passage Body
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _dyslexicMode
                    ? (isDark
                        ? const Color(0xFF2B2417)
                        : const Color(0xFFFFFBEB))
                    : Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _dyslexicMode
                      ? AppTheme.amber.withValues(alpha: 0.5)
                      : Theme.of(context)
                          .colorScheme
                          .outline
                          .withValues(alpha: 0.22),
                ),
              ),
              child: Text(
                widget.passage.textEn,
                style: TextStyle(
                  fontSize: _dyslexicMode ? 16.5 : 14,
                  height: _dyslexicMode ? 1.85 : 1.55,
                  letterSpacing: _dyslexicMode ? 0.5 : 0.0,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.indigo.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Mazmuni: ${widget.passage.summaryUz}',
                style: const TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ),

            // Key Words
            if (widget.passage.keyWords.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final kw in widget.passage.keyWords)
                    ActionChip(
                      label: Text(
                        '${kw.en} — ${kw.uz}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => VoiceService.instance.speak(
                        kw.en,
                        accent: userState.ttsAccent,
                      ),
                    ),
                ],
              ),
            ],

            const SizedBox(height: 12),
            // Quiz Toggle
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showQuiz = !_showQuiz),
                  icon: Icon(
                    _showQuiz
                        ? Icons.expand_less_rounded
                        : Icons.quiz_rounded,
                    color: AppTheme.emerald,
                  ),
                  label: Text(
                    'Matn savollari (${widget.passage.questions.length} ta)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.emerald,
                    ),
                  ),
                ),
                const Spacer(),
                if (_answers.length == widget.passage.questions.length)
                  TextButton(
                    onPressed: () => setState(() => _answers.clear()),
                    child: const Text('Qayta yechish'),
                  ),
              ],
            ),

            if (_showQuiz)
              for (int qIdx = 0; qIdx < widget.passage.questions.length; qIdx++)
                _buildQuestionBox(context, qIdx),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionBox(BuildContext context, int qIdx) {
    final q = widget.passage.questions[qIdx];
    final picked = _answers[qIdx];
    final isAnswered = picked != null;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${qIdx + 1}. ${q.question}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 8),
          for (int optIdx = 0; optIdx < q.options.length; optIdx++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: isAnswered ? null : () => _selectOption(qIdx, optIdx),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: _optionFill(optIdx, picked, q.correctIndex),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _optionBorder(
                        context,
                        optIdx,
                        picked,
                        q.correctIndex,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          q.options[optIdx],
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isAnswered && optIdx == q.correctIndex)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AppTheme.emerald,
                        )
                      else if (isAnswered && picked == optIdx)
                        const Icon(
                          Icons.cancel_rounded,
                          size: 18,
                          color: AppTheme.rose,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (isAnswered) ...[
            const SizedBox(height: 4),
            Text(
              '💡 ${q.explanationUz}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Color _optionFill(int optIdx, int? picked, int correctIdx) {
    if (picked == null) return Colors.transparent;
    if (optIdx == correctIdx) return AppTheme.emerald.withValues(alpha: 0.16);
    if (picked == optIdx) return AppTheme.rose.withValues(alpha: 0.16);
    return Colors.transparent;
  }

  Color _optionBorder(
    BuildContext context,
    int optIdx,
    int? picked,
    int correctIdx,
  ) {
    if (picked == null) {
      return Theme.of(context).colorScheme.outline.withValues(alpha: 0.25);
    }
    if (optIdx == correctIdx) return AppTheme.emerald;
    if (picked == optIdx) return AppTheme.rose;
    return Theme.of(context).colorScheme.outline.withValues(alpha: 0.12);
  }
}
