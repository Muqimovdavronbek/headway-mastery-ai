import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Celebratory modal displayed the moment today's 3-topic mission is completed.
Future<void> showMissionCompleteModal(
  BuildContext context, {
  required int completedDay,
  required int streakDays,
  required int totalXp,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.emerald, AppTheme.indigo],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Tabriklaymiz! 🎉',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '$completedDay-kun topshirig‘i 100% yakunlandi! Bugungi qolgan barcha eslatmalar avtomatik o‘chirildi.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _BadgeStat(
                    icon: '🔥',
                    value: '$streakDays kun',
                    label: 'Streak',
                  ),
                  _BadgeStat(
                    icon: '⚡',
                    value: '+100 XP',
                    label: 'Kunlik bonus',
                  ),
                  _BadgeStat(
                    icon: '🏆',
                    value: '$totalXp XP',
                    label: 'Jami ball',
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Ajoyib, davom etamiz!'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _BadgeStat extends StatelessWidget {
  const _BadgeStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
