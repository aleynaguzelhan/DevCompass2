import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/git_repository.dart';

class GitLessonScreen extends ConsumerWidget {
  const GitLessonScreen({super.key, required this.lessonId});

  final int? lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tek ders ucu yok; listeden bulunur.
    final progress = ref.watch(gitProgressProvider);
    final lessons = progress.value?.lessons ?? const <GitLesson>[];
    final index = lessons.indexWhere((l) => l.id == lessonId);
    final lesson = index < 0 ? null : lessons[index];
    final next = index < 0 || index + 1 >= lessons.length
        ? null
        : lessons[index + 1];

    return PageScaffold(
      title: lesson?.title ?? 'Ders',
      children: [
        AsyncSection<GitProgress>(
          value: progress,
          onRetry: () => ref.invalidate(gitProgressProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (_) => lesson == null,
          emptyMessage: 'Bu ders bulunamadı.',
          builder: (_) => _LessonBody(
            key: ValueKey(lesson!.id),
            lesson: lesson,
            next: next,
          ),
        ),
      ],
    );
  }
}

class _LessonBody extends ConsumerStatefulWidget {
  const _LessonBody({super.key, required this.lesson, this.next});

  final GitLesson lesson;
  final GitLesson? next;

  @override
  ConsumerState<_LessonBody> createState() => _LessonBodyState();
}

class _LessonBodyState extends ConsumerState<_LessonBody> {
  bool _saving = false;

  Future<void> _setCompleted(bool completed) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(gitLessonRepositoryProvider)
          .setCompleted(widget.lesson.id, completed);
      if (!mounted) return;
      ref.invalidate(gitProgressProvider);
      await ref.read(gitProgressProvider.future);
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Kaydedilemedi. ${error.message}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    final lesson = widget.lesson;
    final next = widget.next;
    Widget section(String title, String? value) => value == null
        ? const SizedBox.shrink()
        : DetailSection(
            title: title,
            child: Text(value, style: style),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (lesson.level != null) LevelBadge(lesson.level!),
            if (lesson.completed)
              const PillBadge(
                label: 'Tamamlandı',
                tone: AppTone.green,
                icon: Icons.check_circle,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        section('Ders', lesson.description),
        if (lesson.commands != null)
          DetailSection(
            title: 'Örnek komutlar',
            child: CodeBlock(lesson.commands!),
          ),
        section('Görev', lesson.task),
        section('Başarı ölçütü', lesson.successCriterion),
        if (lesson.completed)
          OutlinedButton(
            onPressed: _saving ? null : () => _setCompleted(false),
            child: const Text('Tamamlandı işaretini geri al'),
          )
        else
          FilledButton(
            onPressed: _saving ? null : () => _setCompleted(true),
            child: const Text('Dersi tamamladım'),
          ),
        if (next != null) ...[
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.pushReplacement('/git/${next.id}'),
            child: Text('Sıradaki ders: ${next.title} →'),
          ),
        ],
      ],
    );
  }
}
