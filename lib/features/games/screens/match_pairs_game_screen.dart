import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vocab_card_model.dart';
import '../../../providers/app_providers.dart';

/// Timed 6-pair vocabulary matching grid ("Juftini Top") with combo bonus XP.
class MatchPairsGameScreen extends ConsumerStatefulWidget {
  const MatchPairsGameScreen({this.book, super.key});

  final int? book;

  @override
  ConsumerState<MatchPairsGameScreen> createState() =>
      _MatchPairsGameScreenState();
}

class _MatchPairsGameScreenState extends ConsumerState<MatchPairsGameScreen> {
  late List<VocabCardModel> _pairs;
  late List<VocabCardModel> _leftEn;
  late List<VocabCardModel> _rightUz;

  String? _selectedEnId;
  String? _selectedUzId;
  final Set<String> _matchedIds = {};
  String? _wrongFlashId;

  int _elapsedSeconds = 0;
  int _combo = 0;
  int _maxCombo = 0;
  int _earnedXp = 0;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startNewRound() {
    _timer?.cancel();
    final deck = ref.read(vocabProvider);
    var pool = widget.book != null && widget.book! > 0
        ? deck.where((c) => c.book == widget.book).toList()
        : [...deck];
    if (pool.length < 6) pool = [...deck];
    pool.shuffle();

    _pairs = pool.take(6).toList();
    _leftEn = [..._pairs]..shuffle();
    _rightUz = [..._pairs]..shuffle();
    _selectedEnId = null;
    _selectedUzId = null;
    _matchedIds.clear();
    _wrongFlashId = null;
    _elapsedSeconds = 0;
    _combo = 0;
    _maxCombo = 0;
    _earnedXp = 0;
    _completed = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_completed) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  void _selectEn(VocabCardModel card) {
    if (_matchedIds.contains(card.id)) return;
    VoiceService.instance.speak(
      card.word,
      accent: ref.read(userProgressProvider).ttsAccent,
    );
    setState(() => _selectedEnId = card.id);
    _checkMatch();
  }

  void _selectUz(VocabCardModel card) {
    if (_matchedIds.contains(card.id)) return;
    setState(() => _selectedUzId = card.id);
    _checkMatch();
  }

  Future<void> _checkMatch() async {
    if (_selectedEnId == null || _selectedUzId == null) return;

    if (_selectedEnId == _selectedUzId) {
      final matchedId = _selectedEnId!;
      setState(() {
        _matchedIds.add(matchedId);
        _selectedEnId = null;
        _selectedUzId = null;
        _combo++;
        if (_combo > _maxCombo) _maxCombo = _combo;
        _earnedXp += 10 + (_combo * 2);
      });

      await ref.read(vocabProvider.notifier).reviewCard(matchedId, 4);

      if (_matchedIds.length == _pairs.length) {
        _timer?.cancel();
        final speedBonus = (_elapsedSeconds <= 35) ? 25 : 10;
        setState(() {
          _completed = true;
          _earnedXp += speedBonus;
        });
        await ref.read(userProgressProvider.notifier).addXp(_earnedXp);
      }
    } else {
      final wrongEn = _selectedEnId!;
      setState(() {
        _combo = 0;
        _wrongFlashId = wrongEn;
      });
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() {
        _selectedEnId = null;
        _selectedUzId = null;
        _wrongFlashId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Juftini Top (6 juftlik)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Row(
              children: [
                Text(
                  '⏱ ${_elapsedSeconds}s  •  🔥 x$_combo',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _completed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.stars_rounded,
                          color: AppTheme.amber,
                          size: 64,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Barcha juftliklar topildi! 🎉',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Vaqt: $_elapsedSeconds soniya • Eng katta combo: x$_maxCombo',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '+$_earnedXp XP qo‘shildi! ⚡',
                          style: const TextStyle(
                            color: AppTheme.emerald,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Chiqish'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => setState(_startNewRound),
                                child: const Text('Yangi raund'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Chapdan inglizcha so‘zni, o‘ngdan uning o‘zbekcha tarjimasini tanlang!',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: ListView.separated(
                            itemCount: _leftEn.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final card = _leftEn[index];
                              final matched = _matchedIds.contains(card.id);
                              final selected = _selectedEnId == card.id;
                              final wrong = _wrongFlashId == card.id;
                              return _MatchTile(
                                text: card.word,
                                matched: matched,
                                selected: selected,
                                wrong: wrong,
                                onTap: () => _selectEn(card),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _rightUz.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final card = _rightUz[index];
                              final matched = _matchedIds.contains(card.id);
                              final selected = _selectedUzId == card.id;
                              final wrong = _wrongFlashId != null && selected;
                              return _MatchTile(
                                text: card.translationUz,
                                matched: matched,
                                selected: selected,
                                wrong: wrong,
                                onTap: () => _selectUz(card),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.text,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.onTap,
  });

  final String text;
  final bool matched;
  final bool selected;
  final bool wrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = wrong
        ? AppTheme.rose
        : (matched
            ? AppTheme.emerald
            : (selected
                ? AppTheme.indigo
                : Theme.of(context).colorScheme.outline));
    final bgColor = wrong
        ? AppTheme.rose.withValues(alpha: 0.2)
        : (matched
            ? AppTheme.emerald.withValues(alpha: 0.16)
            : (selected ? AppTheme.indigo.withValues(alpha: 0.18) : null));

    return AnimatedOpacity(
      opacity: matched ? 0.45 : 1.0,
      duration: const Duration(milliseconds: 220),
      child: Card(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor, width: selected || wrong ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: matched ? null : onTap,
          child: Container(
            height: 68,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}
