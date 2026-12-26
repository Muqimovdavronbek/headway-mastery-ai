import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/book_playlists_modal.dart';
import '../../../core/widgets/celebration_modal.dart';
import '../../../data/curriculum_seed.dart';
import '../../../providers/app_providers.dart';
import '../widgets/roadmap_node_widget.dart';

/// Main 25-Day, 74-Topic Duolingo-style winding roadmap tab ("Yo'l xaritasi").
class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> {
  int _selectedBookFilter = 0; // 0 = All Books (1..6)

  void _checkCelebration() {
    final notifier = ref.read(userProgressProvider.notifier);
    final pendingDay = notifier.pendingCelebrationDay;
    if (pendingDay != null) {
      notifier.consumePendingCelebration();
      final state = ref.read(userProgressProvider);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showMissionCompleteModal(
          context,
          completedDay: pendingDay,
          streakDays: state.streakDays,
          totalXp: state.totalXp,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProgressProvider);
    final metrics = ref.watch(roadmapMetricsProvider);
    final progressNotifier = ref.read(userProgressProvider.notifier);

    _checkCelebration();

    final visibleDays = <int>[];
    for (int d = 1; d <= CurriculumSeed.totalDays; d++) {
      final dayTopics = CurriculumSeed.byDay(d);
      if (_selectedBookFilter == 0 ||
          dayTopics.any((t) => t.book == _selectedBookFilter)) {
        visibleDays.add(d);
      }
    }

    final missionTotal = metrics.todayTopics.length;
    final missionDone = metrics.completedTodayCount;
    final missionRatio =
        missionTotal == 0 ? 0.0 : (missionDone / missionTotal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Headway Mastery AI'),
                  Text(
                    '25 kunlik 74 mavzuli yo‘l xaritasi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kitoblar va Playlistlar',
            onPressed: () => showBookPlaylistsModal(context),
            icon: const Icon(Icons.library_music_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilterChip(
              label: const Text(
                'Erkin rejim',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              selected: userState.freeExploreMode,
              selectedColor: AppTheme.indigo.withValues(alpha: 0.25),
              checkmarkColor: AppTheme.indigo,
              onSelected: (v) => progressNotifier.setFreeExploreMode(v),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Top Dashboard Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.indigo.withValues(alpha: 0.92),
                      AppTheme.emerald.withValues(alpha: 0.85),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _DashboardPill(
                          emoji: '🔥',
                          value: '${userState.streakDays} kun',
                          label: 'Streak',
                        ),
                        const SizedBox(width: 8),
                        _DashboardPill(
                          emoji: '⚡',
                          value: '${userState.totalXp} XP',
                          label: 'Jami ball',
                        ),
                        const SizedBox(width: 8),
                        _DashboardPill(
                          emoji: '🎯',
                          value:
                              '${metrics.completedCount} / ${CurriculumSeed.totalTopics}',
                          label: 'Mavzular',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bugungi missiya • ${metrics.currentDay}-kun',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$missionDone / $missionTotal bajarildi',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: missionRatio,
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            metrics.isTodayMissionComplete
                                ? 'Bugungi barcha darslar yakunlandi! Ajoyib natija!'
                                : 'Har kuni 3 ta mavzuni yakunlab, 25 kunda C1 darajaga chiqing.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () => showBookPlaylistsModal(context),
                          icon: const Icon(Icons.headphones_rounded, size: 16),
                          label: const Text(
                            'Kutubxona',
                            style: TextStyle(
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
            ),
          ),

          // Book Filter Chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Barcha kitoblar (74)'),
                      selected: _selectedBookFilter == 0,
                      onSelected: (_) =>
                          setState(() => _selectedBookFilter = 0),
                    ),
                  ),
                  for (int book = 1; book <= 6; book++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$book-kitob'),
                        selected: _selectedBookFilter == book,
                        selectedColor:
                            AppTheme.bookColor(book).withValues(alpha: 0.25),
                        labelStyle: TextStyle(
                          fontWeight: _selectedBookFilter == book
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selectedBookFilter == book
                              ? AppTheme.bookColor(book)
                              : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedBookFilter = book),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 25-Day Vertical Winding Roadmap
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            sliver: SliverList.builder(
              itemCount: visibleDays.length,
              itemBuilder: (context, dayIndex) {
                final day = visibleDays[dayIndex];
                final dayTopics = CurriculumSeed.byDay(day);
                final primaryBook = dayTopics.first.book;
                final dayColor = AppTheme.bookColor(primaryBook);
                final doneInDay = dayTopics
                    .where((t) => metrics.completedTopicIds.contains(t.id))
                    .length;
                final isCurrentDay = day == metrics.currentDay;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Day Banner Header
                    Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: dayColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCurrentDay
                              ? dayColor
                              : dayColor.withValues(alpha: 0.3),
                          width: isCurrentDay ? 1.8 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: dayColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$day-KUN',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppTheme.bookLevelLabel(primaryBook),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (day == 9)
                                  Text(
                                    '2 ta mavzu + 1–2 kitoblar yakuniy takrorlashi',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '$doneInDay/${dayTopics.length}',
                            style: TextStyle(
                              color: dayColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Topic Nodes with Duolingo-style winding curve
                    for (int i = 0; i < dayTopics.length; i++)
                      Builder(
                        builder: (context) {
                          final topic = dayTopics[i];
                          final tp = userState.progressFor(topic.id);
                          final isCompleted =
                              metrics.completedTopicIds.contains(topic.id);
                          final isUnlocked =
                              progressNotifier.isTopicUnlocked(topic.id);

                          final status = isCompleted
                              ? TopicNodeStatus.completed
                              : (isUnlocked
                                  ? TopicNodeStatus.active
                                  : TopicNodeStatus.locked);

                          final curvePattern = [0.0, 0.75, -0.75];
                          final offset =
                              curvePattern[(day + i) % curvePattern.length];

                          return RoadmapNodeWidget(
                            topic: topic,
                            progress: tp,
                            status: status,
                            alignmentOffset: offset,
                            onTap: () {
                              if (!isUnlocked) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Avvalgi mavzularni yakunlang yoki yuqoridan "Erkin rejim" ni yoqing!',
                                    ),
                                  ),
                                );
                                return;
                              }
                              context.push('/topic/${topic.id}');
                            },
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardPill extends StatelessWidget {
  const _DashboardPill({
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$emoji $value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
