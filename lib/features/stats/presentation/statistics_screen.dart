import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/skeleton.dart';
import '../../profile/data/preferences_repository.dart';
import '../../profile/presentation/preferences_provider.dart';
import '../../roadmap/data/roadmap_models.dart';
import '../../roadmap/presentation/roadmap_providers.dart';
import 'stats_providers.dart';

/// Yalnızca backend'in verdiği güncel durum gösterilir; geçmiş (zaman serisi)
/// kaydı olmadığından günlük/haftalık grafik yoktur.
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PageScaffold(
      title: 'İstatistikler',
      children: [
        AsyncSection<UserPreferences>(
          value: ref.watch(preferencesProvider),
          onRetry: () => ref.invalidate(preferencesProvider),
          loading: const Skeleton(height: 240),
          builder: (preferences) => preferences.activeAreaId == null
              ? const _NoRoadmap()
              : _ActiveRoadmap(preferences.activeAreaId!),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _Areas(),
        const _Modules(),
      ],
    );
  }
}

class _NoRoadmap extends StatelessWidget {
  const _NoRoadmap();

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Henüz bir yol haritası seçmedin.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () => context.go('/explore'),
          child: const Text('Keşfet\'e Git'),
        ),
      ],
    ),
  );
}

/// Seçili yol haritasının halkası, seviye çubukları ve sıradaki konuları.
class _ActiveRoadmap extends ConsumerWidget {
  const _ActiveRoadmap(this.areaId);

  final int areaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncSection<Roadmap>(
    value: ref.watch(roadmapProvider(areaId)),
    onRetry: () => ref.invalidate(roadmapProvider(areaId)),
    loading: const Skeleton(height: 240),
    builder: (roadmap) {
      final levels = presentLevels(roadmap.topics.map((t) => t.level));
      final missing = roadmap.topics.where((t) => !t.completed).take(5);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailSection(title: 'Genel ilerleme', child: _Ring(roadmap)),
          if (levels.isNotEmpty)
            DetailSection(
              title: 'Seviyelere göre',
              child: AppCard(
                child: Column(
                  children: [
                    for (final level in levels)
                      _BarRow.of(
                        label: level,
                        topics: roadmap.topics.where((t) => t.level == level),
                      ),
                  ],
                ),
              ),
            ),
          DetailSection(
            title: 'Eksik kaldığın konular',
            child: missing.isEmpty
                ? Text(
                    roadmap.totalTopics == 0
                        ? 'Bu yol haritasında henüz konu yok.'
                        : 'Bu yol haritasındaki tüm konuları tamamladın.',
                  )
                : Column(
                    children: [
                      for (final topic in missing)
                        ListTile(
                          key: ValueKey('missing-${topic.id}'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(topic.title),
                          subtitle: topic.level == null
                              ? null
                              : Text(topic.level!),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(
                            '/roadmap/$areaId/topic/${topic.id}',
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      );
    },
  );
}

class _Ring extends StatelessWidget {
  const _Ring(this.roadmap);

  final Roadmap roadmap;

  static const _size = 144.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Semantics(
              label: 'Genel ilerleme',
              value: '%${roadmap.percent}',
              child: SizedBox.square(
                dimension: _size,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(
                      child: CircularProgressIndicator(
                        value: roadmap.percent / 100,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        color: context.colors.teal,
                        backgroundColor: context.colors.progressTrack,
                      ),
                    ),
                    Center(
                      child: Text(
                        '%${roadmap.percent}',
                        style: text.headlineSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              roadmap.areaName,
              style: text.titleSmall,
              textAlign: TextAlign.center,
            ),
            Text(
              '${roadmap.completedTopics} / ${roadmap.totalTopics} konu',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Etiket, sayı ve altında yatay çubuk.
class _BarRow extends StatelessWidget {
  const _BarRow({
    super.key,
    required this.label,
    required this.detail,
    required this.value,
  });

  factory _BarRow.of({
    required String label,
    required Iterable<RoadmapTopic> topics,
  }) {
    final done = topics.where((t) => t.completed).length;
    return _BarRow(
      key: ValueKey('level-$label'),
      label: label,
      detail: '$done / ${topics.length}',
      value: topics.isEmpty ? 0 : done / topics.length,
    );
  }

  final String label;
  final String detail;
  final double value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: text.labelLarge)),
              const SizedBox(width: AppSpacing.sm),
              Text(detail, style: text.bodySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ProgressBar(value: value),
        ],
      ),
    );
  }
}

/// İlerleme kaydı olan alanlar.
class _Areas extends ConsumerWidget {
  const _Areas();

  @override
  Widget build(BuildContext context, WidgetRef ref) => DetailSection(
    title: 'Alanlara göre',
    child: AsyncSection<MyRoadmaps>(
      value: ref.watch(myRoadmapsProvider),
      onRetry: () => invalidateMyRoadmaps(ref),
      loading: const Skeleton(height: 96),
      builder: (roadmaps) {
        final areas = roadmaps.items.where((r) => r.completedTopics > 0);
        if (areas.isEmpty) return const Text('Henüz tamamladığın konu yok.');
        return AppCard(
          child: Column(
            children: [
              for (final area in areas)
                _BarRow(
                  key: ValueKey('area-${area.areaId}'),
                  label: area.areaName,
                  detail:
                      '%${area.percent} · '
                      '${area.completedTopics} / ${area.totalTopics} konu',
                  value: area.percent / 100,
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _Modules extends ConsumerWidget {
  const _Modules();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget row(String label, AsyncValue<Count> value, String unit) {
      final count = value.hasError ? null : value.value;
      return _BarRow(
        key: ValueKey('module-$label'),
        label: label,
        detail: count != null
            ? '${count.done} / ${count.total} $unit'
            : value.isLoading
            ? '…'
            : '—',
        value: count == null || count.total == 0 ? 0 : count.done / count.total,
      );
    }

    final values = [
      ref.watch(gitCountProvider),
      ref.watch(interviewCountProvider),
      ref.watch(exerciseCountProvider),
      ref.watch(projectCountProvider),
    ];
    final [git, interview, exercises, projects] = values;

    return DetailSection(
      title: 'Diğer modüller',
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row('Git dersleri', git, 'ders'),
            row('Mülakat cevapları', interview, 'soru'),
            row('Alıştırmalar', exercises, 'alıştırma'),
            row('Projeler', projects, 'tamamlandı'),
            if (values.any((v) => v.hasError && !v.isLoading))
              TextButton(
                onPressed: () => invalidateCounts(ref),
                child: const Text('Bazı sayılar alınamadı. Tekrar Dene'),
              ),
          ],
        ),
      ),
    );
  }
}
