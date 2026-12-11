import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/link_opener.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../../ai/data/prompt_builder.dart';
import '../../ai/presentation/project_plan.dart';
import '../data/project_repository.dart';
import 'my_projects_screen.dart';
import 'project_providers.dart';

class MyProjectScreen extends ConsumerWidget {
  const MyProjectScreen({super.key, required this.projectId});

  final int? projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref
        .watch(myProjectsProvider)
        .whenData((list) => list.where((p) => p.id == projectId).firstOrNull);

    return PageScaffold(
      title: project.value?.name ?? 'Proje',
      children: [
        AsyncSection<UserProject?>(
          value: project,
          onRetry: () => ref.invalidate(myProjectsProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (value) => value == null,
          emptyMessage: 'Bu proje bulunamadı.',
          builder: (value) => _ProjectBody(value!),
        ),
      ],
    );
  }
}

class _ProjectBody extends ConsumerStatefulWidget {
  const _ProjectBody(this.project);

  final UserProject project;

  @override
  ConsumerState<_ProjectBody> createState() => _ProjectBodyState();
}

class _ProjectBodyState extends ConsumerState<_ProjectBody> {
  final _step = TextEditingController();
  final _note = TextEditingController();

  /// Bir işlem sürerken yenisi başlatılmaz.
  bool _busy = false;

  UserProject get _project => widget.project;
  ProjectRepository get _repository => ref.read(projectRepositoryProvider);

  @override
  void dispose() {
    _step.dispose();
    _note.dispose();
    super.dispose();
  }

  /// İsteği yapar ve listeyi tazeler; hata olursa bildirir.
  Future<bool> _run(
    Future<void> Function() action, {
    String failure = 'Kaydedilemedi.',
  }) async {
    if (_busy) return false;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) ref.invalidate(myProjectsProvider);
      return true;
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('$failure ${error.message}')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addStep() async {
    final title = _step.text.trim();
    if (title.isEmpty) return;
    // Sıra numarası proje içinde benzersiz olmalı.
    final last = _project.steps.fold(0, (m, s) => s.order > m ? s.order : m);
    final saved = await _run(
      () => _repository.addStep(_project.id, title: title, order: last + 1),
    );
    if (saved && mounted) _step.clear();
  }

  Future<void> _addSuggestedSteps(List<String> titles) async {
    var order = _project.steps.fold(0, (m, s) => s.order > m ? s.order : m);
    final repository = _repository;
    await _run(() async {
      try {
        for (final title in titles) {
          await repository.addStep(_project.id, title: title, order: ++order);
        }
      } on ApiException {
        // Eklenebilenler görünsün; tekrar denemede yinelenmesin.
        if (mounted) ref.invalidate(myProjectsProvider);
        rethrow;
      }
    });
  }

  Future<void> _addNote() async {
    final text = _note.text.trim();
    if (text.isEmpty) return;
    final saved = await _run(() => _repository.addNote(_project.id, text));
    if (!saved || !mounted) return;
    _note.clear();
    ref.invalidate(projectNotesProvider(_project.id));
  }

  Future<void> _deleteNote(ProjectNote note) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Not silinsin mi?',
      message: note.text,
    );
    if (!confirmed || !mounted) return;
    final deleted = await _run(
      () => _repository.deleteNote(_project.id, note.id),
      failure: 'Silinemedi.',
    );
    if (deleted && mounted) ref.invalidate(projectNotesProvider(_project.id));
  }

  Future<void> _deleteProject() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Proje silinsin mi?',
      message:
          '"${_project.name}" projesi, adımları ve notlarıyla birlikte '
          'silinecek.',
    );
    if (!confirmed || !mounted) return;
    // Liste tazelenince bu bölüm kaldırılır; gerekenler önceden alınır.
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = _repository;
    setState(() => _busy = true);
    try {
      await repository.delete(_project.id);
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Silinemedi. ${error.message}')),
      );
      if (mounted) setState(() => _busy = false);
      return;
    }
    // Önce sayfadan çıkılır; yoksa "bulunamadı" görünür.
    router.canPop() ? router.pop() : router.go('/more');
    container.invalidate(myProjectsProvider);
    messenger.showSnackBar(const SnackBar(content: Text('Proje silindi.')));
  }

  Future<void> _openGithub(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await ref.read(linkOpenerProvider)(url)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final project = _project;
    final notes = ref.watch(projectNotesProvider(project.id));
    // Projenin adıyla eşleşen öneri varsa adımları aktarılabilir.
    final suggestion = ref
        .watch(projectSuggestionsProvider)
        .value
        ?.where((s) => addedProject([project], s) != null)
        .firstOrNull;
    final missing = suggestion == null
        ? const <String>[]
        : missingSteps(project, suggestion);

    Widget section(String title, String? value) => value == null
        ? const SizedBox.shrink()
        : DetailSection(
            title: title,
            child: Text(value, style: text.bodyLarge),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ProjectStatusBadge(project.status),
            LevelBadge(project.level),
            PillBadge(label: project.area, tone: AppTone.orange),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy
                ? null
                : () => context.push('/my-projects/${project.id}/edit'),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Bilgileri düzenle'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DetailSection(
          title: 'Durum',
          child: FilterChips(
            options: [for (final s in ProjectStatus.values) s.label],
            selected: project.status.label,
            onSelected: (label) {
              final status = ProjectStatus.values.firstWhere(
                (s) => s.label == label,
              );
              if (status == project.status) return;
              _run(() => _repository.setStatus(project, status));
            },
          ),
        ),
        section('Açıklama', project.description),
        section('Teknolojiler', project.technologies),
        section('Hedefler', project.goals),
        if (project.githubUrl != null)
          DetailSection(
            title: 'GitHub',
            child: TextButton.icon(
              onPressed: () => _openGithub(project.githubUrl!),
              icon: const Icon(Icons.open_in_new),
              label: Text(project.githubUrl!),
            ),
          ),
        DetailSection(
          title: 'Adımlar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (project.steps.isEmpty)
                const Text('Henüz adım eklemedin.')
              else
                Text(
                  '${project.completedSteps} / ${project.steps.length} adım',
                  style: text.bodySmall,
                ),
              for (final step in project.steps)
                CheckboxListTile(
                  key: ValueKey('step-${step.id}'),
                  value: step.completed,
                  onChanged: _busy
                      ? null
                      : (value) => _run(
                          () => _repository.setStep(
                            project.id,
                            step.id,
                            value ?? false,
                          ),
                        ),
                  title: Text(step.title),
                  subtitle: step.description == null
                      ? null
                      : Text(step.description!),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => showProjectPlan(
                        context,
                        ref,
                        name: project.name,
                        projectId: project.id,
                        area: project.area,
                        level: project.level,
                        description: project.description,
                        technologies: project.technologies,
                        goals: project.goals,
                        existingSteps: [for (final s in project.steps) s.title],
                      ),
                icon: const Icon(Icons.auto_awesome),
                label: Text(AiTask.planProject.label),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (missing.isNotEmpty) ...[
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _addSuggestedSteps(missing),
                  icon: const Icon(Icons.playlist_add),
                  label: const Text('Önerinin adımlarını ekle'),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              TextField(
                key: const ValueKey('new-step'),
                controller: _step,
                maxLength: ProjectRepository.maxStepTitle,
                onSubmitted: (_) => _addStep(),
                decoration: const InputDecoration(hintText: 'Yeni adım'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _busy ? null : _addStep,
                  icon: const Icon(Icons.add),
                  label: const Text('Adım ekle'),
                ),
              ),
            ],
          ),
        ),
        DetailSection(
          title: 'Notlar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AsyncSection<List<ProjectNote>>(
                value: notes,
                onRetry: () => ref.invalidate(projectNotesProvider(project.id)),
                loading: const Skeleton(height: 48),
                builder: (list) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (list.isEmpty) const Text('Henüz not yok.'),
                    for (final note in list)
                      ListTile(
                        key: ValueKey('note-${note.id}'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(note.text),
                        trailing: IconButton(
                          tooltip: 'Notu sil',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: _busy ? null : () => _deleteNote(note),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const ValueKey('new-note'),
                controller: _note,
                minLines: 2,
                maxLines: 6,
                maxLength: ProjectRepository.maxNote,
                decoration: const InputDecoration(hintText: 'Yeni not'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _busy ? null : _addNote,
                  icon: const Icon(Icons.add),
                  label: const Text('Not ekle'),
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          onPressed: _busy ? null : _deleteProject,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Projeyi sil'),
        ),
      ],
    );
  }
}
