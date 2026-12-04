import 'dart:async';

import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/network/link_opener.dart';
import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/core/widgets/progress_bar.dart';
import 'package:codeatlas_mobile/core/widgets/skeleton.dart';
import 'package:codeatlas_mobile/features/auth/data/app_user.dart';
import 'package:codeatlas_mobile/features/auth/presentation/auth_controller.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/home/presentation/home_screen.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_explore_repositories.dart';
import '../../support/fake_home_repository.dart';
import '../../support/fake_roadmap_repository.dart';

class _SignedInAuth extends AuthController {
  @override
  AuthState build() =>
      const SignedIn(AppUser(id: 'u-1', name: 'Ada', email: 'ada@example.com'));
}

void main() {
  late FakeHomeRepository repository;
  late List<String> openedLinks;

  setUp(() {
    repository = FakeHomeRepository();
    openedLinks = [];
  });

  Future<void> pumpHome(WidgetTester tester, {bool settle = true}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: HomeScreen()),
        ),
        GoRoute(path: '/explore', builder: (_, _) => const Text('KEŞFET')),
        GoRoute(
          path: '/roadmap/:id',
          builder: (_, state) =>
              Scaffold(appBar: AppBar(), body: Text('YOL ${state.uri}')),
          routes: [
            GoRoute(
              path: 'topic/:topicId',
              builder: (_, state) => Scaffold(
                appBar: AppBar(),
                body: Text('KONU ${state.pathParameters['topicId']}'),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authControllerProvider.overrideWith(_SignedInAuth.new),
          homeRepositoryProvider.overrideWithValue(repository),
          roadmapRepositoryProvider.overrideWithValue(
            FakeRoadmapRepository()
              ..roadmaps[1] = sampleRoadmap(1, 'Backend Geliştirme', done: 1),
          ),
          preferencesRepositoryProvider.overrideWithValue(
            FakePreferencesRepository()
              ..current = const UserPreferences(activeAreaId: 1),
          ),
          linkOpenerProvider.overrideWithValue((url) async {
            openedLinks.add(url);
            return url.startsWith('https');
          }),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  testWidgets('tüm bölümler gerçek verilerle görünür', (tester) async {
    await pumpHome(tester);
    for (final text in [
      'Merhaba, Ada 👋',
      'Bugün ne öğrenmek istiyorsun?',
      'Devam Eden Öğrenme',
      'Backend Geliştirme Yol Haritası',
      'Son çalıştığın konu: Git ve GitHub',
      'Sıradaki konu: HTTP ve REST API',
      '%29',
      '6 / 21 konu tamamlandı',
      'Kariyer Yolları',
      '21 konu',
      'Başlangıç - İleri',
      'Önerilen Kaynaklar',
      'Spring Boot Rehberi',
      'Spring Boot • Orta',
      'Yazılım Dilleri ve Teknolojiler',
      'Java',
      '9 algoritma konusu',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.widget<ProgressBar>(find.byType(ProgressBar)).value, 0.29);
  });

  testWidgets('backend de olmayan alanlar gösterilmez', (tester) async {
    await pumpHome(tester);
    for (final pattern in ['XP', 'Gün', 'Saat', 'Günlük', 'Modül', '4.9']) {
      expect(find.textContaining(pattern), findsNothing, reason: pattern);
    }
  });

  testWidgets('yol haritası yoksa seçim kartı Keşfet e götürür', (
    tester,
  ) async {
    repository.onDashboard = () async => const Dashboard();
    await pumpHome(tester);
    expect(find.text('Devam Eden Öğrenme'), findsNothing);
    await tester.tap(find.text('Bir yol haritası seç'));
    await tester.pumpAndSettle();
    expect(find.text('KEŞFET'), findsOneWidget);
  });

  testWidgets('devam et butonu sıradaki konuyu açar', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Kaldığın Yerden Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('KONU 102'), findsOneWidget);

    // Geri dönünce yol haritası gelir.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('YOL /roadmap/1?scroll=next'), findsOneWidget);
  });

  testWidgets('arama kutusu Keşfet e götürür', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.textContaining('teknoloji ara'));
    await tester.pumpAndSettle();
    expect(find.text('KEŞFET'), findsOneWidget);
  });

  testWidgets('Tümünü Gör Keşfet e götürür', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Tümünü Gör'));
    await tester.pumpAndSettle();
    expect(find.text('KEŞFET'), findsOneWidget);
  });

  testWidgets('kaynak kartı bağlantıyı açar, açılamazsa uyarır', (
    tester,
  ) async {
    await pumpHome(tester);
    await tester.tap(find.text('Spring Boot Rehberi'));
    await tester.pumpAndSettle();
    expect(openedLinks, ['https://docs.spring.io']);
    expect(find.text('Bağlantı açılamadı.'), findsNothing);

    repository.onResources = () async => const [
      LearningResource(id: 2, title: 'Bozuk', url: 'file:///x'),
    ];
    await tester.fling(
      find.text('Merhaba, Ada 👋'),
      const Offset(0, 500),
      1000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bozuk'));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı açılamadı.'), findsOneWidget);
  });

  testWidgets('yüklenirken iskelet görünür', (tester) async {
    final never = Completer<Never>();
    repository
      ..onDashboard = (() => never.future)
      ..onAreas = (() => never.future)
      ..onResources = (() => never.future)
      ..onLanguages = (() => never.future);
    await pumpHome(tester, settle: false);
    // Mavi kart, iki kart sırası ve dil ızgarası.
    expect(find.byType(Skeleton), findsAtLeastNWidgets(6));
    expect(find.text('Tekrar Dene'), findsNothing);
  });

  testWidgets('hatalı bölüm Tekrar Dene ile düzelir, diğerleri çalışır', (
    tester,
  ) async {
    repository.onAreas = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await pumpHome(tester);
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Spring Boot Rehberi'), findsOneWidget);

    repository.onAreas = () async => [sampleArea];
    await tester.tap(find.text('Tekrar Dene'));
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya ulaşılamıyor.'), findsNothing);
    expect(find.text('21 konu'), findsOneWidget);
  });

  testWidgets('boş listeler açıklama gösterir', (tester) async {
    repository
      ..onAreas = (() async => [])
      ..onResources = (() async => [])
      ..onLanguages = (() async => []);
    await pumpHome(tester);
    expect(find.text('Henüz kariyer yolu eklenmemiş.'), findsOneWidget);
    expect(find.text('Henüz kaynak eklenmemiş.'), findsOneWidget);
    expect(find.text('Henüz dil eklenmemiş.'), findsOneWidget);
  });

  testWidgets('yol haritası özeti alınamazsa kart yine görünür', (
    tester,
  ) async {
    repository.onSummary = (_) async => throw const ApiException('hata');
    await pumpHome(tester);
    expect(find.text('Backend Geliştirme'), findsOneWidget);
    expect(find.textContaining(' konu tamamlandı'), findsOneWidget);
    expect(find.text('21 konu'), findsNothing);
  });

  testWidgets('aşağı çekince veriler yenilenir', (tester) async {
    await pumpHome(tester);
    expect(repository.dashboardCalls, 1);
    repository.onDashboard = () async => const Dashboard(
      areaName: 'Backend Geliştirme',
      percent: 33,
      completedTopics: 7,
      totalTopics: 21,
    );
    await tester.fling(
      find.text('Merhaba, Ada 👋'),
      const Offset(0, 500),
      1000,
    );
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 2);
    expect(find.text('%33'), findsOneWidget);
  });

  testWidgets('dar telefon ekranında taşma olmaz', (tester) async {
    await pumpHome(tester);
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
