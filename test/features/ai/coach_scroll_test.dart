import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/learning_app.dart';

final _long = [for (var i = 1; i <= 60; i++) 'Satır $i.'].join('\n\n');

final _list = find.byType(ListView);
final _bubbles = find.byKey(const ValueKey('coach-bubble'));

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp()..selectRoadmap());

  Future<void> ask(WidgetTester tester, String question) async {
    await tester.enterText(find.byKey(const ValueKey('chat-input')), question);
    await tester.pump();
    // Gerçekteki gibi yanıt, soru ekrana çizildikten sonra gelir.
    final reply = app.ai.pending = Completer<String>();
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    reply.complete(app.ai.answer);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await app.pump(tester, size: const Size(420, 700));
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-3')));
  }

  double offset(WidgetTester tester) =>
      tester.widget<ListView>(_list).controller!.offset;

  /// Son yanıt balonunun üstü ile listenin üstü arasındaki mesafe.
  double gap(WidgetTester tester) =>
      tester.getTopLeft(_bubbles.last).dy - tester.getTopLeft(_list).dy;

  testWidgets('uzun yanıtın başı görünür', (tester) async {
    app.ai.answer = _long;
    await open(tester);
    await ask(tester, 'Anlat');
    expect(offset(tester), greaterThan(0));
    expect(gap(tester), moreOrLessEquals(0, epsilon: 1));
  });

  testWidgets('kısa yanıtta liste en altta kalır', (tester) async {
    app.ai.answer = 'Kısa.';
    await open(tester);
    for (var i = 0; i < 8; i++) {
      await ask(tester, 'soru $i');
    }
    expect(offset(tester), 0);
  });

  testWidgets('yukarı kaydırılmışken gelen uzun yanıtın da başı görünür', (
    tester,
  ) async {
    app.ai.answer = _long;
    await open(tester);
    await ask(tester, 'ilk');
    await tester.drag(_list, const Offset(0, 600));
    await tester.pumpAndSettle();

    await ask(tester, 'ikinci');
    expect(gap(tester), moreOrLessEquals(0, epsilon: 1));
  });
}
