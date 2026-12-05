import 'package:codeatlas_mobile/app.dart';
import 'package:codeatlas_mobile/features/ai/data/ai_coach_repository.dart';
import 'package:codeatlas_mobile/features/ai/data/ai_context.dart';
import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/link_opener.dart';
import 'package:codeatlas_mobile/core/network/token_storage.dart';
import 'package:codeatlas_mobile/features/algorithms/data/algorithm_repository.dart';
import 'package:codeatlas_mobile/features/explore/data/terms_repository.dart';
import 'package:codeatlas_mobile/features/git/data/git_repository.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/interview/data/interview_repository.dart';
import 'package:codeatlas_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:codeatlas_mobile/features/projects/data/project_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_ai_repository.dart';
import 'fake_algorithm_repository.dart';
import 'fake_explore_repositories.dart';
import 'fake_home_repository.dart';
import 'fake_roadmap_repository.dart';
import 'fake_step7_repositories.dart';
import 'fakes.dart';

/// Oturumu açık gerçek uygulama; yalnızca veri kaynakları sahtedir.
class LearningApp {
  final algorithms = FakeAlgorithmRepository();
  final terms = FakeTermsRepository();
  final home = FakeHomeRepository();
  final preferences = FakePreferencesRepository();
  final projects = FakeProjectRepository();
  final interview = FakeInterviewRepository();
  final git = FakeGitLessonRepository();
  final roadmap = FakeRoadmapRepository();
  final ai = FakeAiCoachRepository();

  /// Cihazda saklı ayarlar.
  final stored = <String, Object>{'onboarding_seen': true};
  late SharedPreferences shared;
  final openedLinks = <String>[];
  bool linkOpens = true;

  /// AI bağlam önbelleğinin gördüğü saat.
  DateTime now = DateTime(2026);

  /// 1 numaralı alan seçili: [total] konunun [done] tanesi tamamlanmış.
  void selectRoadmap({int total = 8, int done = 2}) {
    preferences.current = const UserPreferences(
      level: 'Orta',
      goal: 'Staj',
      weeklyMinutes: 300,
      activeAreaId: 1,
    );
    roadmap.roadmaps[1] = sampleRoadmap(
      1,
      'Backend Geliştirme',
      total: total,
      done: done,
    );
  }

  /// Uygulamayı açar; [path] verilirse o sayfayı üstüne açar.
  Future<void> pump(
    WidgetTester tester, {
    String? path,
    Size size = const Size(420, 3200),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(stored);
    shared = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(shared),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage('t1')),
          httpAdapterProvider.overrideWithValue(
            FakeAdapter((_) => ok(userJson)),
          ),
          homeRepositoryProvider.overrideWithValue(home),
          algorithmRepositoryProvider.overrideWithValue(algorithms),
          termsRepositoryProvider.overrideWithValue(terms),
          preferencesRepositoryProvider.overrideWithValue(preferences),
          projectRepositoryProvider.overrideWithValue(projects),
          interviewRepositoryProvider.overrideWithValue(interview),
          gitLessonRepositoryProvider.overrideWithValue(git),
          roadmapRepositoryProvider.overrideWithValue(roadmap),
          aiCoachRepositoryProvider.overrideWithValue(ai),
          coachClockProvider.overrideWithValue(() => now),
          linkOpenerProvider.overrideWithValue((url) async {
            openedLinks.add(url);
            return linkOpens;
          }),
        ],
        child: const CodeAtlasApp(),
      ),
    );
    await tester.pumpAndSettle();
    if (path != null) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(path);
      await tester.pumpAndSettle();
    }
  }
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool chipSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;
