import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../projects/data/project_repository.dart';
import '../../projects/presentation/project_providers.dart';
import '../data/prompt_builder.dart';
import 'ai_answer.dart';

/// Projeyi adımlara bölen AI planını açar. Proje "Projelerim"de ise (ada göre)
/// plandaki adımlar projeye eklenebilir.
Future<void> showProjectPlan(
  BuildContext context,
  WidgetRef ref, {
  required String name,
  int? projectId,
  String? area,
  String? level,
  String? description,
  String? technologies,
  String? goals,
  List<String> existingSteps = const [],
}) => showAiTask(
  context,
  ref,
  task: AiTask.planProject,
  focus: AiFocus(
    heading: 'Proje',
    subject: name,
    area: area,
    fields: [
      ('Proje seviyesi', level),
      ('Açıklama', description),
      ('Teknolojiler', technologies),
      ('Hedefler', goals),
      ('Mevcut adımlar', existingSteps.join('; ')),
    ],
  ),
  actions: (answer) =>
      _AddPlanSteps(projectId: projectId, projectName: name, answer: answer),
);

class _AddPlanSteps extends ConsumerStatefulWidget {
  const _AddPlanSteps({
    required this.projectId,
    required this.projectName,
    required this.answer,
  });

  /// Projelerim detayından açıldıysa bellidir; yoksa ada göre bulunur.
  final int? projectId;

  final String projectName;
  final String answer;

  @override
  ConsumerState<_AddPlanSteps> createState() => _AddPlanStepsState();
}

class _AddPlanStepsState extends ConsumerState<_AddPlanSteps> {
  bool _saving = false;
  String? _message;

  /// Aynı adlı adım ikinci kez eklenmez.
  Future<void> _add(UserProject project, List<String> titles) async {
    final repository = ref.read(projectRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    var order = project.steps.fold(0, (m, s) => s.order > m ? s.order : m);
    var added = 0;
    setState(() {
      _saving = true;
      _message = null;
    });
    String message;
    try {
      for (final title in titles) {
        await repository.addStep(project.id, title: title, order: ++order);
        added++;
      }
      message = '$added adım eklendi.';
    } on ApiException catch (error) {
      message = '$added adım eklendi, kalanı eklenemedi. ${error.message}';
    }
    // Eklenenler görünsün; tekrar denemede yinelenmesin.
    container.invalidate(myProjectsProvider);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = planSteps(widget.answer);
    if (steps.isEmpty) {
      return const Text('Yanıtta eklenebilecek numaralı adım bulunamadı.');
    }
    final projects = ref.watch(myProjectsProvider);
    if (projects.hasError && !projects.isLoading) {
      return TextButton(
        onPressed: () => ref.invalidate(myProjectsProvider),
        child: const Text('Projelerim yüklenemedi. Tekrar Dene'),
      );
    }
    final list = projects.value;
    final project = list
        ?.where(
          (p) => widget.projectId != null
              ? p.id == widget.projectId
              : p.name.toLowerCase() == widget.projectName.toLowerCase(),
        )
        .firstOrNull;
    if (list != null && project == null) {
      return const Text(
        'Adımları eklemek için bu proje önce Projelerim\'de olmalı.',
      );
    }
    final known = {
      for (final step in project?.steps ?? const <ProjectStep>[])
        step.title.trim().toLowerCase(),
    };
    final missing = [
      for (final step in steps)
        if (known.add(step.toLowerCase())) step,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_message != null) Text(_message!),
        FilledButton.icon(
          onPressed: project == null || _saving || missing.isEmpty
              ? null
              : () => _add(project, missing),
          icon: const Icon(Icons.playlist_add),
          label: Text(
            project != null && missing.isEmpty
                ? 'Adımlar projede ✓'
                : 'Adımları projeye ekle',
          ),
        ),
      ],
    );
  }
}
