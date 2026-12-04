import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/learning_app.dart';

void main() {
  testWidgets('Daha Fazla menüsü sayfaları açar ve geri döner', (tester) async {
    final app = LearningApp()..selectRoadmap();
    await app.pump(tester);
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-4')));

    for (final (menu, title) in [
      ('Algoritmalar', 'Algoritmalar ve Veri Yapıları'),
      ('Sözlük', 'Yazılım Sözlüğü'),
      ('Kaynaklar', 'Eğitim Kaynakları'),
      ('Projeler', 'Proje Önerileri'),
      ('Mülakat', 'Mülakat Soruları'),
    ]) {
      await tapAndSettle(tester, find.text(menu));
      expect(find.text(title), findsOneWidget, reason: menu);
      await tapAndSettle(tester, find.byTooltip('Geri'));
      expect(find.text('Daha Fazla'), findsOneWidget);
    }
    // Menü kartı ve sayfa başlığı aynı metin.
    await tapAndSettle(tester, find.text('Git ve GitHub'));
    expect(find.text('1 / 2 ders'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Geri'));
    expect(find.byKey(const ValueKey('user-card')), findsOneWidget);

    for (final (menu, title) in [
      ('İstatistikler', 'Genel ilerleme'),
      ('Ayarlar', 'Hakkında'),
    ]) {
      await tapAndSettle(tester, find.text(menu));
      expect(find.text(title), findsOneWidget, reason: menu);
      await tapAndSettle(tester, find.byTooltip('Geri'));
    }
  });

  testWidgets('ana sayfadaki dil kartı Algoritmalar’ı o dille açar', (
    tester,
  ) async {
    final app = LearningApp();
    app.algorithms.onLanguages = () async => ['C++', 'Java'];
    await app.pump(tester);

    await tapAndSettle(tester, find.text('Java'));
    expect(find.text('Algoritmalar ve Veri Yapıları'), findsOneWidget);
    expect(chipSelected(tester, 'Java'), isTrue);
    expect(chipSelected(tester, 'C++'), isFalse);

    await tapAndSettle(tester, find.byTooltip('Geri'));
    expect(find.text('Bugün ne öğrenmek istiyorsun?'), findsOneWidget);
  });
}
