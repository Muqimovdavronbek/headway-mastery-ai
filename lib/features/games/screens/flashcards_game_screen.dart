import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/curriculum_seed.dart';
import '../../../data/models/vocab_card_model.dart';
import '../../../providers/app_providers.dart';

/// Flip Flashcards game ("Kartochkalar") with swipe left ("Yana takrorlash")
/// and swipe right ("Bildim") connected directly to SM-2 SRS + TTS audio.
class FlashcardsGameScreen extends ConsumerStatefulWidget {
  const FlashcardsGameScreen({this.topicId, this.book, super.key});

  final int? topicId;
  final int? book;

  @override
  ConsumerState<FlashcardsGameScreen> createState() =>
      _FlashcardsGameScreenState();
}

class _FlashcardsGameScreenState extends ConsumerState<FlashcardsGameScreen> {
  late List<VocabCardModel> _sessionCards;
  int _currentIndex = 0;
  bool _flipped = false;
  int _knownCount = 0;
  int _repeatCount = 0;

  @override
  void initState() {
    super.initState();
    _buildSession();
  }

  void _buildSession() {
    final all = ref.read(vocabProvider);
    List<VocabCardModel> pool;
    if (widget.topicId != null) {
      final topic = CurriculumSeed.byId(widget.topicId!);
      final exact = all.where((c) => c.topicId == widget.topicId).toList();
      final sameBook = all
          .where((c) => c.book == topic.book && c.topicId != widget.topicId)
          .toList();
      pool = [...exact, ...sameBook];
    } else if (widget.book != null && widget.book! > 0) {
      pool = all.where((c) => c.book == widget.book).toList();
    } else {
      final due = all.where((c) => c.isDue).toList();
      pool = due.isNotEmpty ? due : [...all];
    }

    pool.shuffle();
    _sessionCards = pool.take(12).toList();
    _currentIndex = 0;
    _flipped = false;
    _knownCount = 0;
    _repeatCount = 0;
  }

  Future<void> _handleDecision({required bool known}) async {
    if (_currentIndex >= _sessionCards.length) return;
    final card = _sessionCards[_currentIndex];
    await ref.read(vocabProvider.notifier).reviewCard(card.id, known ? 5 : 1);

    setState(() {
      if (known) {
        _knownCount++;
      } else {
        _repeatCount++;
      }
      _currentIndex++;
      _flipped = false;
    });

    if (_currentIndex >= _sessionCards.length && widget.topicId != null) {
      await ref.read(userProgressProvider.notifier).markPracticeCleared(
            topicId: widget.topicId!,
            vocab: true,
            xpReward: 35,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = ref.watch(userProgressProvider).ttsAccent;

    if (_sessionCards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kartochkalar (SM-2)')),
        body: const Center(child: Text('Kartochkalar topilmadi.')),
      );
    }

    final finished = _currentIndex >= _sessionCards.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kartochkalar (SM-2)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${(_currentIndex + 1).clamp(1, _sessionCards.length)} / ${_sessionCards.length}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: finished
          ? _buildSummary(context)
          : _buildCardStage(context, _sessionCards[_currentIndex], accent),
    );
  }

  Widget _buildCardStage(
    BuildContext context,
    VocabCardModel card,
    String accent,
  ) {
    final bookColor = AppTheme.bookColor(card.book);
    final progress = _currentIndex / _sessionCards.length;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: AppTheme.emerald,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Chapga suring = Yana takrorlash • O‘ngga suring = Bildim',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Dismissible(
              key: ValueKey('${card.id}_$_currentIndex'),
              onDismissed: (dir) {
                final known = dir == DismissDirection.startToEnd;
                _handleDecision(known: known);
              },
              background: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 24),
                decoration: BoxDecoration(
                  color: AppTheme.emerald.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: AppTheme.emerald, size: 32),
                    SizedBox(width: 8),
                    Text(
                      'Bildim!',
                      style: TextStyle(
                        color: AppTheme.emerald,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              secondaryBackground: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: AppTheme.rose.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Yana takrorlash',
                      style: TextStyle(
                        color: AppTheme.rose,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.refresh_rounded, color: AppTheme.rose, size: 32),
                  ],
                ),
              ),
              child: GestureDetector(
                onTap: () => setState(() => _flipped = !_flipped),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: Card(
                    key: ValueKey(_flipped),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: bookColor, width: 1.6),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: bookColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${card.book}-kitob • ${card.masteryLabelUz}',
                              style: TextStyle(
                                color: bookColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (!_flipped) ...[
                            Text(
                              card.word,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            if (card.phonetic.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                card.phonetic,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                            const SizedBox(height: 18),
                            FilledButton.tonalIcon(
                              onPressed: () => VoiceService.instance.speak(
                                card.word,
                                accent: accent,
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const Text('Talaffuzni tinglash'),
                            ),
                            const Spacer(),
                            Text(
                              'Tarjimani ko‘rish uchun kartochkaga bosing',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ] else ...[
                            Text(
                              card.translationUz,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.emerald,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '(${card.partOfSpeech})',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: bookColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    card.exampleEn,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    card.exampleUz,
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            IconButton.filledTonal(
                              onPressed: () => VoiceService.instance.speak(
                                card.exampleEn,
                                accent: accent,
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                            ),
                            const Spacer(),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.rose,
                    side: const BorderSide(color: AppTheme.rose),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _handleDecision(known: false),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text(
                    'Yana takrorlash',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: () => _handleDecision(known: true),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Bildim (+8 XP)'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Center(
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
                  size: 62,
                ),
                const SizedBox(height: 12),
                Text(
                  'Sessiya yakunlandi!',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  'Bildim: $_knownCount ta • Yana takrorlash: $_repeatCount ta',
                  style: Theme.of(context).textTheme.bodyLarge,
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
                        onPressed: () => setState(_buildSession),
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
    );
  }
}
