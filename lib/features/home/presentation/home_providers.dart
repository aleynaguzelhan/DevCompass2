import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/data/ai_context.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/home_models.dart';
import '../data/home_repository.dart';

/// Kişiye özel veriler kullanıcı değişince yeniden çekilsin.
void _watchUser(Ref ref) => ref.watch(
  authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
);

final dashboardProvider = FutureProvider.autoDispose<Dashboard>((ref) {
  _watchUser(ref);
  return ref.watch(homeRepositoryProvider).dashboard();
});

final areasProvider = FutureProvider.autoDispose<List<LearningArea>>(
  (ref) => ref.watch(homeRepositoryProvider).areas(),
);

final roadmapSummaryProvider = FutureProvider.autoDispose
    .family<RoadmapSummary, int>((ref, areaId) async {
      _watchUser(ref);
      final summary = await ref
          .watch(homeRepositoryProvider)
          .roadmapSummary(areaId);
      // Yatay listede geri kaydırınca tekrar istek atılmasın.
      ref.keepAlive();
      return summary;
    });

final resourcesProvider = FutureProvider.autoDispose<List<LearningResource>>(
  (ref) => ref.watch(homeRepositoryProvider).resources(),
);

final languagesProvider = FutureProvider.autoDispose<List<LanguageInfo>>(
  (ref) => ref.watch(homeRepositoryProvider).languages(),
);

const maxHomeResources = 10;

/// Dashboard'un seçili alana göre önerdikleri başa alınır.
List<LearningResource> orderResources(
  List<LearningResource> all,
  List<LearningResource> recommended,
) {
  final ids = {for (final r in recommended) r.id};
  return [
    ...recommended,
    ...all.where((r) => !ids.contains(r.id)),
  ].take(maxHomeResources).toList();
}

/// Aşağı çekince tüm bölümleri yeniler. Hatalar bölümlerde gösterilir.
Future<void> refreshHome(WidgetRef ref) async {
  ref.invalidate(dashboardProvider);
  ref.invalidate(areasProvider);
  ref.invalidate(roadmapSummaryProvider);
  ref.invalidate(resourcesProvider);
  ref.invalidate(languagesProvider);
  ref.invalidate(coachContextLoaderProvider);
  Future<void> settle(Future<Object?> future) =>
      future.then<void>((_) {}, onError: (Object _) {});
  await Future.wait([
    settle(ref.read(dashboardProvider.future)),
    settle(ref.read(areasProvider.future)),
    settle(ref.read(resourcesProvider.future)),
    settle(ref.read(languagesProvider.future)),
  ]);
}
