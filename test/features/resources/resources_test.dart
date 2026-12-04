import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/network/link_opener.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/learning_app.dart';

const _resources = [
  LearningResource(
    id: 1,
    title: 'PyTorch Rehberi',
    url: 'https://pytorch.org',
    technology: 'Python',
    area: 'AI/ML',
    level: 'İleri',
  ),
  LearningResource(
    id: 2,
    title: 'Spring Rehberi',
    url: 'https://spring.io',
    technology: 'Spring Boot',
    area: 'Backend',
    level: 'Orta',
  ),
  LearningResource(
    id: 3,
    title: 'Git Kitabı',
    url: 'https://git-scm.com',
    technology: 'Git',
    area: 'Genel',
    level: 'Başlangıç',
  ),
];

void main() {
  late LearningApp app;
  setUp(() {
    app = LearningApp();
    app.home.onResources = () async => _resources;
    app.preferences.current = const UserPreferences(activeAreaId: 1);
  });

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  test('yalnızca web adresleri açılır', () {
    expect(webUri('https://a.com'), isNotNull);
    expect(webUri('http://a.com'), isNotNull);
    for (final url in ['file:///c:/x', 'javascript:alert(1)', 'mailto:a@b']) {
      expect(webUri(url), isNull, reason: url);
    }
  });

  testWidgets('seçili alana uyanlar üstte', (tester) async {
    await app.pump(tester, path: '/resources');
    expect(find.text('Alanına uygun: Backend Geliştirme'), findsOneWidget);
    expect(
      top(tester, 'Spring Rehberi'),
      lessThan(top(tester, 'Diğer kaynaklar')),
    );
    for (final other in ['PyTorch Rehberi', 'Git Kitabı']) {
      expect(
        top(tester, other),
        greaterThan(top(tester, 'Diğer kaynaklar')),
        reason: other,
      );
    }
    expect(find.text('Spring Boot'), findsOneWidget);
    // Backend'de tür alanı yok; tür filtresi gösterilmez.
    expect(find.text('Tür'), findsNothing);
  });

  testWidgets('alan seçilmemişse tek liste', (tester) async {
    app.preferences.current = const UserPreferences();
    await app.pump(tester, path: '/resources');
    expect(find.textContaining('Alanına uygun'), findsNothing);
    expect(find.text('Diğer kaynaklar'), findsNothing);
    expect(
      top(tester, 'PyTorch Rehberi'),
      lessThan(top(tester, 'Spring Rehberi')),
    );
  });

  testWidgets('alan ve seviye filtreleri', (tester) async {
    await app.pump(tester, path: '/resources');
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'AI/ML'));
    expect(find.text('PyTorch Rehberi'), findsOneWidget);
    expect(find.text('Spring Rehberi'), findsNothing);

    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Orta'));
    expect(find.text('Bu filtrelere uyan kaynak yok.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Tüm alanlar'));
    expect(find.text('Spring Rehberi'), findsOneWidget);
    expect(find.text('Git Kitabı'), findsNothing);
  });

  testWidgets('dokununca tarayıcıda açılır, açılamazsa uyarır', (tester) async {
    await app.pump(tester, path: '/resources');
    await tapAndSettle(tester, find.text('Git Kitabı'));
    expect(app.openedLinks, ['https://git-scm.com']);
    expect(find.text('Bağlantı açılamadı.'), findsNothing);

    app.linkOpens = false;
    await tapAndSettle(tester, find.text('Spring Rehberi'));
    expect(find.text('Bağlantı açılamadı.'), findsOneWidget);
  });

  testWidgets('hata ve boş durum; dar ekran', (tester) async {
    app.home.onResources = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/resources', size: const Size(320, 640));
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);

    app.home.onResources = () async => [];
    await tapAndSettle(tester, find.text('Tekrar Dene'));
    expect(find.text('Henüz kaynak eklenmemiş.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
