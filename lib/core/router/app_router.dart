import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai/presentation/chat_history_screen.dart';
import '../../features/ai/presentation/coach_screen.dart';
import '../../features/ai/presentation/prompt_workshop_screen.dart';
import '../../features/algorithms/presentation/algorithm_topic_screen.dart';
import '../../features/algorithms/presentation/algorithms_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/explore/presentation/area_detail_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/git/presentation/git_lesson_screen.dart';
import '../../features/git/presentation/git_lessons_screen.dart';
import '../../features/glossary/presentation/glossary_screen.dart';
import '../../features/glossary/presentation/term_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/interview/presentation/interview_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/onboarding/data/onboarding_repository.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/edit_preferences_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/projects/presentation/project_form_screen.dart';
import '../../features/projects/presentation/my_project_screen.dart';
import '../../features/projects/presentation/my_projects_screen.dart';
import '../../features/projects/presentation/project_suggestion_screen.dart';
import '../../features/projects/presentation/project_suggestions_screen.dart';
import '../../features/resources/presentation/resources_screen.dart';
import '../../features/roadmap/presentation/my_roadmaps_screen.dart';
import '../../features/roadmap/presentation/roadmap_detail_screen.dart';
import '../../features/roadmap/presentation/topic_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/stats/presentation/statistics_screen.dart';

const _entryRoutes = {'/splash', '/onboarding', '/login', '/register'};

/// Oturum durumuna göre gidilmesi gereken yol; `null` ise yerinde kal.
String? redirectFor({
  required AuthState auth,
  required bool onboardingSeen,
  required String location,
}) {
  String? goTo(String target) => location == target ? null : target;

  return switch (auth) {
    AuthChecking() || AuthUnreachable() => goTo('/splash'),
    SignedIn() => _entryRoutes.contains(location) ? '/home' : null,
    SignedOut() when !onboardingSeen => goTo('/onboarding'),
    SignedOut() =>
      location == '/login' || location == '/register' ? null : '/login',
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(onboardingSeenProvider, (_, _) => refresh.value++);

  GoRoute tab(
    String path,
    Widget screen, [
    List<RouteBase> routes = const [],
  ]) => GoRoute(path: path, builder: (_, _) => screen, routes: routes);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (_, state) => redirectFor(
      auth: ref.read(authControllerProvider),
      onboardingSeen: ref.read(onboardingSeenProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      // Sekmelerin üzerine açılır; geri tuşu geldiği ekrana döner.
      GoRoute(
        path: '/area/:id',
        builder: (_, state) => AreaDetailScreen(
          areaId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/roadmap/:id',
        builder: (_, state) => RoadmapDetailScreen(
          areaId: int.tryParse(state.pathParameters['id']!) ?? -1,
          scrollToNext: state.uri.queryParameters['scroll'] == 'next',
        ),
        routes: [
          GoRoute(
            path: 'topic/:topicId',
            builder: (_, state) => TopicScreen(
              areaId: int.tryParse(state.pathParameters['id']!) ?? -1,
              topicId: int.tryParse(state.pathParameters['topicId']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/algorithms',
        builder: (_, state) =>
            AlgorithmsScreen(initialLanguage: state.uri.queryParameters['dil']),
        routes: [
          GoRoute(
            path: ':topicId',
            builder: (_, state) => AlgorithmTopicScreen(
              topicId: int.tryParse(state.pathParameters['topicId']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/prompt-workshop',
        builder: (_, _) => const PromptWorkshopScreen(),
      ),
      GoRoute(
        path: '/glossary',
        builder: (_, state) => GlossaryScreen(
          initialCategory: state.uri.queryParameters['kategori'],
        ),
        routes: [
          GoRoute(
            path: ':termId',
            builder: (_, state) => TermScreen(
              termId: int.tryParse(state.pathParameters['termId']!),
            ),
          ),
        ],
      ),
      GoRoute(path: '/resources', builder: (_, _) => const ResourcesScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/statistics', builder: (_, _) => const StatisticsScreen()),
      GoRoute(
        path: '/preferences',
        builder: (_, _) => const EditPreferencesScreen(),
      ),
      // Oturum açıkken karşılama ekranlarını yeniden izlemek için.
      GoRoute(
        path: '/intro',
        builder: (_, _) => const OnboardingScreen(replay: true),
      ),
      GoRoute(
        path: '/projects',
        builder: (_, _) => const ProjectSuggestionsScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => ProjectSuggestionScreen(
              suggestionId: int.tryParse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/my-projects',
        builder: (_, _) => const MyProjectsScreen(),
        routes: [
          // ':id' yolundan önce gelmeli.
          GoRoute(path: 'new', builder: (_, _) => const ProjectFormScreen()),
          GoRoute(
            path: ':id',
            builder: (_, state) => MyProjectScreen(
              projectId: int.tryParse(state.pathParameters['id']!),
            ),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, state) => ProjectFormScreen.edit(
                  projectId: int.tryParse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/interview',
        builder: (_, state) =>
            InterviewScreen(roadmapName: state.uri.queryParameters['yol']),
      ),
      GoRoute(
        path: '/git',
        builder: (_, _) => const GitLessonsScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => GitLessonScreen(
              lessonId: int.tryParse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [tab('/home', const HomeScreen())]),
          StatefulShellBranch(routes: [tab('/explore', const ExploreScreen())]),
          StatefulShellBranch(
            routes: [tab('/roadmaps', const MyRoadmapsScreen())],
          ),
          StatefulShellBranch(
            routes: [
              tab('/coach', const CoachScreen(), [
                GoRoute(
                  path: 'history',
                  builder: (_, _) => const ChatHistoryScreen(),
                ),
              ]),
            ],
          ),
          StatefulShellBranch(
            routes: [
              tab('/more', const MoreScreen(), [
                GoRoute(
                  path: 'profile',
                  builder: (_, _) => const ProfileScreen(),
                ),
              ]),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
