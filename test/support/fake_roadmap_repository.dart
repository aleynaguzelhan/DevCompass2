import 'dart:typed_data';

import 'package:codeatlas_mobile/features/roadmap/data/roadmap_models.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';

/// [total] konulu, ilk [done] tanesi tamamlanmış örnek yol haritası.
Roadmap sampleRoadmap(int areaId, String name, {int total = 4, int done = 0}) =>
    Roadmap(
      areaId: areaId,
      areaName: name,
      percent: total == 0 ? 0 : (100 * done / total).round(),
      completedTopics: done,
      totalTopics: total,
      topics: [
        for (var i = 1; i <= total; i++)
          RoadmapTopic(
            id: areaId * 100 + i,
            title: 'Konu $i',
            description: 'Açıklama $i',
            level: i <= total / 2 ? 'Başlangıç' : 'Orta',
            completed: i <= done,
          ),
      ],
    );

class FakeRoadmapRepository implements RoadmapRepository {
  final roadmaps = <int, Roadmap>{};
  Future<int> Function()? onCompletedCount;
  Future<Roadmap> Function(int)? onRoadmap;
  Future<Uint8List> Function(int) onPdf = (_) async =>
      Uint8List.fromList('%PDF-1.7'.codeUnits);
  final requested = <int>[];

  @override
  Future<Roadmap> roadmap(int areaId) {
    requested.add(areaId);
    return onRoadmap?.call(areaId) ?? Future.value(roadmaps[areaId]!);
  }

  @override
  Future<int> completedTopicCount() =>
      onCompletedCount?.call() ??
      Future.value(
        roadmaps.values.fold<int>(0, (sum, r) => sum + r.completedTopics),
      );

  @override
  Future<Uint8List> pdf(int areaId) => onPdf(areaId);
}
