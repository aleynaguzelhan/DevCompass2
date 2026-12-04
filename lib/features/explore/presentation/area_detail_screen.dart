import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../../home/data/home_models.dart';
import '../../home/presentation/home_providers.dart';
import '../../home/presentation/widgets/topic_style.dart';
import '../../profile/data/preferences_repository.dart';
import '../../profile/presentation/preferences_provider.dart';
import 'select_area_sheet.dart';

const previewTopicCount = 5;

class AreaDetailScreen extends ConsumerWidget {
  const AreaDetailScreen({super.key, required this.areaId});

  final int? areaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final area = ref
        .watch(areasProvider)
        .whenData((list) => list.where((a) => a.id == areaId).firstOrNull);
    final found = area.hasError ? null : area.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Kariyer Yolu')),
      body: ContentFrame(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AsyncSection<LearningArea?>(
              value: area,
              onRetry: () => ref.invalidate(areasProvider),
              loading: const Skeleton(height: 140),
              isEmpty: (value) => value == null,
              emptyMessage: 'Bu kariyer yolu bulunamadı.',
              builder: (value) => _AreaDetails(value!),
            ),
          ],
        ),
      ),
      bottomNavigationBar: found == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.maxContentWidth,
                    ),
                    child: _SelectButton(found),
                  ),
                ),
              ),
            ),
    );
  }
}

class _AreaDetails extends ConsumerWidget {
  const _AreaDetails(this.area);

  final LearningArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final style = topicStyle(area.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconTile(icon: style.icon, tone: style.tone, size: 56),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: Text(area.name, style: text.headlineSmall)),
          ],
        ),
        if (area.description != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(area.description!, style: text.bodyLarge),
        ],
        const SizedBox(height: AppSpacing.lg),
        AsyncSection<RoadmapSummary>(
          value: ref.watch(roadmapSummaryProvider(area.id)),
          onRetry: () => ref.invalidate(roadmapSummaryProvider(area.id)),
          loading: const Skeleton(height: 280),
          builder: (summary) {
            final preview = summary.topicTitles
                .take(previewTopicCount)
                .toList();
            final rest = summary.topicCount - preview.length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    if (summary.levelLabel != null)
                      PillBadge(
                        label: summary.levelLabel!,
                        tone: style.tone,
                        icon: Icons.signal_cellular_alt,
                      ),
                    PillBadge(
                      label: '${summary.topicCount} konu',
                      tone: style.tone,
                      icon: Icons.menu_book_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'Konular'),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (preview.isEmpty)
                        const Text('Bu yolda henüz konu yok.'),
                      for (final (index, title) in preview.indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '${index + 1}',
                                  style: text.labelLarge?.copyWith(
                                    color: style.tone.foreground(context),
                                  ),
                                ),
                              ),
                              Expanded(child: Text(title)),
                            ],
                          ),
                        ),
                      if (rest > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            've $rest konu daha',
                            style: text.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SelectButton extends ConsumerWidget {
  const _SelectButton(this.area);

  final LearningArea area;

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    UserPreferences current,
  ) async {
    final saved = await showSelectAreaSheet(
      context,
      areaId: area.id,
      areaName: area.name,
      current: current,
    );
    if (!saved || !context.mounted) return;
    ref.invalidate(preferencesProvider);
    ref.invalidate(dashboardProvider);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);

    if (preferences.hasError) {
      return FilledButton(
        onPressed: () => ref.invalidate(preferencesProvider),
        child: const Text('Profil alınamadı · Tekrar Dene'),
      );
    }
    final current = preferences.value;
    if (current == null) {
      return const FilledButton(onPressed: null, child: Text('Yükleniyor...'));
    }
    if (current.activeAreaId == area.id) {
      return const FilledButton(onPressed: null, child: Text('Seçili Yol ✓'));
    }
    return FilledButton(
      onPressed: () => _select(context, ref, current),
      child: const Text('Bu Yolu Seç'),
    );
  }
}
