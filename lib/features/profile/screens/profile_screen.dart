import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ai_tutor_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/book_playlists_modal.dart';
import '../../../data/curriculum_seed.dart';
import '../../../providers/app_providers.dart';

/// Profile, Stats, Streak Calendar, Notification Scheduler, Gemini API Setup,
/// Playlists Hub, and Theme Toggle screen ("Profil").
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _apiKeyController;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(
      text: ref.read(userProgressProvider).geminiApiKey,
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickReminderTime({
    required String slot,
    required int currentHour,
    required int currentMinute,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: currentMinute),
    );
    if (picked == null) return;

    final current = ref.read(userProgressProvider).reminderSettings;
    final updated = switch (slot) {
      'morning' => current.copyWith(
          morningHour: picked.hour,
          morningMinute: picked.minute,
        ),
      'midday' => current.copyWith(
          middayHour: picked.hour,
          middayMinute: picked.minute,
        ),
      'evening' => current.copyWith(
          eveningHour: picked.hour,
          eveningMinute: picked.minute,
        ),
      _ => current.copyWith(
          reviewHour: picked.hour,
          reviewMinute: picked.minute,
        ),
    };
    await ref
        .read(userProgressProvider.notifier)
        .updateReminderSettings(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Eslatma vaqti ${_formatTime(picked.hour, picked.minute)} ga saqlandi!',
        ),
      ),
    );
  }

  Future<void> _testNotification() async {
    final metrics = ref.read(roadmapMetricsProvider);
    final sent = await NotificationService.instance.sendTestNotification(
      currentDay: metrics.currentDay,
      completedToday: metrics.completedTodayCount,
      totalToday: metrics.todayTopics.length,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? 'Sinov eslatmasi yuborildi! Bildirishnomalar panelini tekshiring 🔔'
              : 'Sinov eslatmasi faqat Android/iOS qurilmalarda ishlaydi (Web brauzerda mahalliy bildirishnoma cheklangan).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProgressProvider);
    final metrics = ref.watch(roadmapMetricsProvider);
    final vocab = ref.watch(vocabProvider);
    final notifier = ref.read(userProgressProvider.notifier);
    final reminders = userState.reminderSettings;

    final learnedWords =
        vocab.where((c) => c.repetitions >= 2).length;
    final hasEnvKey = AiTutorService.envApiKey.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil va Sozlamalar'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Stats Overview Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.indigo.withValues(alpha: 0.92),
                  AppTheme.violet.withValues(alpha: 0.85),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Headway Mastery AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'O‘rganish statistikangiz',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatBox(emoji: '🔥', value: '${userState.streakDays}', label: 'Kun Streak'),
                    const SizedBox(width: 8),
                    _StatBox(emoji: '⚡', value: '${userState.totalXp}', label: 'Jami XP'),
                    const SizedBox(width: 8),
                    _StatBox(
                      emoji: '📘',
                      value: '${metrics.completedCount}/74',
                      label: 'Mavzu',
                    ),
                    const SizedBox(width: 8),
                    _StatBox(
                      emoji: '🧠',
                      value: '$learnedWords',
                      label: 'So‘zlar',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 14-Day Streak Calendar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded,
                          color: AppTheme.emerald),
                      const SizedBox(width: 8),
                      Text(
                        'Faollik taqvimi (So‘nggi 14 kun)',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int offset = 13; offset >= 0; offset--)
                        Builder(
                          builder: (context) {
                            final dayDate = DateTime.now()
                                .subtract(Duration(days: offset));
                            final key = todayDateKey(dayDate);
                            final active = userState.activeDates.contains(key);
                            return Column(
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppTheme.emerald
                                        : Theme.of(context)
                                            .colorScheme
                                            .outline
                                            .withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${dayDate.day}',
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Book Progress Breakdown (Books 1..6)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kitoblar bo‘yicha natija',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  for (int book = 1; book <= 6; book++)
                    Builder(
                      builder: (context) {
                        final bookTopics = CurriculumSeed.byBook(book);
                        final done = bookTopics
                            .where(
                              (t) => metrics.completedTopicIds.contains(t.id),
                            )
                            .length;
                        final ratio =
                            bookTopics.isEmpty ? 0.0 : done / bookTopics.length;
                        final color = AppTheme.bookColor(book);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppTheme.bookLevelLabel(book),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '$done / ${bookTopics.length}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 7,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Persistent "Don't Stop Until Done" Reminder Scheduler ("Eslatmalar")
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_rounded,
                          color: AppTheme.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Eslatmalar ("Bajarmaguncha to‘xtamang")',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Kundalik eslatmalarni yoqish'),
                    subtitle: const Text(
                      'Asia/Tashkent va qurilma mahalliy vaqti bo‘yicha',
                    ),
                    value: reminders.enabled,
                    onChanged: (v) async {
                      if (v) {
                        await NotificationService.instance.requestPermissions();
                      }
                      await notifier.updateReminderSettings(
                        reminders.copyWith(enabled: v),
                      );
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Bajarmaguncha har 2 soatda eslatish'),
                    subtitle: const Text(
                      '10:00, 15:00, 20:00, 21:30 — bugungi 3 mavzu tugashi bilan avtomatik o‘chadi!',
                    ),
                    value: reminders.persistentNaggingEnabled,
                    onChanged: reminders.enabled
                        ? (v) => notifier.updateReminderSettings(
                              reminders.copyWith(persistentNaggingEnabled: v),
                            )
                        : null,
                  ),
                  const Divider(),
                  _ReminderTimeRow(
                    title: 'Ertalabki dars (1-mavzu)',
                    time: _formatTime(
                        reminders.morningHour, reminders.morningMinute),
                    onTap: () => _pickReminderTime(
                      slot: 'morning',
                      currentHour: reminders.morningHour,
                      currentMinute: reminders.morningMinute,
                    ),
                  ),
                  _ReminderTimeRow(
                    title: 'Tushlik eslatmasi (2-mavzu)',
                    time: _formatTime(
                        reminders.middayHour, reminders.middayMinute),
                    onTap: () => _pickReminderTime(
                      slot: 'midday',
                      currentHour: reminders.middayHour,
                      currentMinute: reminders.middayMinute,
                    ),
                  ),
                  _ReminderTimeRow(
                    title: 'Kechki dars (3-mavzu va mashqlar)',
                    time: _formatTime(
                        reminders.eveningHour, reminders.eveningMinute),
                    onTap: () => _pickReminderTime(
                      slot: 'evening',
                      currentHour: reminders.eveningHour,
                      currentMinute: reminders.eveningMinute,
                    ),
                  ),
                  _ReminderTimeRow(
                    title: 'Yakuniy tekshiruv (Takrorlash)',
                    time: _formatTime(
                        reminders.reviewHour, reminders.reviewMinute),
                    onTap: () => _pickReminderTime(
                      slot: 'review',
                      currentHour: reminders.reviewHour,
                      currentMinute: reminders.reviewMinute,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _testNotification,
                      icon: const Icon(Icons.notifications_none_rounded),
                      label: const Text('Eslatmani sinash'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Gemini API Key Setup
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.key_rounded, color: AppTheme.indigo),
                      const SizedBox(width: 8),
                      Text(
                        'Gemini AI API Kaliti',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasEnvKey
                        ? 'Ilova --dart-define=GEMINI_API_KEY orqali kalit bilan ishga tushirilgan. Pastda shaxsiy kalit bilan almashtirishingiz mumkin.'
                        : 'Jonli Gemini AI Ustoz va AI lug‘at generatorini yoqish uchun API kalitingizni kiriting (kalitsiz ham oflayn AI Ustoz ishlaydi).',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: _obscureKey,
                    decoration: InputDecoration(
                      hintText: 'AIzaSy...',
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _obscureKey = !_obscureKey),
                        icon: Icon(
                          _obscureKey
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await notifier.setGeminiApiKey(_apiKeyController.text);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _apiKeyController.text.trim().isEmpty
                                  ? 'API kalit o‘chirildi. Oflayn AI Ustoz faol.'
                                  : 'Gemini API kaliti muvaffaqiyatli saqlandi! ✨',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('API kalitni saqlash'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // General Preferences & Book Playlists Hub
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.library_music_rounded,
                      color: AppTheme.emerald),
                  title: const Text('Kitoblar va Playlistlar (Kutubxona)'),
                  subtitle: const Text(
                    '1–6 kitob Audio, Workbook, Speaking, 4000 So‘z',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showBookPlaylistsModal(context),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: const Text('Tungi rejim (Dark Mode)'),
                  value: userState.isDarkMode,
                  onChanged: notifier.setDarkMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.explore_rounded),
                  title: const Text('Erkin rejim (Barcha 74 mavzuni ochish)'),
                  subtitle: const Text(
                    'Ketma-ketlikni kutmasdan istalgan mavzuga o‘tish',
                  ),
                  value: userState.freeExploreMode,
                  onChanged: notifier.setFreeExploreMode,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.record_voice_over_rounded),
                  title: const Text('Talaffuz aksenti (TTS)'),
                  trailing: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 'en-GB', label: Text('UK')),
                      ButtonSegment(value: 'en-US', label: Text('US')),
                    ],
                    selected: {userState.ttsAccent},
                    onSelectionChanged: (s) async {
                      await notifier.setTtsAccent(s.first);
                      await VoiceService.instance.speak(
                        'Hello! Welcome to Headway Mastery AI.',
                        accent: s.first,
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Nutq tezligi (Ovoz)',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${userState.ttsSpeed.toStringAsFixed(2)}x',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.emerald,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<double>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 0.65, label: Text('🐢 Sekin')),
                          ButtonSegment(value: 0.80, label: Text('O‘rtacha')),
                          ButtonSegment(value: 0.95, label: Text('Tabiiy')),
                        ],
                        selected: {
                          userState.ttsSpeed <= 0.72
                              ? 0.65
                              : (userState.ttsSpeed >= 0.88 ? 0.95 : 0.80),
                        },
                        onSelectionChanged: (s) async {
                          await notifier.setTtsSpeed(s.first);
                          await VoiceService.instance.speak(
                            'Good morning! Practice English clearly every day.',
                            accent: userState.ttsAccent,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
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
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderTimeRow extends StatelessWidget {
  const _ReminderTimeRow({
    required this.title,
    required this.time,
    required this.onTap,
  });

  final String title;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: ActionChip(
        avatar: const Icon(Icons.access_time_rounded, size: 16),
        label: Text(
          time,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: onTap,
      ),
    );
  }
}
