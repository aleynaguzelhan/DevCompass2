import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

/// Backend'in dilden bağımsız konular için kullandığı dil adı.
const commonLanguage = 'Ortak';

String? _text(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

Map<dynamic, dynamic> _map(Object? json) {
  if (json is Map) return json;
  throw const ApiException.unexpected();
}

int _id(Map<dynamic, dynamic> json, [String key = 'id']) =>
    json[key] is int ? json[key] as int : throw const ApiException.unexpected();

String _required(Map<dynamic, dynamic> json, String key) =>
    _text(json, key) ?? (throw const ApiException.unexpected());

/// `GET /api/algorithms/topics` kaydı.
class AlgorithmTopic {
  const AlgorithmTopic({
    required this.id,
    required this.title,
    required this.language,
    this.category,
    this.level,
    this.description,
    this.logic,
    this.example,
    this.timeComplexity,
    this.spaceComplexity,
  });

  factory AlgorithmTopic.fromJson(Object? json) {
    final map = _map(json);
    return AlgorithmTopic(
      id: _id(map),
      title: _required(map, 'baslik'),
      language: _required(map, 'programlamaDili'),
      category: _text(map, 'kategori'),
      level: _text(map, 'seviye'),
      description: _text(map, 'aciklama'),
      logic: _text(map, 'calismaMantigi'),
      example: _text(map, 'ornek'),
      timeComplexity: _text(map, 'zamanKarmasikligi'),
      spaceComplexity: _text(map, 'alanKarmasikligi'),
    );
  }

  final int id;
  final String title;
  final String language;
  final String? category;
  final String? level;
  final String? description;

  /// "Adım adım çözüm" metni.
  final String? logic;

  /// Dile özel konularda kod, ortak konularda düz anlatım.
  final String? example;
  final String? timeComplexity;
  final String? spaceComplexity;
}

/// `GET /api/algorithms/exercises` kaydı.
class AlgorithmExercise {
  const AlgorithmExercise({
    required this.id,
    required this.title,
    required this.problem,
    this.sample,
    this.constraints,
    this.hint,
    this.solution,
    this.testScenarios,
    this.difficulty,
  });

  factory AlgorithmExercise.fromJson(Object? json) {
    final map = _map(json);
    return AlgorithmExercise(
      id: _id(map),
      title: _required(map, 'baslik'),
      problem: _required(map, 'problem'),
      sample: _text(map, 'girdiCiktiOrnegi'),
      constraints: _text(map, 'kisitlar'),
      hint: _text(map, 'ipucu'),
      solution: _text(map, 'cozumMantigi'),
      testScenarios: _text(map, 'testSenaryolari'),
      difficulty: _text(map, 'zorluk'),
    );
  }

  final int id;
  final String title;
  final String problem;
  final String? sample;
  final String? constraints;
  final String? hint;

  /// Yalnızca `cozumGoster=true` istenince dolu gelir.
  final String? solution;
  final String? testScenarios;
  final String? difficulty;
}

/// Kullanıcının bir alıştırmaya verdiği son cevap.
class ExerciseResult {
  const ExerciseResult({
    required this.exerciseId,
    required this.answer,
    required this.completed,
    required this.attempts,
  });

  factory ExerciseResult.fromJson(Object? json) {
    final map = _map(json);
    return ExerciseResult(
      exerciseId: _id(map, 'alistirmaId'),
      answer: _text(map, 'kullaniciCevabi') ?? '',
      completed: map['tamamlandi'] == true,
      attempts: map['denemeSayisi'] is int ? map['denemeSayisi'] as int : 1,
    );
  }

  final int exerciseId;
  final String answer;
  final bool completed;
  final int attempts;
}

class AlgorithmRepository {
  const AlgorithmRepository(this._dio);

  final Dio _dio;

  /// Cevap alanının backend sınırı.
  static const maxAnswerLength = 8000;

  Future<List<String>> languages() async => (await unwrapList(
    _dio.get('/api/algorithms/languages'),
  )).whereType<String>().toList();

  Future<List<AlgorithmTopic>> topics() async => (await unwrapList(
    _dio.get('/api/algorithms/topics'),
  )).map(AlgorithmTopic.fromJson).toList();

  Future<List<AlgorithmExercise>> exercises(
    int topicId, {
    bool withSolution = false,
  }) async => (await unwrapList(
    _dio.get(
      '/api/algorithms/exercises',
      queryParameters: {
        'konuId': topicId,
        if (withSolution) 'cozumGoster': true,
      },
    ),
  )).map(AlgorithmExercise.fromJson).toList();

  /// Bütün konuların alıştırmaları (toplam sayı için).
  Future<List<AlgorithmExercise>> allExercises() async => (await unwrapList(
    _dio.get('/api/algorithms/exercises'),
  )).map(AlgorithmExercise.fromJson).toList();

  Future<List<ExerciseResult>> results() async => (await unwrapList(
    _dio.get('/api/me/exercise-results'),
  )).map(ExerciseResult.fromJson).toList();

  /// Cevabı kaydeder. Kod çalıştırılmaz ve değerlendirilmez.
  Future<ExerciseResult> submit(
    int exerciseId, {
    required String answer,
    required bool completed,
  }) async => ExerciseResult.fromJson(
    await unwrapData(
      _dio.post(
        '/api/algorithms/exercises/$exerciseId/attempts',
        data: {'cevap': answer, 'tamamlandi': completed},
      ),
    ),
  );
}

final algorithmRepositoryProvider = Provider<AlgorithmRepository>(
  (ref) => AlgorithmRepository(ref.watch(apiClientProvider)),
);
