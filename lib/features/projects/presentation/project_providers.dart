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

/// Öneri ile eklenen proje arasında bağ yoktur; ada göre eşlenir.
UserProject? addedProject(
  List<UserProject> projects,
  ProjectSuggestion suggestion,
) => projects
    .where((p) => p.name.toLowerCase() == suggestion.title.toLowerCase())
    .firstOrNull;
