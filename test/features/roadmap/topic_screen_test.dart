import 'dart:async';

import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/network/link_opener.dart';
import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/core/widgets/skeleton.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/home/presentation/home_providers.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/topic_cycle.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/roadmap_providers.dart';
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
late List<String> openedLinks;
late bool linkOpens;

/// Konu ekranının altında duran, ilerlemeyi dinleyen bir sayfa.
class _Probe extends ConsumerWidget {
  const _Probe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = ref.watch(roadmapProvider(1)).value;
    final mine = ref.watch(myRoadmapsProvider).value;
    ref.watch(dashboardProvider);
    return Scaffold(
      body: Column(
        children: [
          Text('YOL %${roadmap?.percent}'),
          Text('LISTE %${mine?.items.firstOrNull?.percent}'),
          TextButton(
            onPressed: () => context.push('/roadmap/1/topic/102'),
            child: const Text('KONUYU AÇ'),
          ),
        ],
      ),
    );
  }
}

Future<void> pump(
  WidgetTester tester, {
  int topicId = 102,
  Size size = const Size(400, 2400),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/roadmap/1/topic/$topicId',
    routes: [
      GoRoute(path: '/probe', builder: (_, _) => const _Probe()),
      GoRoute(path: '/roadmaps', builder: (_, _) => const Text('LISTEM')),
      GoRoute(path: '/projects', builder: (_, _) => const Text('PROJELER')),
      GoRoute(
        path: '/interview',
        builder: (_, state) =>
            Text('MULAKAT ${state.uri.queryParameters['yol']}'),
      ),
      GoRoute(
        path: '/roadmap/:id/topic/:topicId',
        builder: (_, state) => TopicScreen(
          areaId: int.parse(state.pathParameters['id']!),
          topicId: int.parse(state.pathParameters['topicId']!),
        ),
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
        preferencesRepositoryProvider.overrideWithValue(
          FakePreferencesRepository()
            ..current = const UserPreferences(activeAreaId: 1),
        ),
        linkOpenerProvider.overrideWithValue((url) async {
          openedLinks.add(url);
          return linkOpens;
        }),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
}

Future<void> tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    roadmaps = FakeRoadmapRepository()
      ..roadmaps[1] = sampleRoadmap(1, 'Backend Geliştirme', done: 1);
    home = FakeHomeRepository();
    openedLinks = [];
    linkOpens = true;
  });

  testWidgets('başlık ve bütün bölümler görünür', (tester) async {
    await pump(tester);
    for (final text in [
      'Backend Geliştirme',
      'Konu 2',
      'Başlangıç',
      'Sıradaki',
      'Bu konuda ne öğreneceksin',
      'Konunun açıklaması.',
      'Ön koşul yok.',
      'Önerilen Kaynaklar',
      'Kaynak: resmî dokümantasyonu incele.',
      'Pratik Görevler',
      'Alıştırma: küçük bir örnek yaz.',
      'Dizi toplamı',
      'Örnek Proje',
      'Proje adımı: küçük bir projede kullan.',
      'Görev takip API',
      'Boş girdi reddedilir.',
      'Bu alandan mülakat soruları',
      'Tamamlandı Olarak İşaretle',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tap(tester, 'REST nedir?');
    expect(find.text('Kaynak odaklılık'), findsOneWidget);
  });

  testWidgets('verisi olmayan bölümler gösterilmez', (tester) async {
    roadmaps.onCycle = (_) async => const TopicCycle(description: 'Yalnız bu.');
    await pump(tester);
    expect(find.text('Yalnız bu.'), findsOneWidget);
    for (final title in [
      'Önerilen Kaynaklar',
      'Pratik Görevler',
      'Örnek Proje',
      'Bu alandan mülakat soruları',
    ]) {
      expect(find.text(title), findsNothing, reason: title);
    }
  });

  testWidgets('kaynak tarayıcıda açılır, açılamazsa uyarır', (tester) async {
    await pump(tester);
    await tap(tester, 'Spring Boot Rehberi');
    expect(openedLinks, ['https://docs.spring.io']);
    expect(find.text('Bağlantı açılamadı.'), findsNothing);

    linkOpens = false;
    await tap(tester, 'Spring Boot Rehberi');
    expect(find.text('Bağlantı açılamadı.'), findsOneWidget);
  });

  testWidgets('durum etiketi: tamamlanan ve başlanmayan', (tester) async {
    await pump(tester, topicId: 101);
    expect(find.text('Tamamlandı'), findsOneWidget);
    expect(find.text('Tamamlandı ✓'), findsOneWidget);

    await tap(tester, 'Sonraki');
    await tap(tester, 'Sonraki');
    expect(find.text('Konu 3'), findsOneWidget);
    expect(find.text('Başlanmadı'), findsOneWidget);
    expect(find.textContaining('Devam'), findsNothing);
  });

  testWidgets('önceki ve sonraki uçlarda kapalıdır', (tester) async {
    bool enabled(String label) =>
        tester
            .widget<OutlinedButton>(
              find.ancestor(
                of: find.text(label),
                matching: find.bySubtype<OutlinedButton>(),
              ),
            )
            .onPressed !=
        null;

    await pump(tester, topicId: 101);
    expect(enabled('Önceki'), isFalse);
    expect(enabled('Sonraki'), isTrue);
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'Sonraki');
    }
    expect(find.text('Konu 4'), findsOneWidget);
    expect(enabled('Sonraki'), isFalse);
    await tap(tester, 'Önceki');
    expect(find.text('Konu 3'), findsOneWidget);
  });

  testWidgets('işaretler, sıradakini önerir ve geri alır', (tester) async {
    await pump(tester);
    await tap(tester, 'Tamamlandı Olarak İşaretle');
    expect(roadmaps.saved, [(topicId: 102, completed: true)]);
    expect(find.text('Konu tamamlandı.'), findsOneWidget);
    expect(find.text('Tamamlandı ✓'), findsOneWidget);
    expect(find.text('Sıradaki: Konu 3 →'), findsOneWidget);
    expect(find.text('Tebrikler!'), findsNothing);

    await tap(tester, 'Geri Al');
    expect(roadmaps.saved.last, (topicId: 102, completed: false));
    expect(find.text('Tamamlandı Olarak İşaretle'), findsOneWidget);

    await tap(tester, 'Tamamlandı Olarak İşaretle');
    await tap(tester, 'Sıradaki: Konu 3 →');
    expect(find.text('Konu 3'), findsOneWidget);
    expect(find.text('Sıradaki'), findsOneWidget);
  });

  testWidgets('alttaki ekran, liste ve dashboard yenilenir', (tester) async {
    await pump(tester);
    final router = GoRouter.of(tester.element(find.byType(TopicScreen)));
    router.go('/probe');
    await tester.pumpAndSettle();
    expect(find.text('YOL %25'), findsOneWidget);
    expect(find.text('LISTE %25'), findsOneWidget);
    final dashboardCalls = home.dashboardCalls;

    await tap(tester, 'KONUYU AÇ');
    await tap(tester, 'Tamamlandı Olarak İşaretle');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('YOL %50'), findsOneWidget);
    expect(find.text('LISTE %50'), findsOneWidget);
    expect(home.dashboardCalls, greaterThan(dashboardCalls));
  });

  testWidgets('son konu bitince tebrik açılır', (tester) async {
    roadmaps.roadmaps[1] = sampleRoadmap(1, 'Backend Geliştirme', done: 3);
    await pump(tester, topicId: 104);
    await tap(tester, 'Tamamlandı Olarak İşaretle');
    expect(find.text('Tebrikler!'), findsOneWidget);
    expect(find.textContaining('Sıradaki:'), findsNothing);
    await tap(tester, 'Yol Haritalarım');
    expect(find.text('LISTEM'), findsOneWidget);
  });

  testWidgets('kayıt hatasında durum değişmez', (tester) async {
    roadmaps.onSave = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await pump(tester);
    await tap(tester, 'Tamamlandı Olarak İşaretle');
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Tamamlandı Olarak İşaretle'), findsOneWidget);
    expect(find.text('Sıradaki'), findsOneWidget);
  });

  testWidgets('içerik yüklenirken ve hatada başlık kalır', (tester) async {
    final gate = Completer<TopicCycle>();
    roadmaps.onCycle = (_) => gate.future;
    await pump(tester, settle: false);
    await tester.pump();
    expect(find.text('Konu 2'), findsOneWidget);
    expect(find.byType(Skeleton), findsOneWidget);

    gate.completeError(const ApiException('Konu bulunamadı.'));
    await tester.pumpAndSettle();
    expect(find.text('Konu bulunamadı.'), findsOneWidget);
    expect(find.text('Tamamlandı Olarak İşaretle'), findsOneWidget);

    roadmaps.onCycle = (_) async => sampleCycle;
    await tap(tester, 'Tekrar Dene');
    expect(find.text('Konunun açıklaması.'), findsOneWidget);
  });

  testWidgets('olmayan konu açıklanır', (tester) async {
    await pump(tester, topicId: 999);
    expect(find.text('Bu konu bulunamadı.'), findsOneWidget);
    expect(find.text('Tamamlandı Olarak İşaretle'), findsNothing);
  });

  testWidgets('sayfa sonunda işaretleyince geçiş butonları kesilmez', (
    tester,
  ) async {
    await pump(tester, size: const Size(420, 640));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -5000),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Tamamlandı Olarak İşaretle');

    // Alt bar büyüdü ve bildirim açık; butonlar yine tamamen üstte olmalı.
    final next = tester.getRect(find.text('Sonraki'));
    for (final overlay in [find.byType(SnackBar), find.text('Tamamlandı ✓')]) {
      expect(next.bottom, lessThan(tester.getRect(overlay).top));
    }
  });

  testWidgets('Tümünü Gör proje ve mülakat ekranlarını açar', (tester) async {
    await pump(tester);
    final links = find.text('Tümünü Gör');
    expect(links, findsNWidgets(2));
    final router = GoRouter.of(tester.element(find.byType(TopicScreen)));

    await tester.tap(links.first);
    await tester.pumpAndSettle();
    expect(find.text('PROJELER'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(links.last);
    await tester.pumpAndSettle();
    expect(find.text('MULAKAT Backend Geliştirme'), findsOneWidget);
  });

  testWidgets('dar ekranda taşma olmaz', (tester) async {
    await pump(tester, topicId: 101, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
