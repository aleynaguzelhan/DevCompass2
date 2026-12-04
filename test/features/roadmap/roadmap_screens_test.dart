import 'dart:async';

import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/core/widgets/skeleton.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/pdf_store.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_models.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/my_roadmaps_screen.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/roadmap_detail_screen.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/topic_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_explore_repositories.dart';
import '../../support/fake_home_repository.dart';
import '../../support/fake_roadmap_repository.dart';

late FakeRoadmapRepository roadmaps;
late FakeHomeRepository home;
late FakePreferencesRepository preferences;
late List<String> saved;
late bool opens;

Future<void> pump(
  WidgetTester tester, {
  String location = '/roadmaps',
  Size size = const Size(400, 900),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/roadmaps',
        builder: (_, _) => const Scaffold(body: MyRoadmapsScreen()),
      ),
      GoRoute(path: '/explore', builder: (_, _) => const Text('KEŞFET')),
      GoRoute(
        path: '/roadmap/:id',
        builder: (_, state) => RoadmapDetailScreen(
          areaId: int.parse(state.pathParameters['id']!),
          scrollToNext: state.uri.queryParameters['scroll'] == 'next',
        ),
        routes: [
          GoRoute(
            path: 'topic/:topicId',
            builder: (_, state) => TopicScreen(
              areaId: int.parse(state.pathParameters['id']!),
              topicId: int.parse(state.pathParameters['topicId']!),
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
        roadmapRepositoryProvider.overrideWithValue(roadmaps),
        homeRepositoryProvider.overrideWithValue(home),
        preferencesRepositoryProvider.overrideWithValue(preferences),
        pdfSaverProvider.overrideWithValue((area, bytes) async {
          saved.add(area);
          return 'C:/indirilenler/$area.pdf';
        }),
        fileOpenerProvider.overrideWithValue((_) async => opens),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
}

void main() {
  setUp(() {
    roadmaps = FakeRoadmapRepository()
      ..roadmaps.addAll({
        1: sampleRoadmap(1, 'Backend Geliştirme', done: 1),
        2: sampleRoadmap(2, 'Mobil Geliştirme', done: 4),
        3: sampleRoadmap(3, 'Oyun Geliştirme'),
      });
    home = FakeHomeRepository()
      ..onAreas = (() async => const [
        LearningArea(id: 1, name: 'Backend Geliştirme'),
        LearningArea(id: 2, name: 'Mobil Geliştirme'),
        LearningArea(id: 3, name: 'Oyun Geliştirme'),
      ]);
    preferences = FakePreferencesRepository()
      ..current = const UserPreferences(activeAreaId: 1);
    saved = [];
    opens = true;
  });

  testWidgets('liste seçili alanı ve ilerlemesi olanları gösterir', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Yol Haritalarım'), findsOneWidget);
    expect(find.text('Tümü (2)'), findsOneWidget);
    expect(find.text('Devam Eden (1)'), findsOneWidget);
    expect(find.text('Tamamlanan (1)'), findsOneWidget);
    expect(find.text('Backend Geliştirme'), findsOneWidget);
    expect(find.text('Oyun Geliştirme'), findsNothing);
    expect(find.text('%25 Tamamlandı'), findsOneWidget);
    expect(find.text('1 / 4 konu'), findsOneWidget);
    expect(find.text('Tamamlandı'), findsOneWidget);
    expect(find.text('Başlangıç - Orta'), findsNWidgets(2));

    await tester.tap(find.text('Tamamlanan (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Mobil Geliştirme'), findsOneWidget);
    expect(find.text('Backend Geliştirme'), findsNothing);
  });

  testWidgets('ilerleme yoksa yalnızca seçili alan istenir', (tester) async {
    roadmaps.roadmaps[1] = sampleRoadmap(1, 'Backend Geliştirme');
    roadmaps.onCompletedCount = () async => 0;
    await pump(tester);
    expect(roadmaps.requested, [1]);
    expect(find.text('Devam Eden (1)'), findsOneWidget);

    await tester.tap(find.text('Tamamlanan (0)'));
    await tester.pumpAndSettle();
    expect(
      find.text('Henüz tamamladığın bir yol haritası yok.'),
      findsOneWidget,
    );
  });

  testWidgets('seçim yoksa boş durum Keşfet e götürür', (tester) async {
    preferences.current = const UserPreferences();
    roadmaps.onCompletedCount = () async => 0;
    await pump(tester);
    expect(find.text('Henüz bir yol haritası seçmedin'), findsOneWidget);
    await tester.tap(find.text('Keşfet\'e Git'));
    await tester.pumpAndSettle();
    expect(find.text('KEŞFET'), findsOneWidget);
  });

  testWidgets('yüklenirken iskelet, hatada Tekrar Dene', (tester) async {
    final gate = Completer<int>();
    roadmaps.onCompletedCount = () => gate.future;
    await pump(tester, settle: false);
    expect(find.byType(Skeleton), findsNWidgets(2));

    gate.completeError(const ApiException('Sunucuya ulaşılamıyor.'));
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);

    roadmaps.onCompletedCount = null;
    await tester.tap(find.text('Tekrar Dene'));
    await tester.pumpAndSettle();
    expect(find.text('Tümü (2)'), findsOneWidget);
  });

  testWidgets('karta dokununca detay ve zaman çizelgesi açılır', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Backend Geliştirme'));
    await tester.pumpAndSettle();

    expect(find.byType(RoadmapDetailScreen), findsOneWidget);
    expect(find.text('PDF indir'), findsOneWidget);
    expect(find.text('Başlangıç'), findsOneWidget);
    expect(find.text('Orta'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    expect(find.byIcon(Icons.circle_outlined), findsNWidgets(2));
    expect(find.text('Sıradaki'), findsOneWidget);

    await tester.tap(find.text('Konu 2'));
    await tester.pumpAndSettle();
    expect(find.byType(TopicScreen), findsOneWidget);
    expect(find.text('Konunun açıklaması.'), findsOneWidget);
  });

  testWidgets('scroll=next sıradaki konuya kaydırır', (tester) async {
    roadmaps.roadmaps[1] = sampleRoadmap(
      1,
      'Backend Geliştirme',
      total: 30,
      done: 20,
    );
    await pump(
      tester,
      location: '/roadmap/1?scroll=next',
      size: const Size(400, 600),
    );
    final top = tester.getTopLeft(find.text('Konu 21')).dy;
    expect(top, inInclusiveRange(0, 600));
    expect(tester.getTopLeft(find.text('PDF indir')).dy, lessThan(0));
  });

  testWidgets('üstte konu varken gelen veri, dönünce kaydırılır', (
    tester,
  ) async {
    final long = sampleRoadmap(1, 'Backend Geliştirme', total: 30, done: 20);
    final gate = Completer<Roadmap>();
    roadmaps.onRoadmap = (_) => gate.future;
    await pump(
      tester,
      location: '/roadmap/1?scroll=next',
      size: const Size(400, 600),
      settle: false,
    );
    final router = GoRouter.of(
      tester.element(find.byType(RoadmapDetailScreen)),
    );
    router.push('/roadmap/1/topic/121');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    gate.complete(long);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Konu 21')).dy,
      inInclusiveRange(0, 600),
    );
    expect(tester.getTopLeft(find.text('PDF indir')).dy, lessThan(0));
  });

  testWidgets('scroll istenmezse sayfa en üstte kalır', (tester) async {
    roadmaps.roadmaps[1] = sampleRoadmap(
      1,
      'Backend Geliştirme',
      total: 30,
      done: 20,
    );
    await pump(tester, location: '/roadmap/1', size: const Size(400, 600));
    expect(
      tester.getTopLeft(find.text('PDF indir')).dy,
      inInclusiveRange(0, 600),
    );
  });

  testWidgets('PDF kaydedilir ve yolu bildirilir', (tester) async {
    await pump(tester, location: '/roadmap/1');
    await tester.tap(find.text('PDF indir'));
    await tester.pumpAndSettle();
    expect(saved, ['Backend Geliştirme']);
    expect(
      find.text('PDF kaydedildi: C:/indirilenler/Backend Geliştirme.pdf'),
      findsOneWidget,
    );

    opens = false;
    await tester.tap(find.text('PDF indir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('açılamadı'), findsOneWidget);
  });

  testWidgets('PDF alınamazsa uyarır ve hiçbir şey kaydetmez', (tester) async {
    roadmaps.onPdf = (_) async => throw const ApiException('Sunucu hatası.');
    await pump(tester, location: '/roadmap/1');
    await tester.tap(find.text('PDF indir'));
    await tester.pumpAndSettle();
    expect(find.text('PDF indirilemedi. Sunucu hatası.'), findsOneWidget);
    expect(saved, isEmpty);
  });

  testWidgets('detay hatası ve olmayan konu açıklanır', (tester) async {
    roadmaps.onRoadmap = (_) async =>
        throw const ApiException('Öğrenme alanı bulunamadı.');
    await pump(tester, location: '/roadmap/1');
    expect(find.text('Öğrenme alanı bulunamadı.'), findsOneWidget);

    roadmaps.onRoadmap = null;
    await tester.tap(find.text('Tekrar Dene'));
    await tester.pumpAndSettle();
    expect(find.text('Konu 1'), findsOneWidget);
  });

  testWidgets('dar ekranda taşma olmaz', (tester) async {
    await pump(tester, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Backend Geliştirme'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
