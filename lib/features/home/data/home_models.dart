import '../../../core/network/api_exception.dart';

T _required<T>(Object? json, String key) {
  if (json is Map && json[key] is T) return json[key] as T;
  throw const ApiException.unexpected();
}

String? _text(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.trim().isNotEmpty ? value : null;
}

/// `GET /api/dashboard`
class Dashboard {
  const Dashboard({
    this.areaName,
    this.percent = 0,
    this.completedTopics = 0,
    this.totalTopics = 0,
    this.lastTopic,
    this.nextTopic,
    this.recommendedResources = const [],
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) => Dashboard(
    areaName: _text(json, 'alan'),
    percent: _required<int>(json, 'ilerlemeYuzdesi'),
    completedTopics: _required<int>(json, 'tamamlananKonu'),
    totalTopics: _required<int>(json, 'toplamKonu'),
    lastTopic: _text(json, 'sonCalisilanKonu'),
    nextTopic: _text(json, 'siradakiKonu'),
    recommendedResources: [
      for (final item in json['onerilenKaynaklar'] as List? ?? const [])
        LearningResource.fromJson(item),
    ],
  );

  /// Seçili yol haritası yoksa `null`.
  final String? areaName;
  final int percent;
  final int completedTopics;
  final int totalTopics;
  final String? lastTopic;
  final String? nextTopic;
  final List<LearningResource> recommendedResources;
}

/// `GET /api/areas` kaydı.
class LearningArea {
  const LearningArea({
    required this.id,
    required this.name,
    this.description,
    this.order = 99,
  });

  factory LearningArea.fromJson(Object? json) => LearningArea(
    id: _required<int>(json, 'id'),
    name: _required<String>(json, 'ad'),
    description: _text(json as Map, 'aciklama'),
    order: json['sira'] is int ? json['sira'] as int : 99,
  );

  final int id;
  final String name;
  final String? description;
  final int order;
}

/// Bir alanın yol haritasından hesaplanan özet.
class RoadmapSummary {
  const RoadmapSummary({
    required this.topicCount,
    this.levelLabel,
    this.topicTitles = const [],
  });

  /// `GET /api/roadmaps/{alanId}` yanıtından.
  factory RoadmapSummary.fromJson(Map<String, dynamic> json) {
    final topics = _required<List<dynamic>>(json, 'konular');
    return RoadmapSummary(
      topicCount: topics.length,
      // Backend konuları öğrenme sırasıyla döndürür.
      topicTitles: [
        for (final topic in topics)
          if (topic is Map && topic['baslik'] is String)
            topic['baslik'] as String,
      ],
      levelLabel: levelRange([
        for (final topic in topics)
          if (topic is Map && topic['seviye'] is String)
            topic['seviye'] as String,
      ]),
    );
  }

  static const _levels = ['Başlangıç', 'Orta', 'İleri'];

  /// Konu seviyelerinden "Başlangıç - İleri" gibi bir aralık üretir.
  static String? levelRange(Iterable<String> levels) {
    final found = levels.toSet();
    final present = _levels.where(found.contains).toList();
    if (present.isEmpty) return null;
    if (present.length == 1) return present.single;
    return '${present.first} - ${present.last}';
  }

  final int topicCount;
  final String? levelLabel;
  final List<String> topicTitles;
}

/// `GET /api/resources` kaydı.
class LearningResource {
  const LearningResource({
    required this.id,
    required this.title,
    required this.url,
    this.technology,
    this.area,
    this.level,
  });

  factory LearningResource.fromJson(Object? json) => LearningResource(
    id: _required<int>(json, 'id'),
    title: _required<String>(json, 'baslik'),
    url: _required<String>(json, 'url'),
    technology: _text(json as Map, 'teknoloji'),
    area: _text(json, 'alan'),
    level: _text(json, 'seviye'),
  );

  final int id;
  final String title;
  final String url;
  final String? technology;
  final String? area;
  final String? level;
}

/// Algoritma çalışmalarında desteklenen bir dil.
class LanguageInfo {
  const LanguageInfo({required this.name, this.topicCount});

  final String name;

  /// Bu dildeki algoritma konusu sayısı (yoksa 0); alınamadıysa `null`.
  final int? topicCount;
}
