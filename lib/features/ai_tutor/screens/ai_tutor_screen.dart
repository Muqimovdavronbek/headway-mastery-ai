import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ai_tutor_service.dart';
import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/chat_message_model.dart';
import '../../../providers/app_providers.dart';

/// Proactive, context-aware AI Tutor screen ("AI Ustoz") with 3 chat modes,
/// roleplay scenarios, TTS playback, and STT voice input.
class AiTutorScreen extends ConsumerStatefulWidget {
  const AiTutorScreen({super.key});

  @override
  ConsumerState<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends ConsumerState<AiTutorScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(aiChatProvider.notifier).ensureProactiveDailyCheckIn();
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    VoiceService.instance.stopListening();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    if (_isListening) {
      await VoiceService.instance.stopListening();
      if (mounted) setState(() => _isListening = false);
    }
    await ref.read(aiChatProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      await VoiceService.instance.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final started = await VoiceService.instance.startListening(
      onResult: (words) {
        if (!mounted) return;
        setState(() {
          _inputController.text = words;
          _inputController.selection = TextSelection.fromPosition(
            TextPosition(offset: _inputController.text.length),
          );
        });
      },
      onDone: () {
        if (mounted) setState(() => _isListening = false);
      },
    );

    if (!mounted) return;
    if (started) {
      setState(() => _isListening = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mikrofon yoki nutqni tanish ruxsati berilmagan (yoki ushbu qurilmada mavjud emas).',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(aiChatProvider);
    final userState = ref.watch(userProgressProvider);
    final metrics = ref.watch(roadmapMetricsProvider);
    final aiService = ref.watch(aiTutorServiceProvider);
    final hasLiveKey = aiService.resolveApiKey(userState.geminiApiKey).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Ustoz'),
            Text(
              '${metrics.currentDay}-kun • ${hasLiveKey ? "Gemini AI faol ✨" : "Oflayn rejim (API kalit qo‘shish mumkin)"}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Yangi mashq boshlash',
            onPressed: () async {
              await ref.read(aiChatProvider.notifier).startNewPractice();
              _scrollToBottom();
            },
            icon: const Icon(Icons.auto_fix_high_rounded),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'clear') {
                await ref.read(aiChatProvider.notifier).clearChat();
                _scrollToBottom();
              } else if (value == 'api') {
                context.go('/profile');
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'api',
                child: Text('Gemini API kalitini sozlash'),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Text('Suhbatni tozalash'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Mode Segmented Selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: SegmentedButton<AiChatMode>(
              showSelectedIcon: false,
              segments: [
                for (final mode in AiChatMode.values)
                  ButtonSegment<AiChatMode>(
                    value: mode,
                    label: Text(
                      mode.labelUz,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
              selected: {chatState.mode},
              onSelectionChanged: (selection) async {
                await ref
                    .read(aiChatProvider.notifier)
                    .setMode(selection.first);
                _scrollToBottom();
              },
            ),
          ),

          // Roleplay Scenario Picker (when in Suhbat mode)
          if (chatState.mode == AiChatMode.roleplay)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final scenario in AiTutorService.roleplayScenarios)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(scenario.titleUz),
                        selected: chatState.roleplayScenario?.id == scenario.id,
                        selectedColor: AppTheme.indigo.withValues(alpha: 0.24),
                        onSelected: (_) async {
                          await ref
                              .read(aiChatProvider.notifier)
                              .selectRoleplayScenario(scenario);
                          _scrollToBottom();
                        },
                      ),
                    ),
                ],
              ),
            ),

          // Context Bar + Proactive Starter Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Faol rejim: ${chatState.mode.subtitleUz}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(aiChatProvider.notifier).startNewPractice();
                    _scrollToBottom();
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: const Text(
                    'Yangi mashq boshlash',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          // Chat Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount:
                  chatState.messages.length + (chatState.isSending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= chatState.messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Chip(
                        avatar: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        label: Text('AI Ustoz yozmoqda...'),
                      ),
                    ),
                  );
                }

                final msg = chatState.messages[index];
                return _ChatBubble(
                  message: msg,
                  accent: userState.ttsAccent,
                );
              },
            ),
          ),

          // Input Bar with Microphone + Send
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(color: Theme.of(context).colorScheme.outline),
                ),
              ),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: _isListening
                        ? 'Tinglashni to‘xtatish'
                        : 'Ovoz bilan gapirish',
                    style: IconButton.styleFrom(
                      backgroundColor: _isListening
                          ? AppTheme.rose.withValues(alpha: 0.25)
                          : null,
                    ),
                    onPressed: _toggleMic,
                    icon: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _isListening ? AppTheme.rose : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: _isListening
                            ? 'Ingliz tilida gapiring...'
                            : 'Inglizcha gap yozing yoki savol bering...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.emerald,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: chatState.isSending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.accent});

  final AiChatMessage message;
  final String accent;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final bg = isUser
        ? AppTheme.indigo
        : Theme.of(context).colorScheme.surface;
    final fg = isUser ? Colors.white : Theme.of(context).colorScheme.onSurface;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser
              ? null
              : Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: AppTheme.emerald,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      message.isProactive
                          ? 'AI Ustoz • Kunlik mashq'
                          : 'AI Ustoz',
                      style: const TextStyle(
                        color: AppTheme.emerald,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            SelectableText(
              message.text.replaceAll('**', ''),
              style: TextStyle(
                color: fg,
                height: 1.45,
                fontSize: 14,
              ),
            ),
            if (!isUser) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => VoiceService.instance.speak(
                      message.englishSpeechText ?? message.text,
                      accent: accent,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.emerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.volume_up_rounded,
                            size: 15,
                            color: AppTheme.emerald,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Talaffuzni tinglash',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => VoiceService.instance.speak(
                      message.englishSpeechText ?? message.text,
                      accent: accent,
                      slow: true,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.sky.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '🐢 Sekin',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.sky,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
