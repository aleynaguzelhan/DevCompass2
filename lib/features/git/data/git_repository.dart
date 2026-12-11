import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json_fields.dart';
import '../../auth/presentation/auth_controller.dart';

class GitLesson {
  const GitLesson({
    required this.id,
    required this.title,
    required this.order,
    this.level,
    this.description,
    this.commands,
    this.task,
    this.successCriterion,
    this.completed = false,
  });

  factory GitLesson.fromJson(Object? json) {
    final map = jsonMap(json);
    return GitLesson(
      id: requiredInt(map, 'id'),
      title: requiredText(map, 'baslik'),
      order: requiredInt(map, 'sira'),
      level: optionalText(map, 'seviye'),
      description: optionalText(map, 'aciklama'),
      commands: optionalText(map, 'komutOrnekleri'),
      task: optionalText(map, 'gorev'),
      successCriterion: optionalText(map, 'basariOlcutu'),
      completed: map['tamamlandi'] == true,
    );
  }

  final int id;
  final String title;
  final int order;
  final String? level;
  final String? description;
  final String? commands;
  final String? task;
  final String? successCriterion;
  final bool completed;
}

/// `GET /api/git/lessons`
class GitProgress {
  const GitProgress({
    required this.completed,
    required this.total,
    required this.percent,
    required this.lessons,
  });

  factory GitProgress.fromJson(Map<String, dynamic> json) => GitProgress(
    completed: requiredInt(json, 'tamamlananDers'),
    total: requiredInt(json, 'toplamDers'),
    percent: requiredInt(json, 'ilerlemeYuzdesi'),
    lessons: [
      for (final lesson in json['dersler'] as List? ?? const [])
        GitLesson.fromJson(lesson),
    ]..sort((a, b) => a.order.compareTo(b.order)),
  );

  final int completed;
  final int total;
  final int percent;
  final List<GitLesson> lessons;
}

class GitLessonRepository {
  const GitLessonRepository(this._dio);

  final Dio _dio;

  Future<GitProgress> progress() async =>
      GitProgress.fromJson(await unwrapData(_dio.get('/api/git/lessons')));

  Future<void> setCompleted(int lessonId, bool completed) => unwrapNothing(
    _dio.put(
      '/api/git/lessons/$lessonId/progress',
      queryParameters: {'tamamlandi': completed},
    ),
  );
}

final gitLessonRepositoryProvider = Provider<GitLessonRepository>(
  (ref) => GitLessonRepository(ref.watch(apiClientProvider)),
);

final gitProgressProvider = FutureProvider.autoDispose<GitProgress>((ref) {
  // Kullanıcı değişince yeniden çekilsin.
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  return ref.watch(gitLessonRepositoryProvider).progress();
});
