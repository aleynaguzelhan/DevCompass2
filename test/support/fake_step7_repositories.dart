import 'package:codeatlas_mobile/features/git/data/git_repository.dart';
import 'package:codeatlas_mobile/features/interview/data/interview_repository.dart';
import 'package:codeatlas_mobile/features/projects/data/project_repository.dart';

const bankSuggestion = ProjectSuggestion(
  id: 1,
  title: 'Banka Simülasyonu',
  area: 'OOP ve Java',
  level: 'Başlangıç',
  purpose: 'Hesap işlemlerini yönetir.',
  classDesign: 'BankaHesabi, Musteri.',
  steps: '1) Sınıfları çiz.',
  testScenarios: 'Negatif tutar reddedilir.',
);

const librarySuggestion = ProjectSuggestion(
  id: 2,
  title: 'Kütüphane Yönetimi',
  area: 'OOP',
  level: 'Orta',
  purpose: 'Ödünç alma işlemleri.',
);

/// Bellekte çalışan proje deposu.
class FakeProjectRepository implements ProjectRepository {
  Future<List<ProjectSuggestion>> Function() onSuggestions = () async => [
    bankSuggestion,
    librarySuggestion,
  ];

  /// `null` değilse yazma işlemleri bu hatayı verir.
  Object? failure;
  Object? listFailure;
  var projects = <UserProject>[];
  var noteList = <ProjectNote>[];
  final calls = <String>[];

  void _call(String call) {
    if (failure != null) throw failure!;
    calls.add(call);
  }

  void _replace(int id, {ProjectStatus? status, List<ProjectStep>? steps}) =>
      projects = [
        for (final p in projects)
          if (p.id == id)
            UserProject(
              id: p.id,
              name: p.name,
              area: p.area,
              level: p.level,
              status: status ?? p.status,
              description: p.description,
              steps: steps ?? p.steps,
            )
          else
            p,
      ];

  UserProject _project(int id) => projects.firstWhere((p) => p.id == id);

  @override
  Future<List<ProjectSuggestion>> suggestions() => onSuggestions();

  @override
  Future<List<UserProject>> myProjects() async {
    if (listFailure != null) throw listFailure!;
    return projects;
  }

  @override
  Future<void> add(ProjectSuggestion suggestion) async {
    _call('add ${suggestion.id}');
    projects = [
      ...projects,
      UserProject(
        id: projects.length + 1,
        name: suggestion.title,
        area: suggestion.area,
        level: suggestion.level,
        status: ProjectStatus.planned,
      ),
    ];
  }

  @override
  Future<void> create(ProjectDraft draft) async {
    _call('create ${draft.name}');
    projects = [
      ...projects,
      _fromDraft(projects.length + 1, draft, ProjectStatus.planned, const []),
    ];
  }

  @override
  Future<void> update(UserProject project, ProjectDraft draft) async {
    _call('update ${project.id} ${draft.name}');
    projects = [
      for (final p in projects)
        p.id == project.id ? _fromDraft(p.id, draft, p.status, p.steps) : p,
    ];
  }

  UserProject _fromDraft(
    int id,
    ProjectDraft draft,
    ProjectStatus status,
    List<ProjectStep> steps,
  ) => UserProject(
    id: id,
    name: draft.name,
    area: draft.area,
    level: draft.level,
    status: status,
    description: draft.description,
    technologies: draft.technologies,
    goals: draft.goals,
    githubUrl: draft.githubUrl,
    steps: steps,
  );

  @override
  Future<void> setStatus(UserProject project, ProjectStatus status) async {
    _call('status ${project.id} ${status.code}');
    _replace(project.id, status: status);
  }

  @override
  Future<void> delete(int projectId) async {
    _call('delete $projectId');
    projects = [...projects.where((p) => p.id != projectId)];
  }

  @override
  Future<void> addStep(
    int projectId, {
    required String title,
    required int order,
  }) async {
    _call('step $projectId $title $order');
    final steps = _project(projectId).steps;
    _replace(
      projectId,
      steps: [
        ...steps,
        ProjectStep(id: 100 + order, title: title, order: order),
      ],
    );
  }

  @override
  Future<void> setStep(int projectId, int stepId, bool completed) async {
    _call('setStep $stepId $completed');
    _replace(
      projectId,
      steps: [
        for (final s in _project(projectId).steps)
          ProjectStep(
            id: s.id,
            title: s.title,
            order: s.order,
            completed: s.id == stepId ? completed : s.completed,
          ),
      ],
    );
  }

  @override
  Future<List<ProjectNote>> notes(int projectId) async => noteList;

  @override
  Future<void> addNote(int projectId, String text) async {
    _call('note $text');
    noteList = [...noteList, ProjectNote(id: noteList.length + 1, text: text)];
  }

  @override
  Future<void> deleteNote(int projectId, int noteId) async {
    _call('deleteNote $noteId');
    noteList = [...noteList.where((n) => n.id != noteId)];
  }
}

const sampleQuestions = [
  InterviewItem(
    id: 1,
    title: 'HashMap',
    question: 'HashMap nasıl çalışır?',
    area: 'Backend',
    level: 'Orta',
    technology: 'Java',
    expectation: 'Bucket ve hashCode.',
    sampleAnswer: 'Anahtar kovaya gider.',
  ),
  InterviewItem(
    id: 2,
    title: 'JSX',
    question: 'JSX nedir?',
    area: 'Frontend',
    level: 'Başlangıç',
  ),
];

class FakeInterviewRepository implements InterviewRepository {
  Future<List<InterviewItem>> Function() onQuestions = () async =>
      sampleQuestions;
  var history = <InterviewAnswer>[];
  Object? failure;

  @override
  Future<List<InterviewItem>> questions() => onQuestions();

  @override
  Future<List<InterviewAnswer>> answers() async => history;

  @override
  Future<void> submit(int questionId, String answer) async {
    if (failure != null) throw failure!;
    history = [
      InterviewAnswer(questionId: questionId, text: answer),
      ...history,
    ];
  }
}

class FakeGitLessonRepository implements GitLessonRepository {
  final done = <int>{1};
  Object? loadFailure;
  Object? saveFailure;
  bool empty = false;

  @override
  Future<GitProgress> progress() async {
    if (loadFailure != null) throw loadFailure!;
    final lessons = [
      if (!empty)
        for (final (id, title) in [(1, 'Git nedir'), (2, 'İlk commit')])
          GitLesson(
            id: id,
            title: title,
            order: id,
            level: 'Başlangıç',
            description: '$title anlatımı.',
            commands: id == 2 ? 'git add .\ngit commit' : null,
            task: '$title görevi.',
            successCriterion: '$title ölçütü.',
            completed: done.contains(id),
          ),
    ];
    final completed = lessons.where((l) => l.completed).length;
    return GitProgress(
      completed: completed,
      total: lessons.length,
      percent: lessons.isEmpty ? 0 : (100 * completed / lessons.length).round(),
      lessons: lessons,
    );
  }

  @override
  Future<void> setCompleted(int lessonId, bool completed) async {
    if (saveFailure != null) throw saveFailure!;
    completed ? done.add(lessonId) : done.remove(lessonId);
  }
}
