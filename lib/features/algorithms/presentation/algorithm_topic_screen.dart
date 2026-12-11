import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../../ai/data/prompt_builder.dart';
import '../../ai/presentation/ai_answer.dart';
import '../data/algorithm_repository.dart';
import '../data/simulation.dart';
import 'algorithm_providers.dart';
import 'exercise_card.dart';
import 'simulator.dart';

class AlgorithmTopicScreen extends ConsumerWidget {
  const AlgorithmTopicScreen({super.key, required this.topicId});

  final int? topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tek konu ucu yok; listeden bulunur.
    final topic = ref
        .watch(algorithmTopicsProvider)
        .whenData((list) => list.where((t) => t.id == topicId).firstOrNull);
    final found = topic.value;

    return PageScaffold(
      title: found?.title ?? 'Algoritma konusu',
      children: [
        AsyncSection<AlgorithmTopic?>(
          value: topic,
          onRetry: () => ref.invalidate(algorithmTopicsProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (value) => value == null,
          emptyMessage: 'Bu konu bulunamadı.',
          builder: (value) => _TopicBody(value!),
        ),
      ],
    );
  }
}

/// Çalışma mantığını cümle ve noktalı virgüllerden adımlara böler.
List<String> splitSteps(String logic) => logic
    .split(RegExp(r'(?<=[.;])\s+'))
    .map((step) => step.trim().replaceFirst(RegExp(r';$'), ''))
    .where((step) => step.isNotEmpty)
    .toList();

class _TopicBody extends ConsumerWidget {
  const _TopicBody(this.topic);

  final AlgorithmTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final steps = splitSteps(topic.logic ?? '');
    final simulation = SimulationKind.forTitle(topic.title);
    final isCode = topic.language != commonLanguage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            PillBadge(
              label: isCode ? topic.language : 'Tüm diller',
              tone: AppTone.orange,
            ),
            if (topic.level != null) LevelBadge(topic.level!),
            if (topic.category != null) PillBadge(label: topic.category!),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => showAiTask(
            context,
            ref,
            task: AiTask.explainAlgorithm,
            focus: AiFocus(
              heading: 'Algoritma konusu',
              subject: topic.title,
              fields: [
                ('Programlama dili', isCode ? topic.language : null),
                ('Konu seviyesi', topic.level),
                ('Açıklama', topic.description),
                ('Çalışma mantığı', topic.logic),
              ],
            ),
          ),
          icon: const Icon(Icons.auto_awesome),
          label: Text(AiTask.explainAlgorithm.label),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (topic.description != null)
          DetailSection(
            title: 'Açıklama',
            child: Text(topic.description!, style: text.bodyLarge),
          ),
        if (steps.isNotEmpty)
          DetailSection(
            title: 'Adım adım çözüm',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (steps.length == 1)
                  Text(steps.single, style: text.bodyLarge)
                else
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        '${i + 1}. ${steps[i]}',
                        style: text.bodyLarge,
                      ),
                    ),
              ],
            ),
          ),
        if (simulation != null)
          DetailSection(
            title: 'Görsel Simülasyon',
            child: AlgorithmSimulator(kind: simulation),
          ),
        if (topic.timeComplexity != null || topic.spaceComplexity != null)
          DetailSection(
            title: 'Karmaşıklık',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (topic.timeComplexity != null)
                  Text('Zaman: ${topic.timeComplexity}', style: text.bodyLarge),
                if (topic.spaceComplexity != null)
                  Text('Alan: ${topic.spaceComplexity}', style: text.bodyLarge),
              ],
            ),
          ),
        if (topic.example != null)
          DetailSection(
            title: isCode ? 'Örnek kod' : 'Örnek',
            child: isCode
                ? CodeBlock(topic.example!)
                : Text(topic.example!, style: text.bodyLarge),
          ),
        _Exercises(topic.id),
      ],
    );
  }
}

class _Exercises extends ConsumerWidget {
  const _Exercises(this.topicId);

  final int topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises = ref.watch(algorithmExercisesProvider(topicId));
    final results = ref.watch(exerciseResultsProvider);
    // Alıştırması olmayan konuda bölüm hiç görünmez.
    if (exercises.value?.isEmpty ?? false) return const SizedBox.shrink();

    // Önceki cevap kutuya yazılacağı için sonuçlar da beklenir.
    if (results.isLoading && !results.hasValue && !results.hasError) {
      return const Skeleton(height: 160);
    }

    return AsyncSection<List<AlgorithmExercise>>(
      value: exercises,
      onRetry: () => ref.invalidate(algorithmExercisesProvider(topicId)),
      loading: const Skeleton(height: 160),
      builder: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (results.hasError)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: Text('Önceki cevapların yüklenemedi.'),
            ),
          for (final exercise in list)
            DetailSection(
              key: ValueKey('exercise-${exercise.id}'),
              title: 'Alıştırma: ${exercise.title}',
              child: ExerciseCard(
                topicId: topicId,
                exercise: exercise,
                result: results.value?[exercise.id],
              ),
            ),
        ],
      ),
    );
  }
}
