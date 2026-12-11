import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/project_repository.dart';
import 'project_providers.dart';

enum _Filter {
  all('Tümü', 'Henüz projen yok.', null),
  planned('Planlanan', 'Planlanan projen yok.', ProjectStatus.planned),
  ongoing('Devam Eden', 'Devam eden projen yok.', ProjectStatus.active),
  done('Tamamlanan', 'Henüz tamamladığın proje yok.', ProjectStatus.done);

  const _Filter(this.label, this.emptyMessage, this.status);

  final String label;
  final String emptyMessage;
  final ProjectStatus? status;

  bool matches(UserProject project) =>
      status == null || project.status == status;
}

class MyProjectsScreen extends ConsumerStatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  ConsumerState<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends ConsumerState<MyProjectsScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(myProjectsProvider);
    final items = projects.value;

    return PageScaffold(
      title: 'Projelerim',
      children: [
        FilledButton.icon(
          onPressed: () => context.push('/my-projects/new'),
          icon: const Icon(Icons.add),
          label: const Text('Yeni Proje'),
        ),
        const SizedBox(height: AppSpacing.md),
        DefaultTabController(
          length: _Filter.values.length,
          child: TabBar(
            onTap: (i) => setState(() => _filter = _Filter.values[i]),
            labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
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
        ),
        const SizedBox(height: AppSpacing.lg),
        AsyncSection<List<UserProject>>(
          value: projects.whenData(
            (list) => list.where(_filter.matches).toList(),
          ),
          onRetry: () => ref.invalidate(myProjectsProvider),
          loading: const Skeleton(height: 220),
          isEmpty: (list) => list.isEmpty,
          emptyMessage: _filter.emptyMessage,
          builder: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final project in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _ProjectCard(
                    project,
                    key: ValueKey('project-${project.id}'),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: () => context.push('/projects'),
          child: const Text('Proje önerilerine göz at'),
        ),
      ],
    );
  }
}

class ProjectStatusBadge extends StatelessWidget {
  const ProjectStatusBadge(this.status, {super.key});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) => PillBadge(
    label: status.label,
    tone: switch (status) {
      ProjectStatus.planned => AppTone.purple,
      ProjectStatus.active => AppTone.blue,
      ProjectStatus.done => AppTone.green,
    },
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.project, {super.key});

  final UserProject project;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = project.steps.length;
    return AppCard(
      onTap: () => context.push('/my-projects/${project.id}'),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProjectStatusBadge(project.status),
            const SizedBox(height: AppSpacing.sm),
            Text(project.name, style: text.titleSmall),
            if (total > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              ProgressBar(value: project.completedSteps / total),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${project.completedSteps} / $total adım',
                style: text.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
