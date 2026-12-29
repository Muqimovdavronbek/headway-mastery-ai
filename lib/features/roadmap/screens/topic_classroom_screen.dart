import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/book_playlists_modal.dart';
import '../../../core/widgets/celebration_modal.dart';
import '../../../core/widgets/reading_passage_card.dart';
import '../../../data/curriculum_seed.dart';
import '../../../data/media_catalog_seed.dart';
import '../../../data/models/chat_message_model.dart';
import '../../../data/models/topic_model.dart';
import '../../../data/portfolio_seed.dart';
import '../../../data/reading_seed.dart';
import '../../../providers/app_providers.dart';

/// Built-in Video Classroom screen for a specific Headway topic (1..74).
class TopicClassroomScreen extends ConsumerStatefulWidget {
  const TopicClassroomScreen({required this.topicId, super.key});

  final int topicId;

  @override
  ConsumerState<TopicClassroomScreen> createState() =>
      _TopicClassroomScreenState();
}

class _TopicClassroomScreenState extends ConsumerState<TopicClassroomScreen> {
  late TopicModel _topic;
  late YoutubePlayerController _ytController;
  late TextEditingController _notesController;
  int _activeVideoIndex = 0;

  @override
  void initState() {
    super.initState();
    _topic = CurriculumSeed.byId(widget.topicId);
    final initialVideoId = _topic.videoIds.first;
    _ytController = YoutubePlayerController.fromVideoId(
      videoId: initialVideoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
    final savedNote =
        ref.read(userProgressProvider).progressFor(_topic.id).notes;
    _notesController = TextEditingController(text: savedNote);
  }

  @override
  void dispose() {
    _ytController.close();
    _notesController.dispose();
    super.dispose();
  }

  void _selectVideo(int index) {
    if (index == _activeVideoIndex || index >= _topic.videoIds.length) return;
    setState(() => _activeVideoIndex = index);
    _ytController.cueVideoById(videoId: _topic.videoIds[index]);
  }

  Future<void> _openInYoutube(String videoId) async {
    final uri = Uri.parse('https://www.youtube.com/watch?v=$videoId');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('YouTube havolasini ochib bo‘lmadi.')),
      );
    }
  }

  Future<void> _toggleWatched(String videoId) async {
    final added = await ref
        .read(userProgressProvider.notifier)
        .toggleVideoWatched(_topic.id, videoId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Video "Ko‘rildi" deb belgilandi! +25 XP ⚡'
              : 'Video belgisi olib tashlandi.',
        ),
      ),
    );
    _checkMissionCelebration();
  }

  Future<void> _toggleTopicDone() async {
    await ref
        .read(userProgressProvider.notifier)
        .toggleTopicCompleted(_topic.id);
    if (!mounted) return;
    _checkMissionCelebration();
  }

  void _checkMissionCelebration() {
    final notifier = ref.read(userProgressProvider.notifier);
    final pendingDay = notifier.pendingCelebrationDay;
    if (pendingDay != null) {
      notifier.consumePendingCelebration();
      final state = ref.read(userProgressProvider);
      showMissionCompleteModal(
        context,
        completedDay: pendingDay,
        streakDays: state.streakDays,
        totalXp: state.totalXp,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProgressProvider);
    final tp = userState.progressFor(_topic.id);
    final bookColor = AppTheme.bookColor(_topic.book);
    final activeVideoId = _topic.videoIds[_activeVideoIndex];
    final isCurrentWatched = tp.watchedVideoIds.contains(activeVideoId);
    final isCompleted = tp.isCompleted(_topic.videoIds);
    final stars = tp.starCount(_topic.videoIds);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mavzu #${_topic.id} • ${_topic.unitTag}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              '${_topic.day}-kun • ${AppTheme.bookLevelLabel(_topic.book)}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'YouTube ilovasida ochish',
            onPressed: () => _openInYoutube(activeVideoId),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Embedded YouTube Video Player
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: YoutubePlayer(controller: _ytController),
            ),
          ),
          const SizedBox(height: 12),

          // Video Controls & Mark Watched Bar
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCurrentWatched
                        ? AppTheme.emerald
                        : AppTheme.indigo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _toggleWatched(activeVideoId),
                  icon: Icon(
                    isCurrentWatched
                        ? Icons.check_circle_rounded
                        : Icons.visibility_rounded,
                  ),
                  label: Text(
                    isCurrentWatched
                        ? 'Ko‘rildi ✓ (+25 XP)'
                        : 'Ko‘rildi deb belgilash (+25 XP)',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => _openInYoutube(activeVideoId),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: const Text('YouTube'),
              ),
            ],
          ),

          // Video Switcher (when topic has multiple videos)
          if (_topic.videoIds.length > 1) ...[
            const SizedBox(height: 14),
            Text(
              'Dars videolari (${_topic.videoIds.length} ta)',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0; i < _topic.videoIds.length; i++)
                  Builder(
                    builder: (context) {
                      final vid = _topic.videoIds[i];
                      final watched = tp.watchedVideoIds.contains(vid);
                      final selected = i == _activeVideoIndex;
                      return ChoiceChip(
                        avatar: Icon(
                          watched
                              ? Icons.check_circle_rounded
                              : Icons.play_circle_outline_rounded,
                          size: 18,
                          color: watched ? AppTheme.emerald : bookColor,
                        ),
                        label: Text('${i + 1}-video'),
                        selected: selected,
                        selectedColor: bookColor.withValues(alpha: 0.22),
                        onSelected: (_) => _selectVideo(i),
                      );
                    },
                  ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          // Topic Title & Completion Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _topic.titleUz,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Row(
                        children: [
                          for (int s = 1; s <= 3; s++)
                            Icon(
                              s <= stars
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: AppTheme.amber,
                              size: 20,
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StarBadge(
                        label: 'Video',
                        done: tp.watchedVideoIds.isNotEmpty,
                      ),
                      _StarBadge(
                        label: "Lug'at",
                        done: tp.vocabCleared,
                      ),
                      _StarBadge(
                        label: 'Grammatika / Gap',
                        done: tp.grammarCleared || tp.sentenceCleared,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isCompleted
                            ? AppTheme.emerald
                            : Theme.of(context).colorScheme.onSurface,
                        side: BorderSide(
                          color: isCompleted
                              ? AppTheme.emerald
                              : Theme.of(context).colorScheme.outline,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _toggleTopicDone,
                      icon: Icon(
                        isCompleted
                            ? Icons.task_alt_rounded
                            : Icons.radio_button_unchecked_rounded,
                      ),
                      label: Text(
                        isCompleted
                            ? 'Mavzu yakunlangan ✓'
                            : 'Mavzuni yakunlangan deb belgilash (+50 XP)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Grammar Cheat-Sheet ("Mavzu qoidasi")
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: bookColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.lightbulb_rounded,
                          color: bookColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Mavzu qoidasi (Tezkor eslatma)',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _topic.grammarSummaryUz,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                  if (_topic.formulas.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Asosiy formulalar:',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    for (final f in _topic.formulas)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: bookColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: bookColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          '• $f',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                  if (_topic.examples.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Misollar (tinglash uchun bosing):',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    for (final ex in _topic.examples)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.en,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ex.uz,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Talaffuzni tinglash',
                              onPressed: () => VoiceService.instance.speak(
                                ex.en,
                                accent: userState.ttsAccent,
                              ),
                              icon: Icon(
                                Icons.volume_up_rounded,
                                color: bookColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Official Extracted Headway 5e Offline Videos, Audio CDs & PDFs for this Unit
          if (MediaCatalogSeed.forTopic(_topic.id).isNotEmpty ||
              MediaCatalogSeed.booksForBook(_topic.book).isNotEmpty) ...[
            Card(
              color: AppTheme.emerald.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: AppTheme.emerald.withValues(alpha: 0.35)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_library_rounded,
                          color: AppTheme.emerald,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Headway 5e Oflayn Fayllar — Unit ${_topic.unit}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => showBookPlaylistsModal(context),
                          child: const Text('Barchasi'),
                        ),
                      ],
                    ),
                    // Unit Videos (MP4)
                    for (final v in MediaCatalogSeed.forTopic(_topic.id)
                        .where((m) => m.isVideo))
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.movie_rounded,
                          color: AppTheme.violet,
                        ),
                        title: Text(
                          v.titleUz,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        subtitle: Text(
                          '${v.subtitleUz} • ${v.sizeLabel}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: const Icon(
                          Icons.play_circle_fill_rounded,
                          color: AppTheme.violet,
                        ),
                        onTap: () => openHeadwayMediaOffline(context, v),
                      ),
                    // Unit Audio CD Tracks (MP3)
                    if (MediaCatalogSeed.forTopic(_topic.id)
                        .any((m) => m.isAudio))
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.headphones_rounded,
                          color: AppTheme.sky,
                        ),
                        title: Text(
                          'Audio CD Treklar (${MediaCatalogSeed.forTopic(_topic.id).where((m) => m.isAudio).length} ta MP3)',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        children: [
                          for (final a in MediaCatalogSeed.forTopic(_topic.id)
                              .where((m) => m.isAudio))
                            ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.only(left: 8),
                              leading: const Icon(
                                Icons.play_arrow_rounded,
                                color: AppTheme.sky,
                              ),
                              title: Text(
                                a.titleUz,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              subtitle: Text(
                                '${a.subtitleUz} • ${a.sizeLabel}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              onTap: () => openHeadwayMediaOffline(context, a),
                            ),
                        ],
                      ),
                    // Unit Reading PDFs + Core Book PDFs
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final rpdf in MediaCatalogSeed.forTopic(_topic.id)
                            .where((m) => m.kind == 'reading_pdf'))
                          ActionChip(
                            avatar: const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 16,
                              color: AppTheme.emerald,
                            ),
                            label: Text(
                              rpdf.titleUz,
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () =>
                                openHeadwayMediaOffline(context, rpdf),
                          ),
                        for (final bpdf in MediaCatalogSeed.booksForBook(
                          _topic.book,
                        ).take(3))
                          ActionChip(
                            avatar: const Icon(
                              Icons.menu_book_rounded,
                              size: 16,
                              color: AppTheme.emerald,
                            ),
                            label: Text(
                              bpdf.titleUz.replaceFirst('Headway 5e ', ''),
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            onPressed: () =>
                                openHeadwayMediaOffline(context, bpdf),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (ReadingSeed.forTopic(_topic.id).isNotEmpty) ...[
            Text(
              'Headway 5e Darslik Matni (O‘qish va Test)',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final passage in ReadingSeed.forTopic(_topic.id))
              ReadingPassageCard(passage: passage, initiallyExpandQuiz: true),
          ],

          if (PortfolioSeed.forTopic(_topic.id).isNotEmpty) ...[
            Card(
              child: ExpansionTile(
                leading: const Icon(
                  Icons.fact_check_rounded,
                  color: AppTheme.violet,
                ),
                title: Text(
                  'Til Portfeli — Can-Do (${PortfolioSeed.forTopic(_topic.id).length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                subtitle: const Text(
                  '1 (Qiyin) — 4 (Bemalol) o‘zini baholash (+5 XP)',
                  style: TextStyle(fontSize: 11.5),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                children: [
                  for (final item in PortfolioSeed.forTopic(_topic.id))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.statementEn,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '🇺🇿 ${item.statementUz}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          for (int val = 1; val <= 4; val++)
                            Padding(
                              padding: const EdgeInsets.only(left: 3),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () => ref
                                    .read(userProgressProvider.notifier)
                                    .ratePortfolioItem(item.id, val),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: userState.portfolioRatings[item.id] ==
                                            val
                                        ? (val >= 3
                                            ? AppTheme.emerald
                                            : AppTheme.amber)
                                        : Theme.of(context)
                                            .colorScheme
                                            .outline
                                            .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$val',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color:
                                          userState.portfolioRatings[item.id] ==
                                                  val
                                              ? Colors.black
                                              : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Personal Notes ("Qaydlarim") auto-saved per topic
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.edit_note_rounded, color: AppTheme.amber),
                      const SizedBox(width: 8),
                      Text(
                        'Qaydlarim',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      Text(
                        'Avtomatik saqlanadi',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    onChanged: (value) => ref
                        .read(userProgressProvider.notifier)
                        .saveTopicNote(_topic.id, value),
                    decoration: const InputDecoration(
                      hintText:
                          'Bu mavzudan muhim qoidalar, yangi so‘zlar yoki savollaringizni yozib qoldiring...',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 4 Direct Action Buttons
          Text(
            'Mavzuni mustahkamlash',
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
            childAspectRatio: 2.2,
            children: [
              _TopicActionButton(
                icon: Icons.style_rounded,
                label: "Lug'at o'yini",
                color: AppTheme.emerald,
                onTap: () =>
                    context.push('/games/flashcards?topicId=${_topic.id}'),
              ),
              _TopicActionButton(
                icon: Icons.extension_rounded,
                label: "Gap tuzish o'yini",
                color: AppTheme.indigo,
                onTap: () =>
                    context.push('/games/sentence-builder?topicId=${_topic.id}'),
              ),
              _TopicActionButton(
                icon: Icons.quiz_rounded,
                label: 'Grammatika testi',
                color: AppTheme.amber,
                onTap: () =>
                    context.push('/games/grammar-drills?topicId=${_topic.id}'),
              ),
              _TopicActionButton(
                icon: Icons.auto_awesome_rounded,
                label: 'AI Ustoz bilan mashq',
                color: AppTheme.violet,
                onTap: () async {
                  await ref.read(aiChatProvider.notifier).startNewPractice(
                        mode: AiChatMode.tutor,
                        topicId: _topic.id,
                      );
                  if (context.mounted) {
                    context.go('/ai-tutor');
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StarBadge extends StatelessWidget {
  const _StarBadge({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: done
            ? AppTheme.emerald.withValues(alpha: 0.16)
            : Theme.of(context).colorScheme.outline.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 14,
            color: done ? AppTheme.emerald : null,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: done ? AppTheme.emerald : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicActionButton extends StatelessWidget {
  const _TopicActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.4)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
