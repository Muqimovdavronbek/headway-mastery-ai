import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/reading_passage_card.dart';
import '../../../data/reading_seed.dart';
import '../../../providers/app_providers.dart';

/// Dedicated screen for all 33 Headway 5th Edition Beginner & Elementary
/// reading passages with Dyslexic-friendly mode and comprehension quizzes.
class ReadingPracticeScreen extends ConsumerStatefulWidget {
  const ReadingPracticeScreen({this.initialBook, super.key});

  final int? initialBook;

  @override
  ConsumerState<ReadingPracticeScreen> createState() =>
      _ReadingPracticeScreenState();
}

class _ReadingPracticeScreenState extends ConsumerState<ReadingPracticeScreen> {
  late int _bookFilter;

  @override
  void initState() {
    super.initState();
    _bookFilter = (widget.initialBook == 1 || widget.initialBook == 2)
        ? widget.initialBook!
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProgressProvider);
    final passages = ReadingSeed.forBook(_bookFilter);
    final doneCount = userState.completedReadingIds.length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Headway 5e O‘qish Matnlari'),
            Text(
              '$doneCount/${ReadingSeed.all.length} matn yakunlandi',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('Barchasi (${ReadingSeed.all.length})'),
                selected: _bookFilter == 0,
                selectedColor: AppTheme.emerald.withValues(alpha: 0.22),
                onSelected: (_) => setState(() => _bookFilter = 0),
              ),
              ChoiceChip(
                label: const Text('1-kitob • Beginner (21)'),
                selected: _bookFilter == 1,
                selectedColor: AppTheme.bookColor(1).withValues(alpha: 0.22),
                onSelected: (_) => setState(() => _bookFilter = 1),
              ),
              ChoiceChip(
                label: const Text('2-kitob • Elementary (12)'),
                selected: _bookFilter == 2,
                selectedColor: AppTheme.bookColor(2).withValues(alpha: 0.22),
                onSelected: (_) => setState(() => _bookFilter = 2),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final passage in passages)
            ReadingPassageCard(
              passage: passage,
              initiallyExpandQuiz: false,
            ),
        ],
      ),
    );
  }
}
