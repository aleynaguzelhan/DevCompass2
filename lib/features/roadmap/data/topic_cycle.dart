import '../../../core/network/api_exception.dart';
import '../../home/data/home_models.dart';

String? _text(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

Map<dynamic, dynamic> _map(Object? json) {
  if (json is Map) return json;
  throw const ApiException.unexpected();
}

String _required(Map<dynamic, dynamic> json, String key) =>
    _text(json, key) ?? (throw const ApiException.unexpected());

List<T> _list<T>(Object? json, T Function(Map<dynamic, dynamic>) read) => [
  for (final item in json as List? ?? const []) read(_map(item)),
];

/// Konuyla ilişkili algoritma alıştırması.
class Exercise {
  const Exercise({
    required this.title,
    this.problem,
    this.sample,
    this.constraints,
    this.hint,
    this.difficulty,
  });

  factory Exercise.fromJson(Map<dynamic, dynamic> json) => Exercise(
    title: _required(json, 'baslik'),
    problem: _text(json, 'problem'),
    sample: _text(json, 'girdiCiktiOrnegi'),
    constraints: _text(json, 'kisitlar'),
    hint: _text(json, 'ipucu'),
    difficulty: _text(json, 'zorluk'),
  );

  final String title;
  final String? problem;
  final String? sample;
  final String? constraints;
  final String? hint;
  final String? difficulty;
}

class ProjectIdea {
  const ProjectIdea({
    required this.title,
    this.description,
    this.level,
    this.steps,
    this.testScenarios,
    this.isTemplate = false,
  });

  factory ProjectIdea.fromJson(Map<dynamic, dynamic> json) => ProjectIdea(
    title: _required(json, 'baslik'),
    description: _text(json, 'aciklama'),
    level: _text(json, 'seviye'),
    steps: _text(json, 'gelistirmeAdimlari'),
    testScenarios: _text(json, 'testSenaryolari'),
    isTemplate: json['id'] == null,
  );

  final String title;
  final String? description;
  final String? level;
  final String? steps;
  final String? testScenarios;

  /// Katalogda proje yoksa backend'in ürettiği kalıp öneri (`id` boştur).
  final bool isTemplate;
}

class InterviewQuestion {
  const InterviewQuestion({required this.question, this.expectation});

  factory InterviewQuestion.fromJson(Map<dynamic, dynamic> json) =>
      InterviewQuestion(
        question: _required(json, 'soru'),
        expectation: _text(json, 'cevapBeklentisi'),
      );

  final String question;
  final String? expectation;
}

/// `GET /api/topics/{konuId}/learning-cycle`
class TopicCycle {
  const TopicCycle({
    this.description,
    this.prerequisites,
    this.practiceText,
    this.projectText,
    this.resourceText,
    this.exercises = const [],
    this.resources = const [],
    this.projects = const [],
    this.questions = const [],
  });

  factory TopicCycle.fromJson(Map<String, dynamic> json) {
    final topic = _map(json['konu']);
    return TopicCycle(
      description: _text(topic, 'aciklama'),
      prerequisites: _text(topic, 'onKosullar'),
      practiceText: _text(topic, 'alistirmalar'),
      projectText: _text(topic, 'projeOnerileri'),
      resourceText: _text(topic, 'kaynaklar'),
      exercises: _list(json['alistirmalar'], Exercise.fromJson),
      resources: _list(json['kaynaklar'], LearningResource.fromJson),
      projects: _list(json['projeler'], ProjectIdea.fromJson),
      questions: _list(json['mulakatSorulari'], InterviewQuestion.fromJson),
    );
  }

  final String? description;
  final String? prerequisites;

  /// Konunun serbest metin alanları.
  final String? practiceText;
  final String? projectText;
  final String? resourceText;

  final List<Exercise> exercises;
  final List<LearningResource> resources;
  final List<ProjectIdea> projects;
  final List<InterviewQuestion> questions;
}
