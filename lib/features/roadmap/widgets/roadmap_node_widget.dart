import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/topic_model.dart';
import '../../../data/models/user_progress_model.dart';

enum TopicNodeStatus { locked, active, completed }

/// Winding Duolingo-style roadmap node for a single Headway topic (1..74).
class RoadmapNodeWidget extends StatelessWidget {
  const RoadmapNodeWidget({
    required this.topic,
    required this.progress,
    required this.status,
    required this.alignmentOffset,
    required this.onTap,
    super.key,
  });

  final TopicModel topic;
  final TopicProgress progress;
  final TopicNodeStatus status;
  final double alignmentOffset; // -1.0 .. 1.0 winding curve
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bookColor = AppTheme.bookColor(topic.book);
    final isLocked = status == TopicNodeStatus.locked;
    final isCompleted = status == TopicNodeStatus.completed;
    final isActive = status == TopicNodeStatus.active;
    final stars = progress.starCount(topic.videoIds);
    final watchedCount = progress.watchedVideoIds
        .where(topic.videoIds.contains)
        .length;

    final badgeColor = isLocked
        ? Theme.of(context).colorScheme.outline
        : (isCompleted ? AppTheme.emerald : bookColor);

    final statusText = switch (status) {
      TopicNodeStatus.locked => 'Qulflangan',
      TopicNodeStatus.active => 'Faol dars',
      TopicNodeStatus.completed => 'Tugallangan',
    };

    return Padding(
      padding: EdgeInsets.only(
        left: alignmentOffset > 0 ? alignmentOffset * 28 : 0,
        right: alignmentOffset < 0 ? (-alignmentOffset) * 28 : 0,
        bottom: 12,
      ),
      child: Opacity(
        opacity: isLocked ? 0.62 : 1.0,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: isActive
                  ? bookColor
                  : (isCompleted
                      ? AppTheme.emerald.withValues(alpha: 0.65)
                      : Theme.of(context).colorScheme.outline),
              width: isActive ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Circular Topic Number Node
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isLocked
                          ? null
                          : LinearGradient(
                              colors: [
                                badgeColor,
                                badgeColor.withValues(alpha: 0.72),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      color: isLocked
                          ? Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.25)
                          : null,
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: bookColor.withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isLocked
                          ? const Icon(Icons.lock_rounded, size: 22)
                          : isCompleted
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 28,
                                )
                              : Text(
                                  '${topic.id}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: bookColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '#${topic.id} • ${topic.unitTag}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: bookColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              statusText,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: isCompleted
                                        ? AppTheme.emerald
                                        : (isActive ? bookColor : null),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          topic.titleUz,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // 3 Completion Stars (Video + Vocab + Grammar/Sentence)
                            for (int s = 1; s <= 3; s++)
                              Padding(
                                padding: const EdgeInsets.only(right: 2),
                                child: Icon(
                                  s <= stars
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  size: 18,
                                  color: s <= stars
                                      ? AppTheme.amber
                                      : Theme.of(context).colorScheme.outline,
                                ),
                              ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.play_circle_outline_rounded,
                              size: 15,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$watchedCount/${topic.videoIds.length} video',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isLocked
                        ? Icons.lock_outline_rounded
                        : Icons.chevron_right_rounded,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
