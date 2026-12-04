import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/project_repository.dart';
import 'project_providers.dart';

class ProjectSuggestionsScreen extends ConsumerStatefulWidget {
  const ProjectSuggestionsScreen({super.key});

  @override
  ConsumerState<ProjectSuggestionsScreen> createState() =>
      _ProjectSuggestionsScreenState();
}

class _ProjectSuggestionsScreenState
    extends ConsumerState<ProjectSuggestionsScreen> {
  String? _area;
  String? _level;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final suggestions = ref.watch(projectSuggestionsProvider);
    final all = suggestions.value ?? const <ProjectSuggestion>[];
    final areas = {for (final p in all) p.area}.toList()..sort();
    final mine = ref.watch(myProjectsProvider).value;

    return PageScaffold(
      title: 'Proje Önerileri',
      children: [
        AppCard(
          onTap: () => context.push('/my-projects'),
          child: Row(
            children: [
              const IconTile(icon: Icons.folder_outlined),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  mine == null ? 'Projelerim' : 'Projelerim (${mine.length})',
                  style: text.titleSmall,
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (all.isNotEmpty) ...[
          Text('Alan', style: text.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm alanlar',
            options: areas,
            selected: _area,
            onSelected: (value) => setState(() => _area = value),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Zorluk', style: text.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm zorluklar',
            options: presentLevels(all.map((p) => p.level)),
            selected: _level,
            onSelected: (value) => setState(() => _level = value),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        AsyncSection<List<ProjectSuggestion>>(
          value: suggestions.whenData(
            (list) => [
              for (final p in list)
                if ((_area == null || p.area == _area) &&
                    (_level == null || p.level == _level))
                  p,
            ],
          ),
          onRetry: () => ref.invalidate(projectSuggestionsProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (list) => list.isEmpty,
          emptyMessage: all.isEmpty
              ? 'Henüz proje önerisi eklenmemiş.'
              : 'Bu filtrelere uyan proje yok.',
          builder: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final suggestion in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppCard(
                    key: ValueKey('suggestion-${suggestion.id}'),
                    onTap: () => context.push('/projects/${suggestion.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(suggestion.title, style: text.titleSmall),
                        if (suggestion.purpose != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            suggestion.purpose!,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            LevelBadge(suggestion.level),
                            PillBadge(
                              label: suggestion.area,
                              tone: AppTone.orange,
                            ),
                            if (addedProject(mine ?? const [], suggestion) !=
                                null)
                              const PillBadge(
                                label: 'Projelerimde',
                                tone: AppTone.green,
                                icon: Icons.check,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
