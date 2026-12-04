import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../data/home_models.dart';

/// Seçili yol haritasının mavi özet kartı.
class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({
    super.key,
    required this.dashboard,
    required this.onContinue,
  });

  final Dashboard dashboard;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const white = AppColors.onPrimary;
    final soft = white.withValues(alpha: 0.85);
    final lines = [
      if (dashboard.lastTopic != null)
        'Son çalıştığın konu: ${dashboard.lastTopic}',
      if (dashboard.nextTopic != null)
        'Sıradaki konu: ${dashboard.nextTopic}'
      else if (dashboard.totalTopics > 0)
        'Tüm konuları tamamladın.',
    ];

    return AppCard(
      color: AppColors.primary,
      radius: AppRadius.hero,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Dar ekranda rozet metni kısalır, yüzde sağda kalır.
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.play_circle_fill,
                          size: 14,
                          color: white,
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Flexible(
                          child: Text(
                            'Devam Eden Öğrenme',
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(color: white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '%${dashboard.percent}',
                style: text.titleSmall?.copyWith(color: white),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${dashboard.areaName} Yol Haritası',
            style: text.titleLarge?.copyWith(color: white),
          ),
          for (final line in lines) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(line, style: text.bodySmall?.copyWith(color: soft)),
          ],
          const SizedBox(height: AppSpacing.md),
          ProgressBar(
            value: dashboard.percent / 100,
            trackColor: white.withValues(alpha: 0.2),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            // Dar ekranda buton alt satıra iner.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                Text(
                  '${dashboard.completedTopics} / ${dashboard.totalTopics} '
                  'konu tamamlandı',
                  style: text.labelMedium?.copyWith(color: soft),
                ),
                FilledButton.icon(
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                    backgroundColor: white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 36),
                  ),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('Kaldığın Yerden Devam Et'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Henüz yol haritası seçilmemişse gösterilir.
class ChooseRoadmapCard extends StatelessWidget {
  const ChooseRoadmapCard({super.key, required this.onChoose});

  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onChoose,
      radius: AppRadius.hero,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const IconTile(icon: Icons.map_outlined),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bir yol haritası seç', style: text.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Bir alan seçtiğinde ilerlemen burada görünür.',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
