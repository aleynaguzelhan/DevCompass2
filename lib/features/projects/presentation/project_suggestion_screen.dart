import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/project_repository.dart';
import 'project_providers.dart';

class ProjectSuggestionScreen extends ConsumerWidget {
  const ProjectSuggestionScreen({super.key, required this.suggestionId});

  final int? suggestionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestion = ref
        .watch(projectSuggestionsProvider)
        .whenData(
          (list) => list.where((p) => p.id == suggestionId).firstOrNull,
        );

    return PageScaffold(
      title: suggestion.value?.title ?? 'Proje önerisi',
      children: [
        AsyncSection<ProjectSuggestion?>(
          value: suggestion,
          onRetry: () => ref.invalidate(projectSuggestionsProvider),
          loading: const Skeleton(height: 240),
          isEmpty: (value) => value == null,
          emptyMessage: 'Bu proje önerisi bulunamadı.',
          builder: (value) => _SuggestionBody(value!),
        ),
      ],
    );
  }
}

class _SuggestionBody extends StatelessWidget {
  const _SuggestionBody(this.suggestion);

  final ProjectSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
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
            LevelBadge(suggestion.level),
            PillBadge(label: suggestion.area, tone: AppTone.orange),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _AddButton(suggestion),
        const SizedBox(height: AppSpacing.xl),
        section('Amaç', suggestion.purpose),
        section('Sınıf tasarımı', suggestion.classDesign),
        section('Geliştirme adımları', suggestion.steps),
        section('Test senaryoları', suggestion.testScenarios),
      ],
    );
  }
}

class _AddButton extends ConsumerStatefulWidget {
  const _AddButton(this.suggestion);

  final ProjectSuggestion suggestion;

  @override
  ConsumerState<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends ConsumerState<_AddButton> {
  bool _saving = false;

  Future<void> _add() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(projectRepositoryProvider).add(widget.suggestion);
      messenger.showSnackBar(
        const SnackBar(content: Text('Projelerine eklendi.')),
      );
      if (!mounted) return;
      ref.invalidate(myProjectsProvider);
      // Liste gelene kadar buton kapalı kalır; ikinci kez eklenmesin.
      await ref.read(myProjectsProvider.future);
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Eklenemedi. ${error.message}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mine = ref.watch(myProjectsProvider);
    // Liste bilinmeden eklenirse aynı proje iki kez oluşabilir.
    if (mine.hasError && !mine.isLoading) {
      return OutlinedButton(
        onPressed: () => ref.invalidate(myProjectsProvider),
        child: const Text('Projelerim yüklenemedi. Tekrar Dene'),
      );
    }
    final added =
        mine.hasValue && addedProject(mine.value!, widget.suggestion) != null;
    return FilledButton(
      onPressed: added || _saving || !mine.hasValue ? null : _add,
      child: Text(added ? 'Projelerimde ✓' : 'Projelerime Ekle'),
    );
  }
}
