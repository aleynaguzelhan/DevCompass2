import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/link_opener.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../ai/data/prompt_builder.dart';
import '../../ai/presentation/ai_answer.dart';
import '../../ai/presentation/project_plan.dart';
import '../data/resource_filter.dart';
import '../data/roadmap_models.dart';
import '../data/topic_cycle.dart';

/// Öğrenme döngüsü bölümleri. Verisi olmayan bölüm gösterilmez.
class TopicSections extends ConsumerWidget {
  const TopicSections({
    super.key,
    required this.cycle,
    required this.areaName,
    required this.topic,
  });

  final TopicCycle cycle;
  final String areaName;
  final RoadmapTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final resourceLines = _lines(cycle.resourceText);
    final resources = [
      for (final resource in cycle.resources)
        if (isRelevantResource(
          resource,
          areaName: areaName,
          topicTitle: topic.title,
          topicLevel: topic.level,
        ))
          resource,
    ];
    // Katalogda konuya özel proje varsa konunun kendi önerisi de korunur.
    final showProjectText =
        cycle.projectText != null &&
        !cycle.projects.any((p) => p.description == cycle.projectText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: AiCard(
            tasks: const [
              AiTask.explainTopic,
              AiTask.topicExercise,
              AiTask.topicQuiz,
              AiTask.topicExample,
            ],
            onSelected: (task) =>
                showAiTask(context, ref, task: task, focus: _focus),
          ),
        ),
        if (cycle.description != null || cycle.prerequisites != null)
          _Section(
            title: 'Bu konuda ne öğreneceksin',
            children: [
              if (cycle.description != null)
                Text(cycle.description!, style: text.bodyLarge),
              if (cycle.prerequisites != null)
                _Labeled('Ön koşullar', cycle.prerequisites!),
            ],
          ),
        if (resources.isNotEmpty || resourceLines.isNotEmpty)
          _Section(
            title: 'Önerilen Kaynaklar',
            children: [
              // Konuya özel öneri bağlantılardan önce ve vurgulu.
              if (resourceLines.isNotEmpty)
                _Recommended(
                  children: [
                    for (final line in resourceLines)
                      if (webUri(line) != null)
                        _Link(
                          title: line,
                          onTap: () => _open(context, ref, line),
                        )
                      else
                        Text(line),
                  ],
                ),
              for (final resource in resources)
                _Link(
                  title: resource.title,
                  subtitle: [?resource.technology, ?resource.level].join(' · '),
                  onTap: () => _open(context, ref, resource.url),
                ),
            ],
          ),
        if (cycle.practiceText != null || cycle.exercises.isNotEmpty)
          _Section(
            title: 'Pratik Görevler',
            children: [
              for (final line in _lines(cycle.practiceText)) _Bullet(line),
              for (final exercise in cycle.exercises)
                _Expandable(
                  title: exercise.title,
                  subtitle: exercise.difficulty,
                  children: [
                    if (exercise.problem != null) Text(exercise.problem!),
                    if (exercise.sample != null)
                      _Labeled('Örnek', exercise.sample!),
                    if (exercise.constraints != null)
                      _Labeled('Kısıtlar', exercise.constraints!),
                    if (exercise.hint != null)
                      _Labeled('İpucu', exercise.hint!),
                  ],
                ),
            ],
          ),
        if (showProjectText || cycle.projects.isNotEmpty)
          _Section(
            title: 'Örnek Proje',
            onSeeAll: () => context.push('/projects'),
            children: [
              if (showProjectText) Text(cycle.projectText!),
              // Katalogda proje yoksa konunun kendi önerisi planlanır.
              if (cycle.projects.isEmpty)
                _PlanButton(
                  () => showProjectPlan(
                    context,
                    ref,
                    name: '${topic.title} mini projesi',
                    area: areaName,
                    level: topic.level,
                    description: cycle.projectText,
                  ),
                ),
              for (final project in cycle.projects) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(project.title, style: text.titleSmall),
                if (project.description != null) Text(project.description!),
                // Kalıp adımlar her konuda aynı olduğu için gösterilmez.
                if (!project.isTemplate) ...[
                  if (project.steps != null)
                    _Labeled('Geliştirme adımları', project.steps!),
                  if (project.testScenarios != null)
                    _Labeled('Kontrol listesi', project.testScenarios!),
                ],
                _PlanButton(
                  () => showProjectPlan(
                    context,
                    ref,
                    name: project.title,
                    area: areaName,
                    level: project.level ?? topic.level,
                    description: project.description,
                  ),
                ),
              ],
            ],
          ),
        if (cycle.questions.isNotEmpty)
          _Section(
            // Backend soruları konuya göre değil alana göre de seçebiliyor.
            title: 'Bu alandan mülakat soruları',
            onSeeAll: () => context.push(
              Uri(
                path: '/interview',
                queryParameters: {'yol': areaName},
              ).toString(),
            ),
            children: [
              for (final question in cycle.questions)
                _Expandable(
                  title: question.question,
                  children: [
                    if (question.expectation != null)
                      _Labeled('Cevapta beklenen', question.expectation!),
                  ],
                ),
            ],
          ),
      ],
    );
  }

  /// AI düğmelerine eklenen konu bilgisi.
  AiFocus get _focus => AiFocus(
    heading: 'Konu',
    subject: topic.title,
    area: areaName,
    fields: [
      ('Konu seviyesi', topic.level),
      ('Açıklama', cycle.description ?? topic.description),
    ],
  );

  static List<String> _lines(String? value) => [
    for (final line in (value ?? '').split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  Future<void> _open(BuildContext context, WidgetRef ref, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await ref.read(linkOpenerProvider)(url)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.onSeeAll});

  final String title;
  final List<Widget> children;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: title, onSeeAll: onSeeAll),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanButton extends StatelessWidget {
  const _PlanButton(this.onPressed);

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.auto_awesome, size: 18),
      label: Text(AiTask.planProject.label),
    ),
  );
}

/// Mavi zeminli "Önerilen" kutusu.
class _Recommended extends StatelessWidget {
  const _Recommended({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Material: içindeki bağlantıların dokunma efekti zeminin üstünde görünsün.
    return Material(
      color: AppTone.blue.background(context),
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Önerilen',
              style: text.labelLarge?.copyWith(color: context.colors.primary),
            ),
            const SizedBox(height: AppSpacing.xs),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(value),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•'),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.title, required this.onTap, this.subtitle = ''});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: Icon(
        Icons.open_in_new,
        size: 18,
        color: context.colors.primary,
      ),
      onTap: onTap,
    );
  }
}

class _Expandable extends StatelessWidget {
  const _Expandable({
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      children: children,
    );
  }
}
