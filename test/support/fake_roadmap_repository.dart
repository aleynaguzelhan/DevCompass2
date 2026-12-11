import 'dart:typed_data';

import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_models.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/topic_cycle.dart';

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

const sampleCycle = TopicCycle(
  description: 'Konunun açıklaması.',
  prerequisites: 'Ön koşul yok.',
  practiceText: 'Alıştırma: küçük bir örnek yaz.',
  projectText: 'Proje adımı: küçük bir projede kullan.',
  resourceText: 'Kaynak: resmî dokümantasyonu incele.',
  exercises: [
    Exercise(
      title: 'Dizi toplamı',
      problem: 'Elemanları topla.',
      hint: 'Döngü',
    ),
  ],
  resources: [
    LearningResource(
      id: 1,
      title: 'Spring Boot Rehberi',
      url: 'https://docs.spring.io',
      technology: 'Spring Boot',
      area: 'Backend',
    ),
  ],
  projects: [
    ProjectIdea(
      title: 'Görev takip API',
      description: 'Görevleri yöneten API.',
      steps: '1) Uç ekle.',
      testScenarios: 'Boş girdi reddedilir.',
    ),
  ],
  questions: [
    InterviewQuestion(question: 'REST nedir?', expectation: 'Kaynak odaklılık'),
  ],
);

class FakeRoadmapRepository implements RoadmapRepository {
  final roadmaps = <int, Roadmap>{};
  Future<int> Function()? onCompletedCount;
  Future<Roadmap> Function(int)? onRoadmap;
  Future<Uint8List> Function(int) onPdf = (_) async =>
      Uint8List.fromList('%PDF-1.7'.codeUnits);
  final requested = <int>[];
  Future<TopicCycle> Function(int) onCycle = (_) async => sampleCycle;
  Future<void> Function()? onSave;
  final saved = <({int topicId, bool completed})>[];

  @override
  Future<TopicCycle> learningCycle(int topicId) => onCycle(topicId);

  @override
  Future<void> setCompleted(int topicId, bool completed) async {
    saved.add((topicId: topicId, completed: completed));
    await onSave?.call();
    // Gerçek sunucu gibi: sonraki istek yeni ilerlemeyi döndürür.
    for (final entry in roadmaps.entries.toList()) {
      final old = entry.value;
      final topics = [
        for (final t in old.topics)
          RoadmapTopic(
            id: t.id,
            title: t.title,
            description: t.description,
            level: t.level,
            completed: t.id == topicId ? completed : t.completed,
          ),
      ];
      final done = topics.where((t) => t.completed).length;
      roadmaps[entry.key] = Roadmap(
        areaId: old.areaId,
        areaName: old.areaName,
        percent: topics.isEmpty ? 0 : (100 * done / topics.length).round(),
        completedTopics: done,
        totalTopics: topics.length,
        topics: topics,
      );
    }
  }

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
