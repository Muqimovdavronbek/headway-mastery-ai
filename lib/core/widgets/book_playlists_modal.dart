import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/library_resources_seed.dart';
import '../../data/models/playlist_model.dart';
import '../../data/models/portfolio_model.dart';
import '../../data/playlists_seed.dart';
import '../../data/portfolio_seed.dart';
import '../../data/reading_seed.dart';
import '../../data/wordlist_seed.dart';
import '../../providers/app_providers.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import 'reading_passage_card.dart';

/// Modal bottom sheet housing the complete Headway 5th Edition Library:
/// PDF Books/Workbooks/Audio/Videos, 33 Reading Texts, 950 Official Wordlist,
/// 311 CEFR Can-Do Portfolio items, and 15 YouTube Playlists.
Future<void> showBookPlaylistsModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const _BookPlaylistsSheet(),
  );
}

class _BookPlaylistsSheet extends ConsumerStatefulWidget {
  const _BookPlaylistsSheet();

  @override
  ConsumerState<_BookPlaylistsSheet> createState() =>
      _BookPlaylistsSheetState();
}

class _BookPlaylistsSheetState extends ConsumerState<_BookPlaylistsSheet> {
  int _activeTab = 0; // 0=Books, 1=Readings, 2=Wordlist, 3=Portfolio, 4=Playlists
  int _bookFilter = 0; // 0=All, 1=Beginner, 2=Elementary
  int _unitFilter = 0; // 0=All, 1..14
  int _playlistBook = -1; // -1=All, 0=Bonus, 1..6=Books
  String _wlQuery = '';

  Future<void> _openUrl(String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Havolani ochib bo‘lmadi: $rawUrl')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProgressProvider);
    final vocab = ref.watch(vocabProvider);
    final existingWords = vocab.map((c) => c.word.toLowerCase()).toSet();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.90,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.emerald.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_library_rounded,
                      color: AppTheme.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Headway 5e Kutubxona',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'PDF Darsliklar • Audio/Video • O‘qish • Wordlist • Portfel',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            // 5 Horizontal Section Tabs
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _FilterChipItem(
                    label: 'PDF/Audio/Video (${LibraryResourcesSeed.all.length})',
                    selected: _activeTab == 0,
                    color: AppTheme.emerald,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  _FilterChipItem(
                    label:
                        'O‘qish (${userState.completedReadingIds.length}/${ReadingSeed.all.length})',
                    selected: _activeTab == 1,
                    color: AppTheme.sky,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                  _FilterChipItem(
                    label: 'Wordlist (${WordlistSeed.all.length})',
                    selected: _activeTab == 2,
                    color: AppTheme.indigo,
                    onTap: () => setState(() => _activeTab = 2),
                  ),
                  _FilterChipItem(
                    label:
                        'Portfel (${userState.portfolioRatings.length}/${PortfolioSeed.all.length})',
                    selected: _activeTab == 3,
                    color: AppTheme.violet,
                    onTap: () => setState(() => _activeTab = 3),
                  ),
                  _FilterChipItem(
                    label: 'YouTube (${PlaylistsSeed.all.length})',
                    selected: _activeTab == 4,
                    color: AppTheme.amber,
                    onTap: () => setState(() => _activeTab = 4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: switch (_activeTab) {
                0 => _buildBooksTab(context, scrollController),
                1 => _buildReadingsTab(context, scrollController),
                2 => _buildWordlistTab(
                    context,
                    scrollController,
                    userState.ttsAccent,
                    existingWords,
                  ),
                3 => _buildPortfolioTab(
                    context,
                    scrollController,
                    userState.portfolioRatings,
                  ),
                _ => _buildPlaylistsTab(context, scrollController),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildBooksTab(BuildContext context, ScrollController controller) {
    final items = LibraryResourcesSeed.forBook(_bookFilter);
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Card(
          color: AppTheme.emerald.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppTheme.emerald.withValues(alpha: 0.4)),
          ),
          child: ListTile(
            leading:
                const Icon(Icons.cloud_done_rounded, color: AppTheme.emerald),
            title: const Text(
              'Google Drive — To‘liq Headway 5e Papkasi',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            subtitle: const Text(
              'Barcha PDF darsliklar, Workbook, 349 MP3 audio va 28 video',
              style: TextStyle(fontSize: 12),
            ),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: () => _openUrl(LibraryResourcesSeed.rootLibraryUrl),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            _FilterChipItem(
              label: 'Barchasi (${LibraryResourcesSeed.all.length})',
              selected: _bookFilter == 0,
              onTap: () => setState(() => _bookFilter = 0),
            ),
            _FilterChipItem(
              label: '1-kitob (Beginner)',
              selected: _bookFilter == 1,
              color: AppTheme.bookColor(1),
              onTap: () => setState(() => _bookFilter = 1),
            ),
            _FilterChipItem(
              label: '2-kitob (Elementary)',
              selected: _bookFilter == 2,
              color: AppTheme.bookColor(2),
              onTap: () => setState(() => _bookFilter = 2),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final res in items) _buildLibraryResourceCard(context, res),
      ],
    );
  }

  Widget _buildLibraryResourceCard(BuildContext context, LibraryResource res) {
    final (IconData icon, Color color, String label) = switch (res.kind) {
      'pdf' => (Icons.picture_as_pdf_rounded, AppTheme.emerald, 'PDF'),
      'audio' => (Icons.headphones_rounded, AppTheme.sky, 'Audio CD'),
      'video' => (Icons.movie_rounded, AppTheme.violet, 'Video MP4'),
      _ => (Icons.folder_zip_rounded, AppTheme.amber, 'Arxiv'),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openUrl(res.url),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$label • ${res.sizeLabel}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      res.titleUz,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      res.subtitleUz,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      res.detailsUz,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.open_in_new_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadingsTab(BuildContext context, ScrollController controller) {
    final passages = ReadingSeed.forBook(_bookFilter);
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          children: [
            _FilterChipItem(
              label: 'Barchasi (${ReadingSeed.all.length})',
              selected: _bookFilter == 0,
              onTap: () => setState(() => _bookFilter = 0),
            ),
            _FilterChipItem(
              label: 'Beginner (21)',
              selected: _bookFilter == 1,
              color: AppTheme.bookColor(1),
              onTap: () => setState(() => _bookFilter = 1),
            ),
            _FilterChipItem(
              label: 'Elementary (12)',
              selected: _bookFilter == 2,
              color: AppTheme.bookColor(2),
              onTap: () => setState(() => _bookFilter = 2),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final passage in passages)
          ReadingPassageCard(passage: passage, initiallyExpandQuiz: false),
      ],
    );
  }

  Widget _buildWordlistTab(
    BuildContext context,
    ScrollController controller,
    String accent,
    Set<String> existingWords,
  ) {
    final q = _wlQuery.trim().toLowerCase();
    final filtered = WordlistSeed.forUnit(_unitFilter).where((w) {
      if (q.isEmpty) return true;
      return w.word.toLowerCase().contains(q) ||
          w.exampleEn.toLowerCase().contains(q);
    }).take(120).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _wlQuery = v),
                  decoration: const InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                    hintText: '950 ta rasmiy so‘zdan qidirish...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: _unitFilter,
                items: [
                  const DropdownMenuItem(value: 0, child: Text('Barchasi')),
                  for (int u = 1; u <= 14; u++)
                    DropdownMenuItem(value: u, child: Text('Unit $u')),
                ],
                onChanged: (v) => setState(() => _unitFilter = v ?? 0),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: filtered.length,
            itemBuilder: (context, idx) {
              final entry = filtered[idx];
              final inDeck = existingWords.contains(entry.word.toLowerCase());
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.word,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${entry.pos}) • U${entry.unit}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.indigo,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (entry.phonetic.isNotEmpty)
                        Text(
                          entry.phonetic,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      Text(
                        entry.exampleEn,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.volume_up_rounded,
                          color: AppTheme.emerald,
                        ),
                        onPressed: () => VoiceService.instance
                            .speak(entry.word, accent: accent),
                      ),
                      IconButton(
                        icon: Icon(
                          inDeck
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          color: inDeck ? AppTheme.emerald : AppTheme.indigo,
                        ),
                        onPressed: inDeck
                            ? null
                            : () async {
                                await ref
                                    .read(vocabProvider.notifier)
                                    .addCustomWord(
                                      word: entry.word,
                                      translationUz:
                                          'Headway Beg U${entry.unit} (${entry.pos})',
                                      exampleEn: entry.exampleEn,
                                      exampleUz:
                                          'Unit ${entry.unit} rasmiy namunaviy gap',
                                      book: 1,
                                      topicId: entry.unit,
                                      partOfSpeech: entry.pos,
                                      phonetic: entry.phonetic,
                                    );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '"${entry.word}" SM-2 lug‘atga qo‘shildi! +10 XP',
                                      ),
                                    ),
                                  );
                                }
                              },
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

  Widget _buildPortfolioTab(
    BuildContext context,
    ScrollController controller,
    Map<String, int> ratings,
  ) {
    final items = PortfolioSeed.forBook(_bookFilter)
        .where((p) => _unitFilter == 0 || p.unit == _unitFilter)
        .take(90)
        .toList();

    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _FilterChipItem(
              label: 'Barchasi (${PortfolioSeed.all.length})',
              selected: _bookFilter == 0,
              onTap: () => setState(() {
                _bookFilter = 0;
                _unitFilter = 0;
              }),
            ),
            _FilterChipItem(
              label: 'Beginner A1',
              selected: _bookFilter == 1,
              color: AppTheme.bookColor(1),
              onTap: () => setState(() {
                _bookFilter = 1;
                _unitFilter = 0;
              }),
            ),
            _FilterChipItem(
              label: 'Elementary A2',
              selected: _bookFilter == 2,
              color: AppTheme.bookColor(2),
              onTap: () => setState(() {
                _bookFilter = 2;
                _unitFilter = 0;
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Har bir CEFR ko‘nikmani 1 (Qiyin) — 4 (Bemalol) oralig‘ida baholang (+5 XP):',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        for (final item in items)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.emerald.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${item.cefr} • U${item.unit} • ${item.skillUz}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.emerald,
                          ),
                        ),
                      ),
                      const Spacer(),
                      for (int val = 1; val <= 4; val++)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => ref
                                .read(userProgressProvider.notifier)
                                .ratePortfolioItem(item.id, val),
                            child: Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: ratings[item.id] == val
                                    ? (val >= 3
                                        ? AppTheme.emerald
                                        : AppTheme.amber)
                                    : Theme.of(context)
                                        .colorScheme
                                        .outline
                                        .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$val',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: ratings[item.id] == val
                                      ? Colors.black
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.statementEn,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '🇺🇿 ${item.statementUz}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaylistsTab(BuildContext context, ScrollController controller) {
    final filtered = PlaylistsSeed.all.where((item) {
      if (_playlistBook == -1) return true;
      return item.book == _playlistBook;
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChipItem(
                label: 'Barchasi',
                selected: _playlistBook == -1,
                onTap: () => setState(() => _playlistBook = -1),
              ),
              for (int b = 1; b <= 6; b++)
                _FilterChipItem(
                  label: '$b-kitob',
                  selected: _playlistBook == b,
                  color: AppTheme.bookColor(b),
                  onTap: () => setState(() => _playlistBook = b),
                ),
              _FilterChipItem(
                label: 'Bonus',
                selected: _playlistBook == 0,
                color: AppTheme.amber,
                onTap: () => setState(() => _playlistBook = 0),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final ResourcePlaylist item = filtered[index];
              final accent = item.book > 0
                  ? AppTheme.bookColor(item.book)
                  : AppTheme.amber;
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openUrl(item.url),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            item.isSingleVideo
                                ? Icons.play_circle_fill_rounded
                                : Icons.playlist_play_rounded,
                            color: accent,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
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
                                  color: accent.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.categoryUz,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: accent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.titleUz,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.descriptionUz,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.open_in_new_rounded, size: 20),
                      ],
                    ),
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

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppTheme.emerald;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: activeColor.withValues(alpha: 0.22),
        labelStyle: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? activeColor : null,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
