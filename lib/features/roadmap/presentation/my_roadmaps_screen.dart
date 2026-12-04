import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/skeleton.dart';
import '../../home/presentation/widgets/topic_style.dart';
import '../data/roadmap_models.dart';
import 'roadmap_providers.dart';

enum _Filter {
  all('Tümü', 'Henüz bir yol haritası yok.'),
  ongoing('Devam Eden', 'Devam eden yol haritan yok.'),
  done('Tamamlanan', 'Henüz tamamladığın bir yol haritası yok.');

  const _Filter(this.label, this.emptyMessage);

  final String label;
  final String emptyMessage;

  bool matches(Roadmap roadmap) => switch (this) {
    all => true,
    ongoing => !roadmap.isCompleted,
    done => roadmap.isCompleted,
  };
}

class MyRoadmapsScreen extends ConsumerWidget {
  const MyRoadmapsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    invalidateMyRoadmaps(ref);
    try {
      await ref.read(myRoadmapsProvider.future);
    } catch (_) {
      // Hata ekranda gösterilir.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final value = ref.watch(myRoadmapsProvider);
    final items = value.hasError ? null : value.value?.items;

    return SafeArea(
      child: DefaultTabController(
        length: _Filter.values.length,
        child: ContentFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                // Dar ekranda bağlantı alt satıra iner.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Yol Haritalarım', style: text.headlineSmall),
                    TextButton.icon(
                      onPressed: () => context.push('/statistics'),
                      icon: const Icon(Icons.bar_chart),
                      label: const Text('İstatistikler'),
                    ),
                  ],
                ),
              ),
              TabBar(
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                tabs: [
                  for (final filter in _Filter.values)
                    Tab(
                      // Dar ekranda yazı kesilmek yerine küçülür.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          items == null
                              ? filter.label
                              : '${filter.label} '
                                    '(${items.where(filter.matches).length})',
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: items != null && items.isNotEmpty
                    ? TabBarView(
                        children: [
                          for (final filter in _Filter.values)
                            _list(
                              ref,
                              items.where(filter.matches).toList(),
                              filter.emptyMessage,
                            ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          if (items != null)
                            const _NothingSelected()
                          else
                            AsyncSection<MyRoadmaps>(
                              value: value,
                              onRetry: () => invalidateMyRoadmaps(ref),
                              loading: const Column(
                                children: [
                                  Skeleton(height: 132),
                                  SizedBox(height: AppSpacing.md),
                                  Skeleton(height: 132),
                                ],
                              ),
                              builder: (_) => const SizedBox.shrink(),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(WidgetRef ref, List<Roadmap> items, String emptyMessage) {
    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (items.isEmpty)
            AppCard(child: Text(emptyMessage, textAlign: TextAlign.center)),
          for (final roadmap in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: RoadmapCard(
                key: ValueKey('roadmap-${roadmap.areaId}'),
                roadmap: roadmap,
              ),
            ),
        ],
      ),
    );
  }
}

class RoadmapCard extends StatelessWidget {
  const RoadmapCard({super.key, required this.roadmap});

  final Roadmap roadmap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = topicStyle(roadmap.areaName);
    return AppCard(
      onTap: () => context.push('/roadmap/${roadmap.areaId}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: style.icon, tone: style.tone),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (roadmap.levelLabel != null)
                      PillBadge(label: roadmap.levelLabel!, tone: style.tone),
                    if (roadmap.isCompleted)
                      const PillBadge(
                        label: 'Tamamlandı',
                        tone: AppTone.green,
                        icon: Icons.check_circle,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(roadmap.areaName, style: text.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text('%${roadmap.percent} Tamamlandı', style: text.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                ProgressBar(value: roadmap.percent / 100),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${roadmap.completedTopics} / ${roadmap.totalTopics} konu',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NothingSelected extends StatelessWidget {
  const _NothingSelected();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Icon(Icons.map_outlined, size: 40, color: context.colors.primary),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Henüz bir yol haritası seçmedin',
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () => context.go('/explore'),
            child: const Text('Keşfet\'e Git'),
          ),
        ],
      ),
    );
  }
}
