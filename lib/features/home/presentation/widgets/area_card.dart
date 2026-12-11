import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../data/home_models.dart';
import '../home_providers.dart';
import 'topic_style.dart';

/// Kariyer yolu kartı. Konu sayısı ve seviye yol haritasından hesaplanır.
class AreaCard extends ConsumerWidget {
  const AreaCard({super.key, required this.area, required this.onTap});

  final LearningArea area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final style = topicStyle(area.name);
    final summary = ref.watch(roadmapSummaryProvider(area.id));
    // Özet alınamazsa kart bu iki alan olmadan gösterilir.
    final data = summary.hasError ? null : summary.value;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(icon: style.icon, tone: style.tone),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  data?.levelLabel ?? '',
                  textAlign: TextAlign.end,
                  style: text.labelMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            area.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: Text(
              area.description ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
          ),
          Row(
            children: [
              if (data != null)
                Text(
                  '${data.topicCount} konu',
                  style: text.labelMedium?.copyWith(
                    color: style.tone.foreground(context),
                  ),
                )
              else if (summary.isLoading)
                const Skeleton(width: 60, height: 12, radius: AppRadius.tag),
              const Spacer(),
              Icon(
                Icons.arrow_forward,
                size: 18,
                color: style.tone.foreground(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
