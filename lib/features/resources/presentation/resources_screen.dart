import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/link_opener.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../../home/data/home_models.dart';
import '../../home/presentation/home_providers.dart';
import '../../home/presentation/widgets/topic_style.dart';
import '../../profile/presentation/preferences_provider.dart';
import '../../roadmap/data/resource_filter.dart';

class ResourcesScreen extends ConsumerStatefulWidget {
  const ResourcesScreen({super.key});

  @override
  ConsumerState<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends ConsumerState<ResourcesScreen> {
  String? _area;
  String? _level;

  @override
  Widget build(BuildContext context) {
    final resources = ref.watch(resourcesProvider);
    final all = resources.value ?? const <LearningResource>[];
    final areaNames = {for (final r in all) ?r.area}.toList()..sort();

    // Seçili alan alınamazsa kaynaklar tek listede gösterilir.
    final selectedId = ref.watch(preferencesProvider).value?.activeAreaId;
    final selectedArea = ref
        .watch(areasProvider)
        .value
        ?.where((a) => a.id == selectedId)
        .firstOrNull
        ?.name;

    return PageScaffold(
      title: 'Eğitim Kaynakları',
      children: [
        if (all.isNotEmpty) ...[
          Text('Alan', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm alanlar',
            options: areaNames,
            selected: _area,
            onSelected: (value) => setState(() => _area = value),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Seviye', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm seviyeler',
            options: presentLevels(all.map((r) => r.level)),
            selected: _level,
            onSelected: (value) => setState(() => _level = value),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        AsyncSection<List<LearningResource>>(
          value: resources.whenData(
            (list) => [
              for (final resource in list)
                if ((_area == null || resource.area == _area) &&
                    (_level == null || resource.level == _level))
                  resource,
            ],
          ),
          onRetry: () => ref.invalidate(resourcesProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (list) => list.isEmpty,
          emptyMessage: all.isEmpty
              ? 'Henüz kaynak eklenmemiş.'
              : 'Bu filtrelere uyan kaynak yok.',
          builder: (list) => _ResourceList(list, selectedArea: selectedArea),
        ),
      ],
    );
  }
}

/// Seçili alana uyanlar üstte, diğerleri altta.
class _ResourceList extends StatelessWidget {
  const _ResourceList(this.resources, {this.selectedArea});

  final List<LearningResource> resources;
  final String? selectedArea;

  @override
  Widget build(BuildContext context) {
    final suited = <LearningResource>[];
    final others = <LearningResource>[];
    for (final resource in resources) {
      final fits = selectedArea != null && matchesArea(resource, selectedArea!);
      (fits ? suited : others).add(resource);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (suited.isNotEmpty) ...[
          SectionHeader(title: 'Alanına uygun: $selectedArea'),
          const SizedBox(height: AppSpacing.md),
          for (final resource in suited) _ResourceRow(resource),
          if (others.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Diğer kaynaklar'),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
        for (final resource in others) _ResourceRow(resource),
      ],
    );
  }
}

class _ResourceRow extends ConsumerWidget {
  const _ResourceRow(this.resource);

  final LearningResource resource;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    // Açıcı yalnızca http/https adreslerini kabul eder.
    if (!await ref.read(linkOpenerProvider)(resource.url)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final style = topicStyle(
      resource.technology ?? resource.area ?? resource.title,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        key: ValueKey('resource-${resource.id}'),
        onTap: () => _open(context, ref),
        child: Row(
          children: [
            IconTile(icon: style.icon, tone: style.tone),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resource.title, style: text.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (resource.level != null) LevelBadge(resource.level!),
                      if (resource.technology != null)
                        Text(resource.technology!, style: text.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.open_in_new,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
