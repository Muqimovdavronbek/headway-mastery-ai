import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/exercise_models.dart';
import '../../../providers/app_providers.dart';

/// Mistake Review Vault ("Xatolar Banki") allowing the learner to replay and
/// clear missed vocab cards, sentences, and grammar questions.
class MistakeVaultScreen extends ConsumerStatefulWidget {
  const MistakeVaultScreen({super.key});

  @override
  ConsumerState<MistakeVaultScreen> createState() => _MistakeVaultScreenState();
}

class _MistakeVaultScreenState extends ConsumerState<MistakeVaultScreen> {
  MistakeCategory? _filter;
  bool _replayMode = false;
  int _replayIndex = 0;
  bool _showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final allMistakes = ref.watch(mistakeBankProvider);
    final accent = ref.watch(userProgressProvider).ttsAccent;

    final filtered = _filter == null
        ? allMistakes
        : allMistakes.where((m) => m.category == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Xatolar Banki (${allMistakes.length})'),
        actions: [
          if (allMistakes.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() {
                  _replayMode = !_replayMode;
                  _replayIndex = 0;
                  _showAnswer = false;
                });
              },
              child: Text(
                _replayMode ? 'Ro‘yxat' : 'Qayta mashq',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
      body: allMistakes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppTheme.emerald,
                      size: 72,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Xatolar Banki bo‘sh! 🎉',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'O‘yinlar va testlarda xato qilgan savollaringiz avtomatik shu yerga yig‘iladi.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : _replayMode
              ? _buildReplayMode(context, filtered, accent)
              : _buildListMode(context, filtered, accent),
    );
  }

  Widget _buildReplayMode(
    BuildContext context,
    List<MistakeItem> list,
    String accent,
  ) {
    if (list.isEmpty || _replayIndex >= list.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.celebration_rounded,
                color: AppTheme.emerald,
                size: 64,
              ),
              const SizedBox(height: 12),
              const Text(
                'Barcha xatolar ko‘rib chiqildi!',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => setState(() => _replayMode = false),
                child: const Text('Ro‘yxatga qaytish'),
              ),
            ],
          ),
        ),
      );
    }

    final item = list[_replayIndex];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Xato ${_replayIndex + 1} / ${list.length} • ${item.categoryLabelUz}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.prompt,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    if (!_showAnswer)
                      FilledButton.tonal(
                        onPressed: () => setState(() => _showAnswer = true),
                        child: const Text('To‘g‘ri javobni ko‘rsatish'),
                      )
                    else ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.emerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Text(
                              "✅ ${item.correctAnswer}",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppTheme.emerald,
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '💡 ${item.explanationUz}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      IconButton.filledTonal(
                        onPressed: () => VoiceService.instance.speak(
                          item.correctAnswer,
                          accent: accent,
                        ),
                        icon: const Icon(Icons.volume_up_rounded),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _replayIndex++;
                    _showAnswer = false;
                  }),
                  child: const Text('Keyinroq'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    await ref
                        .read(mistakeBankProvider.notifier)
                        .removeMistake(item.id);
                    await ref.read(userProgressProvider.notifier).addXp(15);
                    if (!mounted) return;
                    setState(() {
                      _showAnswer = false;
                      if (_replayIndex >= list.length - 1) {
                        _replayIndex = 0;
                      }
                    });
                  },
                  child: const Text('O‘zlashtirdim ✓ (+15 XP)'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListMode(
    BuildContext context,
    List<MistakeItem> list,
    String accent,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Barchasi'),
                        selected: _filter == null,
                        onSelected: (_) => setState(() => _filter = null),
                      ),
                      const SizedBox(width: 6),
                      for (final cat in MistakeCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              cat == MistakeCategory.vocab
                                  ? "Lug'at"
                                  : (cat == MistakeCategory.sentence
                                      ? 'Gap tuzish'
                                      : 'Grammatika'),
                            ),
                            selected: _filter == cat,
                            onSelected: (_) => setState(() => _filter = cat),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = list[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.rose.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${item.categoryLabelUz} • Mavzu #${item.topicId}',
                              style: const TextStyle(
                                color: AppTheme.rose,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Tinglash',
                            onPressed: () => VoiceService.instance.speak(
                              item.correctAnswer,
                              accent: accent,
                            ),
                            icon: const Icon(Icons.volume_up_rounded, size: 20),
                          ),
                          TextButton(
                            onPressed: () async {
                              await ref
                                  .read(mistakeBankProvider.notifier)
                                  .removeMistake(item.id);
                              await ref
                                  .read(userProgressProvider.notifier)
                                  .addXp(10);
                            },
                            child: const Text(
                              'Tozalash ✓',
                              style: TextStyle(
                                color: AppTheme.emerald,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        item.prompt,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '❌ Sizning javob: ${item.userAnswer}',
                        style: const TextStyle(
                          color: AppTheme.rose,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        "✅ To'g'ri javob: ${item.correctAnswer}",
                        style: const TextStyle(
                          color: AppTheme.emerald,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '💡 ${item.explanationUz}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
