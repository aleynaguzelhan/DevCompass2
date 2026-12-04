import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';

const sampleArea = LearningArea(
  id: 1,
  name: 'Backend Geliştirme',
  description: 'Backend Geliştirme için seviyeye göre sıralı öğrenme yolu.',
);

const sampleResource = LearningResource(
  id: 1,
  title: 'Spring Boot Rehberi',
  url: 'https://docs.spring.io',
  technology: 'Spring Boot',
  level: 'Orta',
);

const activeDashboard = Dashboard(
  areaName: 'Backend Geliştirme',
  percent: 29,
  completedTopics: 6,
  totalTopics: 21,
  lastTopic: 'Git ve GitHub',
  nextTopic: 'HTTP ve REST API',
);

/// Alanları testte değiştirilebilen sahte depo.
class FakeHomeRepository implements HomeRepository {
  Future<Dashboard> Function() onDashboard = () async => activeDashboard;
  Future<List<LearningArea>> Function() onAreas = () async => [sampleArea];
  Future<RoadmapSummary> Function(int) onSummary = (_) async =>
      const RoadmapSummary(topicCount: 21, levelLabel: 'Başlangıç - İleri');
  Future<List<LearningResource>> Function() onResources = () async => [
    sampleResource,
  ];
  Future<List<LanguageInfo>> Function() onLanguages = () async => const [
    LanguageInfo(name: 'Java', topicCount: 9),
    LanguageInfo(name: 'C'),
  ];

  int dashboardCalls = 0;

  @override
  Future<Dashboard> dashboard() {
    dashboardCalls++;
    return onDashboard();
  }

  @override
  Future<List<LearningArea>> areas() => onAreas();

  @override
  Future<RoadmapSummary> roadmapSummary(int areaId) => onSummary(areaId);

  @override
  Future<List<LearningResource>> resources() => onResources();

  @override
  Future<List<LanguageInfo>> languages() => onLanguages();
}
