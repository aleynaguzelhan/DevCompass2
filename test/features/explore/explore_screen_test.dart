import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/features/explore/data/terms_repository.dart';
import 'package:codeatlas_mobile/features/explore/presentation/area_detail_screen.dart';
import 'package:codeatlas_mobile/features/explore/presentation/explore_screen.dart';
import 'package:codeatlas_mobile/features/explore/presentation/search_filter.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_explore_repositories.dart';
import '../../support/fake_home_repository.dart';

const mobileArea = LearningArea(
  id: 2,
  name: 'Mobil Geliştirme',
  description: 'Mobil Geliştirme için öğrenme yolu.',
);

const summary = RoadmapSummary(
  topicCount: 7,
  levelLabel: 'Başlangıç - İleri',
  topicTitles: ['K1', 'K2', 'K3', 'K4', 'K5', 'K6', 'K7'],
);

late FakeHomeRepository home;
late FakeTermsRepository terms;
late FakePreferencesRepository preferences;

Future<void> pump(WidgetTester tester, {String location = '/explore'}) async {
  // Bütün içerik kaydırmadan görünsün.
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/explore',
        builder: (_, _) => const Scaffold(body: ExploreScreen()),
      ),
      GoRoute(
        path: '/area/:id',
        builder: (_, state) =>
            AreaDetailScreen(areaId: int.tryParse(state.pathParameters['id']!)),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Text('ANA SAYFA')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        homeRepositoryProvider.overrideWithValue(home),
        termsRepositoryProvider.overrideWithValue(terms),
        preferencesRepositoryProvider.overrideWithValue(preferences),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pumpAndSettle();
}

bool saveEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Kaydet'))
        .onPressed !=
    null;

void main() {
  setUp(() {
    home = FakeHomeRepository()
      ..onAreas = (() async => [sampleArea, mobileArea])
      ..onSummary = ((_) async => summary);
    terms = FakeTermsRepository();
    preferences = FakePreferencesRepository();
  });

  test('arama Türkçe harf ve büyük küçük farkını yok sayar', () {
    expect(matchesQuery('GELISTIRME', ['Backend Geliştirme']), isTrue);
    expect(matchesQuery('api  rest', ['REST', 'bir API stili']), isTrue);
    expect(matchesQuery('oyun', ['Backend Geliştirme', null]), isFalse);
  });

  testWidgets('keşfet yolları ve dilleri gösterir', (tester) async {
    await pump(tester);
    expect(find.text('Kariyer Yolları'), findsOneWidget);
    expect(find.text('Backend Geliştirme'), findsOneWidget);
    expect(find.text('Mobil Geliştirme'), findsOneWidget);
    expect(find.text('Yazılım Dilleri'), findsOneWidget);
    expect(find.text('Java'), findsOneWidget);
    expect(find.text('Terimler'), findsNothing);
  });

  testWidgets('arama alanları ve terimleri süzer, temizlenir', (tester) async {
    await pump(tester);
    await search(tester, 'mobil');
    expect(find.text('Mobil Geliştirme'), findsOneWidget);
    expect(find.text('Backend Geliştirme'), findsNothing);
    expect(find.text('Eşleşen terim yok.'), findsOneWidget);
    expect(find.text('Yazılım Dilleri'), findsNothing);

    await search(tester, 'api');
    expect(find.text('API'), findsOneWidget);
    expect(find.text(sampleTerm.definition), findsOneWidget);
    expect(find.text('Eşleşen kariyer yolu yok.'), findsOneWidget);

    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pumpAndSettle();
    expect(find.text('Backend Geliştirme'), findsOneWidget);
    expect(find.text('Yazılım Dilleri'), findsOneWidget);
  });

  testWidgets('hata Tekrar Dene ile düzelir, boş liste açıklanır', (
    tester,
  ) async {
    home.onAreas = () async => throw const ApiException('Sunucu kapalı.');
    terms.onTerms = () async => const [];
    await pump(tester);
    expect(find.text('Sunucu kapalı.'), findsOneWidget);

    home.onAreas = () async => const [];
    await tester.tap(find.text('Tekrar Dene'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz kariyer yolu eklenmemiş.'), findsOneWidget);

    await search(tester, 'x');
    expect(find.text('Eşleşen terim yok.'), findsOneWidget);
  });

  testWidgets('alan detayı ilk 5 konuyu ve kalan sayısını gösterir', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Backend Geliştirme'));
    await tester.pumpAndSettle();

    expect(find.text(sampleArea.description!), findsOneWidget);
    expect(find.text('Başlangıç - İleri'), findsOneWidget);
    expect(find.text('7 konu'), findsOneWidget);
    expect(find.text('K5'), findsOneWidget);
    expect(find.text('K6'), findsNothing);
    expect(find.text('ve 2 konu daha'), findsOneWidget);
    expect(find.text('Bu Yolu Seç'), findsOneWidget);
  });

  testWidgets('seçili alanda Seçili Yol yazar', (tester) async {
    preferences.current = const UserPreferences(activeAreaId: 1);
    await pump(tester, location: '/area/1');
    expect(find.text('Seçili Yol ✓'), findsOneWidget);
    expect(find.text('Bu Yolu Seç'), findsNothing);
  });

  testWidgets('olmayan alan açıklanır', (tester) async {
    await pump(tester, location: '/area/99');
    expect(find.text('Bu kariyer yolu bulunamadı.'), findsOneWidget);
    expect(find.text('Bu Yolu Seç'), findsNothing);
  });

  testWidgets('zorunlu alanlar dolunca kaydeder ve ana sayfaya döner', (
    tester,
  ) async {
    await pump(tester, location: '/area/1');
    await tester.tap(find.text('Bu Yolu Seç'));
    await tester.pumpAndSettle();
    expect(saveEnabled(tester), isFalse);

    await tester.tap(find.text('Orta'));
    await tester.tap(find.text('Staj'));
    await tester.tap(find.text('5 saat'));
    await tester.pumpAndSettle();
    expect(saveEnabled(tester), isTrue);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(preferences.saved, [
      (areaId: 1, level: 'Orta', goal: 'Staj', weeklyMinutes: 300),
    ]);
    expect(find.text('ANA SAYFA'), findsOneWidget);
  });

  testWidgets('mevcut tercihler önceden dolu gelir, hata sayfada kalır', (
    tester,
  ) async {
    preferences.current = const UserPreferences(
      level: 'İleri',
      goal: 'Terfi',
      activeAreaId: 2,
      weeklyMinutes: 90,
    );
    preferences.onSave = () async =>
        throw const ApiException('Alan bulunamadı.');
    await pump(tester, location: '/area/1');
    await tester.tap(find.text('Bu Yolu Seç'));
    await tester.pumpAndSettle();
    expect(find.text('90 dakika'), findsOneWidget);
    expect(saveEnabled(tester), isTrue);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Alan bulunamadı.'), findsOneWidget);
    expect(find.text('ANA SAYFA'), findsNothing);
    expect(preferences.saved.single.goal, 'Terfi');
  });
}
