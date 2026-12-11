import 'package:codeatlas_mobile/app.dart';
import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/token_storage.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/home/presentation/home_screen.dart';
import 'package:codeatlas_mobile/features/home/presentation/widgets/continue_learning_card.dart';
import 'package:codeatlas_mobile/features/home/presentation/widgets/home_search_bar.dart';
import 'package:codeatlas_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/roadmap_detail_screen.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/topic_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_home_repository.dart';
import 'support/fakes.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  required MemoryTokenStorage storage,
  required FakeAdapter adapter,
  bool onboardingSeen = true,
  FakeHomeRepository? home,
}) async {
  SharedPreferences.setMockInitialValues({
    if (onboardingSeen) 'onboarding_seen': true,
  });
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        tokenStorageProvider.overrideWithValue(storage),
        httpAdapterProvider.overrideWithValue(adapter),
        homeRepositoryProvider.overrideWithValue(home ?? FakeHomeRepository()),
      ],
      child: const CodeAtlasApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('devam butonu ve sekme yol haritasını gösterir', (tester) async {
    var done = false;
    final adapter = FakeAdapter((request) {
      if (request.method == 'PUT') done = true;
      return switch (request.path) {
        '/api/roadmaps/1' => ok({
          'alanId': 1,
          'alan': 'Backend Geliştirme',
          'ilerlemeYuzdesi': done ? 100 : 0,
          'tamamlananKonu': done ? 1 : 0,
          'toplamKonu': 1,
          'konular': [
            {'konuId': 5, 'baslik': 'Git ve GitHub', 'tamamlandi': done},
          ],
        }),
        '/api/progress' => ok({'tamamlananKonu': done ? 1 : 0}),
        '/api/topics/5/learning-cycle' => ok({
          'konu': {'aciklama': 'Sürüm denetimi'},
          'alistirmalar': <Object>[],
          'kaynaklar': <Object>[],
          'projeler': <Object>[],
          'mulakatSorulari': <Object>[],
        }),
        _ => ok({...userJson, 'aktifAlanId': 1}),
      };
    });
    await pumpApp(tester, storage: MemoryTokenStorage('t1'), adapter: adapter);

    await tester.tap(find.text('Kaldığın Yerden Devam Et'));
    await tester.pumpAndSettle();
    expect(find.byType(TopicScreen), findsOneWidget);
    expect(find.text('Sıradaki'), findsOneWidget);

    await tester.tap(find.text('Tamamlandı Olarak İşaretle'));
    await tester.pumpAndSettle();
    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/api/progress/topics/5');
    expect(put.data, {'tamamlandi': true});
    // Tek konu bittiği için tebrik penceresi açılır.
    expect(find.text('Tebrikler!'), findsOneWidget);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Tamamlandı ✓'), findsOneWidget);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.byType(RoadmapDetailScreen), findsOneWidget);
    expect(find.text('%100 Tamamlandı'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('tab-2')));
    await tester.pumpAndSettle();
    expect(find.text('Yol Haritalarım'), findsOneWidget);
    expect(find.text('Tümü (1)'), findsOneWidget);
  });

  testWidgets('yeni kullanıcı yol seçer, devam kartı görünür', (tester) async {
    var selected = false;
    final home = FakeHomeRepository()
      ..onDashboard = (() async =>
          selected ? activeDashboard : const Dashboard());
    final adapter = FakeAdapter((request) {
      if (request.path == '/api/terms') return ok(const <Object>[]);
      if (request.method == 'PUT') selected = true;
      return ok({
        ...userJson,
        'egitimAsamasi': 'MEZUN',
        'aktifAlanId': selected ? 1 : null,
        'bildigiDiller': ['Java'],
        'oncekiKonular': ['Git'],
      });
    });
    await pumpApp(
      tester,
      storage: MemoryTokenStorage('t1'),
      adapter: adapter,
      home: home,
    );

    await tester.tap(find.text('Bir yol haritası seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backend Geliştirme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bu Yolu Seç'));
    await tester.pumpAndSettle();
    for (final choice in ['Başlangıç', 'İş bulmak', '10 saat']) {
      await tester.tap(find.widgetWithText(RawChip, choice));
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    final put = adapter.requests.singleWhere((r) => r.method == 'PUT');
    expect(put.path, '/api/users/me/preferences');
    expect(put.data, {
      'seviye': 'Başlangıç',
      'egitimAsamasi': 'MEZUN',
      'hedef': 'İş bulmak',
      'aktifAlanId': 1,
      'haftalikDakika': 600,
      'bildigiDiller': ['Java'],
      'oncekiKonular': ['Git'],
    });
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ContinueLearningCard), findsOneWidget);
    expect(find.text('Bir yol haritası seç'), findsNothing);
  });

  testWidgets('ilk açılışta karşılama gösterilir, Başla girişe götürür', (
    tester,
  ) async {
    await pumpApp(
      tester,
      storage: MemoryTokenStorage(),
      adapter: FakeAdapter((_) => null),
      onboardingSeen: false,
    );
    expect(find.text('Yolunu keşfet'), findsOneWidget);
    await tester.tap(find.text('İleri'));
    await tester.pumpAndSettle();
    expect(find.text('İlerlemeni takip et'), findsOneWidget);
    await tester.tap(find.text('İleri'));
    await tester.pumpAndSettle();
    expect(find.text('AI koçuna sor'), findsOneWidget);
    await tester.tap(find.text('Başla'));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar hoş geldin'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('onboarding_seen'), isTrue);
  });

  testWidgets('geçerli token doğrudan ana iskelete götürür', (tester) async {
    await pumpApp(
      tester,
      storage: MemoryTokenStorage('t1'),
      adapter: FakeAdapter((_) => ok(userJson)),
      onboardingSeen: false,
    );
    expect(find.byType(HomeScreen), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      expect(find.byKey(ValueKey('tab-$i')), findsOneWidget);
    }
  });

  testWidgets('sekmeler, profil ve çıkış çalışır', (tester) async {
    final storage = MemoryTokenStorage('t1');
    await pumpApp(
      tester,
      storage: storage,
      adapter: FakeAdapter((_) => ok(userJson)),
    );
    await tester.tap(find.byKey(const ValueKey('tab-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('user-card')));
    await tester.pumpAndSettle();
    expect(find.text('ada@example.com'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-4')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Çıkış Yap'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış Yap'));
    await tester.pumpAndSettle();
    // Çıkış onay ister.
    await tester.tap(find.widgetWithText(TextButton, 'Çıkış Yap'));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar hoş geldin'), findsOneWidget);
    expect(storage.token, isNull);
  });

  testWidgets('giriş formu doğrular, hatayı gösterir, sonra girer', (
    tester,
  ) async {
    final storage = MemoryTokenStorage();
    final adapter = FakeAdapter(
      (_) => failure(401, 'E-posta veya şifre hatalı.'),
    );
    await pumpApp(tester, storage: storage, adapter: adapter);

    await tester.tap(find.text('Giriş Yap'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta adresini yaz.'), findsOneWidget);
    expect(find.text('Şifreni yaz.'), findsOneWidget);
    expect(adapter.requests, isEmpty);

    await tester.enterText(field('E-posta'), 'ada@example.com');
    await tester.enterText(field('Şifre'), 'yanlis-sifre');
    await tester.tap(find.text('Giriş Yap'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);

    adapter.handler = (_) => session('abc');
    await tester.tap(find.text('Giriş Yap'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(storage.token, 'abc');
  });

  testWidgets('kayıt ekranından hesap açılır', (tester) async {
    final storage = MemoryTokenStorage();
    await pumpApp(
      tester,
      storage: storage,
      adapter: FakeAdapter((_) => session('yeni', 201)),
    );
    await tester.tap(find.text('Hesabın yok mu? Kayıt ol'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Ad'), 'Ada');
    await tester.enterText(field('E-posta'), 'ada@example.com');
    await tester.enterText(field('Şifre'), 'guclu-sifre-123');
    await tester.tap(find.text('Kayıt Ol'));
    await tester.pumpAndSettle();
    expect(storage.token, 'yeni');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('geniş ekranda içerik en fazla 720 piksel ve ortada', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      storage: MemoryTokenStorage('t1'),
      adapter: FakeAdapter((_) => ok(userJson)),
    );
    // 720 genişlik, iki yanda 16'şar sayfa boşluğu.
    final search = find.byType(HomeSearchBar);
    expect(tester.getSize(search).width, 688);
    expect(tester.getCenter(search).dx, 800);
  });
}
