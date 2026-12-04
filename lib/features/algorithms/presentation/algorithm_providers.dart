import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/algorithm_repository.dart';

final algorithmLanguagesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(algorithmRepositoryProvider).languages(),
);

final algorithmTopicsProvider =
    FutureProvider.autoDispose<List<AlgorithmTopic>>(
      (ref) => ref.watch(algorithmRepositoryProvider).topics(),
    );

final algorithmExercisesProvider = FutureProvider.autoDispose
    .family<List<AlgorithmExercise>, int>(
      (ref, topicId) =>
          ref.watch(algorithmRepositoryProvider).exercises(topicId),
    );

/// Alıştırma numarasına göre kullanıcının son cevapları.
final exerciseResultsProvider =
    FutureProvider.autoDispose<Map<int, ExerciseResult>>((ref) async {
      // Kullanıcı değişince yeniden çekilsin.
      ref.watch(
        authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
      );
      final results = await ref.watch(algorithmRepositoryProvider).results();
      return {for (final result in results) result.exerciseId: result};
    });
