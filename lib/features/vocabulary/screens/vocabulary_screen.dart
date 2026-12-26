import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vocab_card_model.dart';
import '../../../providers/app_providers.dart';

/// SM-2 Spaced Repetition Vocabulary tab ("Lug'at").
class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedBook = 0; // 0 = All
  String _selectedMastery = 'Barchasi';
  bool _generatingAiWords = false;

  static const List<String> _masteryFilters = [
    'Barchasi',
    'Yangi',
    "O'rganilmoqda",
    'Mustahkam',
    'Yodlangan',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _generateAiWords() async {
    if (_generatingAiWords) return;
    setState(() => _generatingAiWords = true);
    try {
      final metrics = ref.read(roadmapMetricsProvider);
      final targetTopic = metrics.todayTopics.first;
      final added = await ref
          .read(vocabProvider.notifier)
          .generateAiWordsForTopic(targetTopic);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added > 0
                ? 'AI Ustoz "${targetTopic.titleUz}" mavzusi uchun $added ta yangi so‘z qo‘shdi! ✨'
                : 'Barcha tavsiya etilgan so‘zlar allaqachon lug‘atingizda mavjud.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _generatingAiWords = false);
    }
  }

  Future<void> _openAddWordDialog() async {
    final wordCtrl = TextEditingController();
    final uzCtrl = TextEditingController();
    final exEnCtrl = TextEditingController();
    final exUzCtrl = TextEditingController();
    int selectedBook = _selectedBook > 0 ? _selectedBook : 1;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Yangi so‘z qo‘shish'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: wordCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Inglizcha so‘z',
                        hintText: 'masalan: resilient',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: uzCtrl,
                      decoration: const InputDecoration(
                        labelText: 'O‘zbekcha tarjimasi',
                        hintText: 'masalan: chidamli, matonatli',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: exEnCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Inglizcha misol gap (ixtiyoriy)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: exUzCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Misol gap tarjimasi (ixtiyoriy)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: selectedBook,
                      decoration: const InputDecoration(labelText: 'Kitob darajasi'),
                      items: [
                        for (int b = 1; b <= 6; b++)
                          DropdownMenuItem(
                            value: b,
                            child: Text(AppTheme.bookLevelLabel(b)),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => selectedBook = v);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Bekor qilish'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (wordCtrl.text.trim().isEmpty ||
                        uzCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final metrics = ref.read(roadmapMetricsProvider);
                    await ref.read(vocabProvider.notifier).addCustomWord(
                          word: wordCtrl.text,
                          translationUz: uzCtrl.text,
                          exampleEn: exEnCtrl.text.trim().isEmpty
                              ? 'I learned the word "${wordCtrl.text.trim()}" today.'
                              : exEnCtrl.text,
                          exampleUz: exUzCtrl.text.trim().isEmpty
                              ? 'Bugun "${wordCtrl.text.trim()}" so‘zini o‘rgandim.'
                              : exUzCtrl.text,
                          book: selectedBook,
                          topicId: metrics.todayTopics.first.id,
                        );
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Yangi so‘z lug‘atga qo‘shildi! +10 XP ⚡'),
                        ),
                      );
                    }
                  },
                  child: const Text('Saqlash'),
                ),
              ],
            );
          },
        );
      },
    );

    wordCtrl.dispose();
    uzCtrl.dispose();
    exEnCtrl.dispose();
    exUzCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deck = ref.watch(vocabProvider);
    final accent = ref.watch(userProgressProvider).ttsAccent;

    final newCount = deck.where((c) => c.masteryLabelUz == 'Yangi').length;
    final learningCount =
        deck.where((c) => c.masteryLabelUz == "O'rganilmoqda").length;
    final strongCount =
        deck.where((c) => c.masteryLabelUz == 'Mustahkam').length;
    final masteredCount =
        deck.where((c) => c.masteryLabelUz == 'Yodlangan').length;
    final dueCount = deck.where((c) => c.isDue).length;

    final query = _searchController.text.trim().toLowerCase();
    final filtered = deck.where((card) {
      if (_selectedBook > 0 && card.book != _selectedBook) return false;
      if (_selectedMastery != 'Barchasi' &&
          card.masteryLabelUz != _selectedMastery) {
        return false;
      }
      if (query.isNotEmpty) {
        return card.word.toLowerCase().contains(query) ||
            card.translationUz.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("SM-2 Lug'at Bazasi"),
            Text(
              '${deck.length} ta so‘z • $dueCount ta takrorlash navbatida',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'AI bilan yangi so‘zlar yaratish',
            onPressed: _generatingAiWords ? null : _generateAiWords,
            icon: _generatingAiWords
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome_rounded),
          ),
          IconButton(
            tooltip: 'Yangi so‘z qo‘shish',
            onPressed: _openAddWordDialog,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // SM-2 Summary Card + Quick Review Launch
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _MasteryStat(
                          label: 'Yangi',
                          count: newCount,
                          color: AppTheme.sky,
                        ),
                        _MasteryStat(
                          label: "O'rganilmoqda",
                          count: learningCount,
                          color: AppTheme.amber,
                        ),
                        _MasteryStat(
                          label: 'Mustahkam',
                          count: strongCount,
                          color: AppTheme.indigo,
                        ),
                        _MasteryStat(
                          label: 'Yodlangan',
                          count: masteredCount,
                          color: AppTheme.emerald,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => context.push(
                              _selectedBook > 0
                                  ? '/games/flashcards?book=$_selectedBook'
                                  : '/games/flashcards',
                            ),
                            icon: const Icon(Icons.style_rounded, size: 18),
                            label: const Text('SM-2 Kartochkalar'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _generatingAiWords ? null : _generateAiWords,
                          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                          label: const Text('+5 AI So‘z'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: "So'z yoki o'zbekcha tarjima qidirish...",
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Book Filters
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: const Text('Barchasi'),
                    selected: _selectedBook == 0,
                    onSelected: (_) => setState(() => _selectedBook = 0),
                  ),
                ),
                for (int b = 1; b <= 6; b++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text('$b-kitob'),
                      selected: _selectedBook == b,
                      selectedColor:
                          AppTheme.bookColor(b).withValues(alpha: 0.22),
                      onSelected: (_) => setState(() => _selectedBook = b),
                    ),
                  ),
              ],
            ),
          ),

          // Mastery Filters
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final label in _masteryFilters)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(label, style: const TextStyle(fontSize: 12)),
                      selected: _selectedMastery == label,
                      onSelected: (_) =>
                          setState(() => _selectedMastery = label),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Words List
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      "Qidiruv bo‘yicha so‘z topilmadi. Yangi so‘z qo‘shing!",
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final card = filtered[index];
                      return _VocabTile(
                        card: card,
                        accent: accent,
                        onReview: (quality) => ref
                            .read(vocabProvider.notifier)
                            .reviewCard(card.id, quality),
                        onDelete: card.isCustom
                            ? () => ref
                                .read(vocabProvider.notifier)
                                .deleteCustomWord(card.id)
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MasteryStat extends StatelessWidget {
  const _MasteryStat({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _VocabTile extends StatelessWidget {
  const _VocabTile({
    required this.card,
    required this.accent,
    required this.onReview,
    this.onDelete,
  });

  final VocabCardModel card;
  final String accent;
  final ValueChanged<int> onReview;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final bookColor = AppTheme.bookColor(card.book);
    final mastery = card.masteryLabelUz;
    final masteryColor = switch (mastery) {
      'Yodlangan' => AppTheme.emerald,
      'Mustahkam' => AppTheme.indigo,
      "O'rganilmoqda" => AppTheme.amber,
      _ => AppTheme.sky,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        card.word,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      if (card.phonetic.isNotEmpty)
                        Text(
                          card.phonetic,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Talaffuzni tinglash',
                  onPressed: () => VoiceService.instance.speak(
                    card.word,
                    accent: accent,
                  ),
                  icon: Icon(Icons.volume_up_rounded, color: bookColor),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'O‘chirish',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
              ],
            ),
            Text(
              '${card.translationUz} • (${card.partOfSpeech})',
              style: TextStyle(
                color: AppTheme.emerald,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (card.exampleEn.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '"${card.exampleEn}"',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (card.exampleUz.isNotEmpty)
                Text(
                  card.exampleUz,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: bookColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${card.book}-kitob',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: bookColor,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: masteryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$mastery • ${card.intervalDays} kun',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: masteryColor,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => onReview(1),
                  child: const Text(
                    'Yana',
                    style: TextStyle(
                      color: AppTheme.rose,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onReview(5),
                  child: const Text(
                    'Bildim ✓',
                    style: TextStyle(
                      color: AppTheme.emerald,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
