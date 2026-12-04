import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json_fields.dart';

/// `GET /api/projects` kaydı.
class ProjectSuggestion {
  const ProjectSuggestion({
    required this.id,
    required this.title,
    required this.area,
    required this.level,
    this.purpose,
    this.classDesign,
    this.steps,
    this.testScenarios,
  });

  factory ProjectSuggestion.fromJson(Object? json) {
    final map = jsonMap(json);
    return ProjectSuggestion(
      id: requiredInt(map, 'id'),
      title: requiredText(map, 'baslik'),
      area: requiredText(map, 'alan'),
      level: requiredText(map, 'seviye'),
      purpose: optionalText(map, 'aciklama'),
      classDesign: optionalText(map, 'sinifTasarimi'),
      steps: optionalText(map, 'gelistirmeAdimlari'),
      testScenarios: optionalText(map, 'testSenaryolari'),
    );
  }

  final int id;
  final String title;
  final String area;
  final String level;
  final String? purpose;
  final String? classDesign;
  final String? steps;
  final String? testScenarios;
}

/// Backend'in `ProjeDurumu` değerleri.
enum ProjectStatus {
  planned('PLANLANIYOR', 'Planlanıyor'),
  active('DEVAM_EDIYOR', 'Devam Ediyor'),
  done('TAMAMLANDI', 'Tamamlandı');

  const ProjectStatus(this.code, this.label);

  final String code;
  final String label;

  static ProjectStatus parse(Object? code) => values.firstWhere(
    (status) => status.code == code,
    orElse: () => throw const ApiException.unexpected(),
  );
}

class ProjectStep {
  const ProjectStep({
    required this.id,
    required this.title,
    required this.order,
    this.description,
    this.completed = false,
  });

  factory ProjectStep.fromJson(Object? json) {
    final map = jsonMap(json);
    return ProjectStep(
      id: requiredInt(map, 'id'),
      title: requiredText(map, 'baslik'),
      order: requiredInt(map, 'sira'),
      description: optionalText(map, 'aciklama'),
      completed: map['tamamlandi'] == true,
    );
  }

  final int id;
  final String title;
  final int order;
  final String? description;
  final bool completed;
}

/// `GET /api/my-projects` kaydı.
class UserProject {
  const UserProject({
    required this.id,
    required this.name,
    required this.area,
    required this.level,
    required this.status,
    this.description,
    this.technologies,
    this.goals,
    this.githubUrl,
    this.steps = const [],
  });

  factory UserProject.fromJson(Object? json) {
    final map = jsonMap(json);
    return UserProject(
      id: requiredInt(map, 'id'),
      name: requiredText(map, 'ad'),
      area: requiredText(map, 'alan'),
      level: requiredText(map, 'seviye'),
      status: ProjectStatus.parse(map['durum']),
      description: optionalText(map, 'aciklama'),
      technologies: optionalText(map, 'teknolojiler'),
      goals: optionalText(map, 'hedefler'),
      githubUrl: optionalText(map, 'githubUrl'),
      steps: [
        for (final step in map['adimlar'] as List? ?? const [])
          ProjectStep.fromJson(step),
      ],
    );
  }

  final int id;
  final String name;
  final String area;
  final String level;
  final ProjectStatus status;
  final String? description;
  final String? technologies;
  final String? goals;
  final String? githubUrl;
  final List<ProjectStep> steps;

  int get completedSteps => steps.where((s) => s.completed).length;
}

/// Kullanıcının yazdığı proje alanları (backend'in `ProjeIstek` alanları).
class ProjectDraft {
  const ProjectDraft({
    required this.name,
    required this.area,
    required this.level,
    this.description,
    this.technologies,
    this.goals,
    this.githubUrl,
  });

  final String name;
  final String area;
  final String level;
  final String? description;
  final String? technologies;
  final String? goals;
  final String? githubUrl;

  Map<String, Object?> toJson(ProjectStatus status) => {
    'ad': name,
    'alan': area,
    'seviye': level,
    'aciklama': description,
    'teknolojiler': technologies,
    'hedefler': goals,
    'githubUrl': githubUrl,
    'durum': status.code,
  };
}

class ProjectNote {
  const ProjectNote({required this.id, required this.text});

  factory ProjectNote.fromJson(Object? json) {
    final map = jsonMap(json);
    return ProjectNote(
      id: requiredInt(map, 'id'),
      text: requiredText(map, 'metin'),
    );
  }

  final int id;
  final String text;
}

class ProjectRepository {
  const ProjectRepository(this._dio);

  final Dio _dio;

  /// Backend'in alan sınırları.
  static const maxStepTitle = 180;
  static const maxNote = 4000;

  Future<List<ProjectSuggestion>> suggestions() async => (await unwrapList(
    _dio.get('/api/projects'),
  )).map(ProjectSuggestion.fromJson).toList();

  Future<List<UserProject>> myProjects() async => (await unwrapList(
    _dio.get('/api/my-projects'),
  )).map(UserProject.fromJson).toList();

  /// Öneriyi "Planlanıyor" durumunda kullanıcının projelerine ekler.
  Future<void> add(ProjectSuggestion suggestion) => unwrapData(
    _dio.post(
      '/api/my-projects',
      data: {
        'ad': suggestion.title,
        'alan': suggestion.area,
        'seviye': suggestion.level,
        'aciklama': suggestion.purpose,
        'durum': ProjectStatus.planned.code,
      },
    ),
  );

  Future<void> create(ProjectDraft draft) => unwrapData(
    _dio.post('/api/my-projects', data: draft.toJson(ProjectStatus.planned)),
  );

  /// Durum korunur.
  Future<void> update(UserProject project, ProjectDraft draft) => unwrapData(
    _dio.put(
      '/api/my-projects/${project.id}',
      data: draft.toJson(project.status),
    ),
  );

  /// PUT tüm alanları ister; gönderilmeyen alan silinir.
  Future<void> setStatus(UserProject project, ProjectStatus status) =>
      unwrapData(
        _dio.put(
          '/api/my-projects/${project.id}',
          data: {
            'ad': project.name,
            'alan': project.area,
            'seviye': project.level,
            'aciklama': project.description,
            'teknolojiler': project.technologies,
            'hedefler': project.goals,
            'githubUrl': project.githubUrl,
            'durum': status.code,
          },
        ),
      );

  Future<void> delete(int projectId) =>
      unwrapNothing(_dio.delete('/api/my-projects/$projectId'));

  Future<void> addStep(
    int projectId, {
    required String title,
    required int order,
  }) => unwrapData(
    _dio.post(
      '/api/my-projects/$projectId/steps',
      data: {'baslik': title, 'sira': order},
    ),
  );

  Future<void> setStep(int projectId, int stepId, bool completed) => unwrapData(
    _dio.patch(
      '/api/my-projects/$projectId/steps/$stepId',
      queryParameters: {'tamamlandi': completed},
    ),
  );

  Future<List<ProjectNote>> notes(int projectId) async => (await unwrapList(
    _dio.get('/api/my-projects/$projectId/notes'),
  )).map(ProjectNote.fromJson).toList();

  Future<void> addNote(int projectId, String text) => unwrapData(
    _dio.post('/api/my-projects/$projectId/notes', data: {'metin': text}),
  );

  Future<void> deleteNote(int projectId, int noteId) =>
      unwrapNothing(_dio.delete('/api/my-projects/$projectId/notes/$noteId'));
}

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => ProjectRepository(ref.watch(apiClientProvider)),
);
