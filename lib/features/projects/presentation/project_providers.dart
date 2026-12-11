import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/project_repository.dart';

final projectSuggestionsProvider =
    FutureProvider.autoDispose<List<ProjectSuggestion>>(
      (ref) => ref.watch(projectRepositoryProvider).suggestions(),
    );

/// Kişiye özel veriler kullanıcı değişince yeniden çekilsin.
void _watchUser(Ref ref) => ref.watch(
  authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
);

final myProjectsProvider = FutureProvider.autoDispose<List<UserProject>>((ref) {
  _watchUser(ref);
  return ref.watch(projectRepositoryProvider).myProjects();
});

final projectNotesProvider = FutureProvider.autoDispose
    .family<List<ProjectNote>, int>((ref, projectId) {
      _watchUser(ref);
      return ref.watch(projectRepositoryProvider).notes(projectId);
    });

/// "1) Çiz. 2) Yaz." biçimindeki öneri metnini adım adlarına böler.
List<String> suggestedSteps(String? text) => [
  for (final part in (text ?? '').split(RegExp(r'(?:^|\s)\d{1,2}\)\s*|\n')))
    if (part.trim().replaceAll(RegExp(r'\.+$'), '') case final title
        when title.isNotEmpty)
      title.length > ProjectRepository.maxStepTitle
          ? title.substring(0, ProjectRepository.maxStepTitle)
          : title,
];

/// Önerinin projede henüz bulunmayan adımları (ada göre).
List<String> missingSteps(UserProject project, ProjectSuggestion suggestion) {
  final known = {for (final s in project.steps) s.title.trim().toLowerCase()};
  return [
    for (final title in suggestedSteps(suggestion.steps))
      if (known.add(title.toLowerCase())) title,
  ];
}

/// Öneri ile eklenen proje arasında bağ yoktur; ada göre eşlenir.
UserProject? addedProject(
  List<UserProject> projects,
  ProjectSuggestion suggestion,
) => projects
    .where((p) => p.name.toLowerCase() == suggestion.title.toLowerCase())
    .firstOrNull;
