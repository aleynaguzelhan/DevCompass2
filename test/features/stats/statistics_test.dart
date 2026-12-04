import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/widgets/progress_bar.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/topic_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_roadmap_repository.dart';
import '../../support/learning_app.dart';

Finder inRow(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

double barValue(WidgetTester tester, String key) => tester
    .widget<ProgressBar>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(ProgressBar),
      ),
    )
    .value;

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp()..selectRoadmap(total: 10, done: 3));

  testWidgets('halka, seviyeler, eksik konular, alanlar ve modüller', (
    tester,
  ) async {
    await app.pump(tester, path: '/statistics');

    expect(find.text('%30'), findsOneWidget);
    expect(find.text('3 / 10 konu'), findsOneWidget);
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      closeTo(0.3, 0.001),
    );

    expect(inRow('level-Başlangıç', '3 / 5'), findsOneWidget);
    expect(inRow('level-Orta', '0 / 5'), findsOneWidget);
    expect(find.byKey(const ValueKey('level-İleri')), findsNothing);

    // Sıradaki beş tamamlanmamış konu: 4-8.
    for (var i = 4; i <= 8; i++) {
      expect(find.byKey(ValueKey('missing-${100 + i}')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('missing-103')), findsNothing);
    expect(find.byKey(const ValueKey('missing-109')), findsNothing);

    expect(inRow('area-1', '%30 · 3 / 10 konu'), findsOneWidget);
    expect(inRow('module-Git dersleri', '1 / 2 ders'), findsOneWidget);
    expect(inRow('module-Mülakat cevapları', '0 / 2 soru'), findsOneWidget);
    expect(inRow('module-Alıştırmalar', '0 / 1 alıştırma'), findsOneWidget);
    expect(inRow('module-Projeler', '0 / 0 tamamlandı'), findsOneWidget);
    expect(barValue(tester, 'module-Git dersleri'), 0.5);
    expect(barValue(tester, 'module-Projeler'), 0);
    // Zaman serisi verisi yoktur.
    expect(find.textContaining('Haftalık'), findsNothing);

    await tapAndSettle(tester, find.byKey(const ValueKey('missing-104')));
    expect(find.byType(TopicScreen), findsOneWidget);
  });

  testWidgets('ilerleme kaydı olmayan alan listelenmez', (tester) async {
    app.selectRoadmap(done: 0);
    await app.pump(tester, path: '/statistics');
    expect(find.text('Henüz tamamladığın konu yok.'), findsOneWidget);
    expect(find.byKey(const ValueKey('area-1')), findsNothing);
  });

  testWidgets('tamamlanan yol haritasında eksik konu yok', (tester) async {
    app.selectRoadmap(total: 4, done: 4);
    await app.pump(tester, path: '/statistics');
    expect(
      find.text('Bu yol haritasındaki tüm konuları tamamladın.'),
      findsOneWidget,
    );
  });

  testWidgets('yol haritası seçilmemişse Keşfet önerilir', (tester) async {
    app = LearningApp();
    await app.pump(tester, path: '/statistics');
    expect(find.text('Henüz bir yol haritası seçmedin.'), findsOneWidget);
    expect(find.text('Diğer modüller'), findsOneWidget);
    await tapAndSettle(tester, find.text('Keşfet\'e Git'));
    expect(find.text('Kariyer Yolları'), findsOneWidget);
  });

  testWidgets('hata ve tekrar deneme', (tester) async {
    app.roadmap.onRoadmap = (_) async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    app.git.loadFailure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/statistics');
    expect(find.text('Sunucuya ulaşılamıyor.'), findsWidgets);
    expect(inRow('module-Git dersleri', '—'), findsOneWidget);

    app.git.loadFailure = null;
    await tapAndSettle(
      tester,
      find.text('Bazı sayılar alınamadı. Tekrar Dene'),
    );
    expect(inRow('module-Git dersleri', '1 / 2 ders'), findsOneWidget);

    app.roadmap.onRoadmap = (_) async =>
        sampleRoadmap(1, 'Backend Geliştirme', done: 1);
    await tapAndSettle(tester, find.text('Tekrar Dene').first);
    expect(find.text('%25'), findsOneWidget);
  });

  testWidgets('Yol Haritalarım başlığından açılır', (tester) async {
    await app.pump(tester, size: const Size(320, 640));
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-2')));
    await tapAndSettle(tester, find.text('İstatistikler'));
    expect(find.text('Genel ilerleme'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
