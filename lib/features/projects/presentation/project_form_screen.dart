import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/project_repository.dart';
import 'project_providers.dart';

/// Yeni proje; [projectId] verilirse o projenin alanlarını düzenler.
class ProjectFormScreen extends ConsumerWidget {
  const ProjectFormScreen({super.key}) : editing = false, projectId = null;

  const ProjectFormScreen.edit({super.key, required this.projectId})
    : editing = true;

  final bool editing;
  final int? projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!editing) {
      return const PageScaffold(
        title: 'Yeni Proje',
        children: [_ProjectForm(null)],
      );
    }
    final project = ref
        .watch(myProjectsProvider)
        .whenData((list) => list.where((p) => p.id == projectId).firstOrNull);
    return PageScaffold(
      title: 'Projeyi Düzenle',
      children: [
        AsyncSection<UserProject?>(
          value: project,
          onRetry: () => ref.invalidate(myProjectsProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (value) => value == null,
          emptyMessage: 'Bu proje bulunamadı.',
          builder: (value) => _ProjectForm(value),
        ),
      ],
    );
  }
}

class _ProjectForm extends ConsumerStatefulWidget {
  const _ProjectForm(this.project);

  final UserProject? project;

  @override
  ConsumerState<_ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends ConsumerState<_ProjectForm> {
  static const _levels = ['Başlangıç', 'Orta', 'İleri'];
  static final _githubPattern = RegExp(r'^https://github\.com/[^\s]+$');

  final _form = GlobalKey<FormState>();
  late final _name = _controller(widget.project?.name);
  late final _area = _controller(widget.project?.area);
  late final _description = _controller(widget.project?.description);
  late final _technologies = _controller(widget.project?.technologies);
  late final _goals = _controller(widget.project?.goals);
  late final _github = _controller(widget.project?.githubUrl);
  late String _level = widget.project?.level ?? _levels.first;
  bool _saving = false;

  TextEditingController _controller(String? text) =>
      TextEditingController(text: text ?? '');

  @override
  void dispose() {
    for (final controller in [
      _name,
      _area,
      _description,
      _technologies,
      _goals,
      _github,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final draft = ProjectDraft(
      name: _name.text.trim(),
      area: _area.text.trim(),
      level: _level,
      description: _optional(_description),
      technologies: _optional(_technologies),
      goals: _optional(_goals),
      githubUrl: _optional(_github),
    );
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final repository = ref.read(projectRepositoryProvider);
    final project = widget.project;
    setState(() => _saving = true);
    try {
      project == null
          ? await repository.create(draft)
          : await repository.update(project, draft);
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Kaydedilemedi. ${error.message}')),
      );
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (!mounted) return;
    ref.invalidate(myProjectsProvider);
    router.canPop() ? router.pop() : router.go('/more');
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          project == null ? 'Proje oluşturuldu.' : 'Proje güncellendi.',
        ),
      ),
    );
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    required int maxLength,
    bool required = false,
    int lines = 1,
    String? hint,
    String? Function(String)? check,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: TextFormField(
      key: ValueKey(key),
      controller: controller,
      maxLength: maxLength,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 4,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (required && text.isEmpty) return 'Bu alan gerekli.';
        return check?.call(text);
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(
            'project-name',
            'Proje adı',
            _name,
            maxLength: 160,
            required: true,
          ),
          _field(
            'project-area',
            'Alan',
            _area,
            maxLength: 60,
            required: true,
            hint: 'Örn. Mobil, Backend',
          ),
          Text('Seviye', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            options: [..._levels, if (!_levels.contains(_level)) _level],
            selected: _level,
            onSelected: (value) => setState(() => _level = value ?? _level),
          ),
          const SizedBox(height: AppSpacing.lg),
          _field(
            'project-description',
            'Açıklama',
            _description,
            maxLength: 2400,
            lines: 3,
          ),
          _field(
            'project-technologies',
            'Teknolojiler',
            _technologies,
            maxLength: 1200,
          ),
          _field(
            'project-goals',
            'Hedefler',
            _goals,
            maxLength: 1200,
            lines: 2,
          ),
          _field(
            'project-github',
            'GitHub adresi',
            _github,
            maxLength: 500,
            hint: 'https://github.com/kullanici/proje',
            check: (value) => value.isEmpty || _githubPattern.hasMatch(value)
                ? null
                : 'https://github.com/ ile başlayan bir adres yaz.',
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(widget.project == null ? 'Projeyi Oluştur' : 'Kaydet'),
          ),
        ],
      ),
    );
  }
}
