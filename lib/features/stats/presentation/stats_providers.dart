import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../algorithms/data/algorithm_repository.dart';
import '../../algorithms/presentation/algorithm_providers.dart';
import '../../git/data/git_repository.dart';
import '../../interview/presentation/interview_screen.dart';
import '../../projects/data/project_repository.dart';
import '../../projects/presentation/project_providers.dart';
import '../../roadmap/presentation/roadmap_providers.dart';

/// Bir modülde yapılan ve toplam iş.
typedef Count = ({int done, int total});

final allExercisesProvider =
    FutureProvider.autoDispose<List<AlgorithmExercise>>(
      (ref) => ref.watch(algorithmRepositoryProvider).allExercises(),
    );

/// İki kaynaktan biri yüklenmemişse ya da hata verdiyse sonuç da öyledir.
AsyncValue<Count> _combine<A, B>(
  AsyncValue<A> a,
  AsyncValue<B> b,
  Count Function(A, B) count,
) {
  for (final value in [a, b]) {
    if (value.hasError && !value.isLoading) {
      return AsyncValue.error(value.error!, value.stackTrace!);
    }
  }
  if (!a.hasValue || !b.hasValue) return const AsyncValue.loading();
  return AsyncValue.data(count(a.requireValue, b.requireValue));
}

final gitCountProvider = Provider.autoDispose<AsyncValue<Count>>(
  (ref) => ref
      .watch(gitProgressProvider)
      .whenData((p) => (done: p.completed, total: p.total)),
);

/// Tamamlanan projeler / bütün projeler.
final projectCountProvider = Provider.autoDispose<AsyncValue<Count>>(
  (ref) => ref
      .watch(myProjectsProvider)
      .whenData(
        (list) => (
          done: list.where((p) => p.status == ProjectStatus.done).length,
          total: list.length,
        ),
      ),
);

/// En az bir kez cevaplanan sorular / bütün sorular.
final interviewCountProvider = Provider.autoDispose<AsyncValue<Count>>(
  (ref) => _combine(
    ref.watch(interviewAnswersProvider),
    ref.watch(interviewQuestionsProvider),
    (answers, questions) => (done: answers.length, total: questions.length),
  ),
);

/// "Tamamladım" işaretli alıştırmalar / bütün alıştırmalar.
final exerciseCountProvider = Provider.autoDispose<AsyncValue<Count>>(
  (ref) => _combine(
    ref.watch(exerciseResultsProvider),
    ref.watch(allExercisesProvider),
    (results, exercises) => (
      done: results.values.where((r) => r.completed).length,
      total: exercises.length,
    ),
  ),
);

/// Özet sayıların dayandığı bütün verileri yeniden çeker.
void invalidateCounts(WidgetRef ref) {
  ref.invalidate(completedTopicsProvider);
  ref.invalidate(gitProgressProvider);
  ref.invalidate(myProjectsProvider);
  ref.invalidate(interviewAnswersProvider);
  ref.invalidate(interviewQuestionsProvider);
  ref.invalidate(exerciseResultsProvider);
  ref.invalidate(allExercisesProvider);
}
