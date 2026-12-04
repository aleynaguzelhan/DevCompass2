import 'package:codeatlas_mobile/app.dart';
import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/token_storage.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/home/presentation/home_screen.dart';
import 'package:codeatlas_mobile/features/home/presentation/widgets/home_search_bar.dart';
import 'package:codeatlas_mobile/features/onboarding/data/onboarding_repository.dart';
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
        homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
      ],
      child: const CodeAtlasApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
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
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('ada@example.com'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış Yap'));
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
