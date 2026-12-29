import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/book_playlists_modal.dart';
import '../../../data/exercises_seed.dart';
import '../../../data/reading_seed.dart';
import '../../../providers/app_providers.dart';

/// Games Hub tab ("O'yinlar") housing Sentence Builder, Grammar Drills,
/// 4 Vocabulary Mini-Games, and the Mistake Review Vault.
class GamesHubScreen extends ConsumerStatefulWidget {
  const GamesHubScreen({super.key});

  @override
  ConsumerState<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends ConsumerState<GamesHubScreen> {
  int _selectedBook = 0; // 0 = All Books

  String _query() => _selectedBook > 0 ? '?book=$_selectedBook' : '';

  @override
  Widget build(BuildContext context) {
    final mistakes = ref.watch(mistakeBankProvider);
    final userState = ref.watch(userProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("O'yinlar va Mashqlar"),
            Text(
              'O‘ynab o‘rganing — XP va streak yig‘ing',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Chip(
              label: Text(
                '⚡ ${userState.totalXp} XP',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Book Filter
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Barcha kitoblar'),
                    selected: _selectedBook == 0,
                    onSelected: (_) => setState(() => _selectedBook = 0),
                  ),
                ),
                for (int b = 1; b <= 6; b++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$b-kitob'),
                      selected: _selectedBook == b,
                      selectedColor:
                          AppTheme.bookColor(b).withValues(alpha: 0.24),
                      onSelected: (_) => setState(() => _selectedBook = b),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Mistake Review Vault Banner ("Xatolar Banki")
          Card(
            color: AppTheme.rose.withValues(alpha: 0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: AppTheme.rose.withValues(alpha: 0.45)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.push('/games/mistakes'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.rose.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.security_update_warning_rounded,
                        color: AppTheme.rose,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Xatolar Banki (${mistakes.length} ta)',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.rose,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            mistakes.isEmpty
                                ? 'Hozircha xatolar yo‘q! Barcha mashqlarni a’lo bajaryapsiz.'
                                : 'O‘tkazib yuborilgan so‘z, gap va grammatika xatolarini qayta yechib tozalang.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppTheme.rose),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),
          Text(
            'Grammatika va Gap Tuzish',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),

          _GameCard(
            title: "Gap Tuzish O'yini",
            subtitle:
                '${ExercisesSeed.allSentences.length}+ mashq: O‘zbekcha gapdan inglizcha so‘zlarni to‘g‘ri tartibda yig‘ing + TTS',
            badge: 'Sentence Builder',
            icon: Icons.extension_rounded,
            color: AppTheme.indigo,
            onTap: () => context.push('/games/sentence-builder${_query()}'),
          ),
          const SizedBox(height: 10),
          _GameCard(
            title: 'Grammatika Mashqlari',
            subtitle:
                '${ExercisesSeed.allGrammarDrills.length}+ rasmiy Headway 5e Student\'s Book & Workbook testlari va xatoni topish',
            badge: 'Grammar & Workbook',
            icon: Icons.fact_check_rounded,
            color: AppTheme.amber,
            onTap: () => context.push('/games/grammar-drills${_query()}'),
          ),
          const SizedBox(height: 10),
          _GameCard(
            title: 'O‘qish va Tushunish (${ReadingSeed.all.length} matn)',
            subtitle:
                'Beginner (21) va Elementary (12) rasmiy matnlari, Dyslexic qulay shrift, audio va 99 ta test',
            badge: 'Headway 5e Reading',
            icon: Icons.menu_book_rounded,
            color: AppTheme.emerald,
            onTap: () => context.push('/games/reading${_query()}'),
          ),
          const SizedBox(height: 10),
          _GameCard(
            title: 'Headway 5e Kutubxona va Portfel',
            subtitle:
                'PDF darsliklar, Workbook with Key, Audio CD, 28 Video, 950 Wordlist va CEFR Can-Do portfel',
            badge: 'PDF • Audio • Portfolio',
            icon: Icons.local_library_rounded,
            color: AppTheme.sky,
            onTap: () => showBookPlaylistsModal(context),
          ),

          const SizedBox(height: 20),
          Text(
            "Lug'at Mini-O'yinlari (4 tur)",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.96,
            children: [
              _MiniGameTile(
                title: 'Kartochkalar',
                subtitle: 'Chap/O‘ng swipe + SM-2 + TTS talaffuz',
                icon: Icons.style_rounded,
                color: AppTheme.emerald,
                onTap: () => context.push('/games/flashcards${_query()}'),
              ),
              _MiniGameTile(
                title: 'Juftini Top',
                subtitle: 'Vaqtli 6-juftlik moslash + Combo XP',
                icon: Icons.grid_view_rounded,
                color: AppTheme.sky,
                onTap: () => context.push('/games/match-pairs${_query()}'),
              ),
              _MiniGameTile(
                title: 'Tezkor Test',
                subtitle: '4 variantli taymerli test + streak',
                icon: Icons.bolt_rounded,
                color: AppTheme.violet,
                onTap: () => context.push('/games/speed-quiz${_query()}'),
              ),
              _MiniGameTile(
                title: "Harflarni Yig'",
                subtitle: 'Aralash harflardan so‘z yasash + audio',
                icon: Icons.spellcheck_rounded,
                color: AppTheme.rose,
                onTap: () => context.push('/games/word-scramble${_query()}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniGameTile extends StatelessWidget {
  const _MiniGameTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const Spacer(),
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
