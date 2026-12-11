import '../../../core/network/api_exception.dart';
import '../../home/data/home_models.dart';

/// Yol haritasındaki bir konu.
class RoadmapTopic {
  const RoadmapTopic({
    required this.id,
    required this.title,
    this.description,
    this.level,
    this.completed = false,
  });

  factory RoadmapTopic.fromJson(Object? json) {
    if (json is Map && json['konuId'] is int && json['baslik'] is String) {
      String? text(String key) {
        final value = json[key];
        return value is String && value.trim().isNotEmpty ? value : null;
      }

      return RoadmapTopic(
        id: json['konuId'] as int,
        title: json['baslik'] as String,
        description: text('aciklama'),
        level: text('seviye'),
        completed: json['tamamlandi'] == true,
      );
    }
    throw const ApiException.unexpected();
  }

  final int id;
  final String title;
  final String? description;
  final String? level;
  final bool completed;
}

/// `GET /api/roadmaps/{alanId}`
class Roadmap {
  const Roadmap({
    required this.areaId,
    required this.areaName,
    this.percent = 0,
    this.completedTopics = 0,
    this.totalTopics = 0,
    this.topics = const [],
  });

  factory Roadmap.fromJson(Map<String, dynamic> json) {
    T required<T>(String key) {
      if (json[key] is T) return json[key] as T;
      throw const ApiException.unexpected();
    }

    return Roadmap(
      areaId: required<int>('alanId'),
      areaName: required<String>('alan'),
      percent: required<int>('ilerlemeYuzdesi'),
      completedTopics: required<int>('tamamlananKonu'),
      totalTopics: required<int>('toplamKonu'),
      // Backend konuları öğrenme sırasıyla döndürür.
      topics: required<List<dynamic>>(
        'konular',
      ).map(RoadmapTopic.fromJson).toList(),
    );
  }

  final int areaId;
  final String areaName;
  final int percent;
  final int completedTopics;
  final int totalTopics;
  final List<RoadmapTopic> topics;

  bool get isCompleted => totalTopics > 0 && completedTopics >= totalTopics;

  /// İlk tamamlanmamış konu; dashboard'daki "sıradaki konu" ile aynı kural.
  RoadmapTopic? get nextTopic => topics.where((t) => !t.completed).firstOrNull;

  String? get levelLabel =>
      RoadmapSummary.levelRange(topics.map((t) => t.level).nonNulls);
}
