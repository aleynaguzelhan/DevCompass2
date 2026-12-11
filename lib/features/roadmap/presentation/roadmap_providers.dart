import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/data/ai_context.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../home/presentation/home_providers.dart';
import '../../profile/presentation/preferences_provider.dart';
import '../data/roadmap_models.dart';
import '../data/roadmap_repository.dart';
import '../data/topic_cycle.dart';

final roadmapProvider = FutureProvider.autoDispose.family<Roadmap, int>((
  ref,
  areaId,
) {
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  return ref.watch(roadmapRepositoryProvider).roadmap(areaId);
});

final topicCycleProvider = FutureProvider.autoDispose.family<TopicCycle, int>((
  ref,
  topicId,
) {
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  return ref.watch(roadmapRepositoryProvider).learningCycle(topicId);
});

/// Bütün alanlarda tamamlanan (tekrarsız) konu sayısı.
final completedTopicsProvider = FutureProvider.autoDispose<int>((ref) {
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  return ref.watch(roadmapRepositoryProvider).completedTopicCount();
});

/// Bir konunun durumu değişince ilerleme gösteren her şey yenilenir. İlerleme
/// konu adına bağlı olduğundan bütün yol haritaları etkilenebilir.
void invalidateProgress(ProviderContainer container) {
  container.invalidate(roadmapProvider);
  container.invalidate(topicCycleProvider);
  container.invalidate(myRoadmapsProvider);
  container.invalidate(completedTopicsProvider);
  container.invalidate(dashboardProvider);
  container.invalidate(coachContextLoaderProvider);
}

/// Seçili yol haritası ve ilerleme olan diğerleri.
class MyRoadmaps {
  const MyRoadmaps({required this.items, this.activeAreaId});

  final List<Roadmap> items;
  final int? activeAreaId;
}

final myRoadmapsProvider = FutureProvider.autoDispose<MyRoadmaps>((ref) async {
  final repository = ref.watch(roadmapRepositoryProvider);
  // Alan seçilince tercihler yenilenir, bu liste de onunla yenilenir.
  final preferences = ref.watch(preferencesProvider.future);
  final areas = ref.watch(areasProvider.future);

  final activeId = (await preferences).activeAreaId;
  // Hiç tamamlanan konu yoksa diğer alanları tek tek sormaya gerek yok.
  final hasProgress = await repository.completedTopicCount() > 0;
  final ids = hasProgress
      ? [for (final area in await areas) area.id]
      : [?activeId];

  final roadmaps = await Future.wait(ids.map(repository.roadmap));
  return MyRoadmaps(
    activeAreaId: activeId,
    items: [
      // Seçili alan başta, diğerleri backend sırasıyla.
      ...roadmaps.where((r) => r.areaId == activeId),
      ...roadmaps.where((r) => r.areaId != activeId && r.completedTopics > 0),
    ],
  );
});

/// Listeyi ve bağlı olduğu verileri baştan çeker.
void invalidateMyRoadmaps(WidgetRef ref) {
  ref.invalidate(preferencesProvider);
  ref.invalidate(areasProvider);
  ref.invalidate(myRoadmapsProvider);
}
