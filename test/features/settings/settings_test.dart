import 'dart:io';

import 'package:codeatlas_mobile/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/learning_app.dart';

ThemeMode? themeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp());

  test('sürüm pubspec ile aynıdır', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $appVersion+'),
    );
  });

  testWidgets('tema seçilir ve saklanır', (tester) async {
    await app.pump(tester, path: '/settings');
    expect(themeMode(tester), ThemeMode.system);
    expect(chipSelected(tester, 'Sistem'), isTrue);

    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Koyu'));
    expect(themeMode(tester), ThemeMode.dark);
    expect(app.shared.getString('theme_mode'), 'dark');
    expect(
      Theme.of(tester.element(find.text('Hakkında'))).brightness,
      Brightness.dark,
    );

    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Açık'));
    expect(app.shared.getString('theme_mode'), 'light');
  });

  testWidgets('saklı tema açılışta uygulanır', (tester) async {
    app.stored['theme_mode'] = 'dark';
    await app.pump(tester, path: '/settings');
    expect(themeMode(tester), ThemeMode.dark);
    expect(chipSelected(tester, 'Koyu'), isTrue);
  });

  testWidgets('hakkında bilgisi; parola ve hesap silme yok', (tester) async {
    await app.pump(tester, path: '/settings');
    for (final text in [
      'CodeAtlas',
      'Sürüm $appVersion',
      'Backend: Aleyna',
      'Arayüz: Fatma',
      'Test/QA ve AI: Dilara',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.textContaining('Parola'), findsNothing);
    expect(find.textContaining('Şifre'), findsNothing);
    expect(find.textContaining('Hesabı'), findsNothing);
  });

  testWidgets('karşılama ekranları tekrar izlenip kapatılır', (tester) async {
    await app.pump(tester, path: '/settings', size: const Size(420, 800));
    await tapAndSettle(
      tester,
      find.text('Karşılama ekranlarını tekrar göster'),
    );
    expect(find.text('Yolunu keşfet'), findsOneWidget);
    await tapAndSettle(tester, find.text('İleri'));
    await tapAndSettle(tester, find.text('İleri'));
    expect(find.text('Başla'), findsNothing);
    await tapAndSettle(tester, find.text('Kapat'));
    expect(find.text('Hakkında'), findsOneWidget);

    await tapAndSettle(
      tester,
      find.text('Karşılama ekranlarını tekrar göster'),
    );
    await tapAndSettle(tester, find.byType(CloseButton));
    expect(find.text('Hakkında'), findsOneWidget);
  });

  testWidgets('çıkış onay ister', (tester) async {
    await app.pump(tester, path: '/settings');
    await tapAndSettle(tester, find.text('Çıkış Yap'));
    expect(find.text('Çıkış yapılsın mı?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Vazgeç'));
    expect(find.text('Hakkında'), findsOneWidget);

    await tapAndSettle(tester, find.text('Çıkış Yap'));
    await tapAndSettle(
      tester,
      find.widgetWithText(TextButton, 'Çıkış Yap').last,
    );
    expect(find.text('Tekrar hoş geldin'), findsOneWidget);
  });
}
