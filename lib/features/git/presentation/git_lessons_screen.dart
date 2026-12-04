import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/git_repository.dart';

class GitLessonsScreen extends ConsumerWidget {
  const GitLessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return PageScaffold(
      title: 'Git ve GitHub',
      children: [
        AsyncSection<GitProgress>(
          value: ref.watch(gitProgressProvider),
          onRetry: () => ref.invalidate(gitProgressProvider),
          loading: const Skeleton(height: 320),
          isEmpty: (progress) => progress.lessons.isEmpty,
          emptyMessage: 'Henüz ders eklenmemiş.',
          builder: (progress) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '%${progress.percent} Tamamlandı',
                      style: text.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ProgressBar(value: progress.percent / 100),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${progress.completed} / ${progress.total} ders',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final lesson in progress.lessons)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _LessonCard(
                    lesson,
                    key: ValueKey('lesson-${lesson.id}'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard(this.lesson, {super.key});

  final GitLesson lesson;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: () => context.push('/git/${lesson.id}'),
      child: Row(
        children: [
          Icon(
            lesson.completed ? Icons.check_circle : Icons.circle_outlined,
            color: lesson.completed
                ? AppTone.green.foreground(context)
                : context.colors.iconInactive,
            semanticLabel: lesson.completed ? 'Tamamlandı' : 'Tamamlanmadı',
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lesson.order}. ${lesson.title}',
                  style: text.titleSmall,
                ),
                if (lesson.level != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  LevelBadge(lesson.level!),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.colors.textSecondary),
        ],
      ),
    );
  }
}
