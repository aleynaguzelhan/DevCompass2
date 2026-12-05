import 'dart:async';

import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/ai/data/ai_context.dart';
import 'package:codeatlas_mobile/features/ai/data/prompt_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_home_repository.dart';
import '../../support/learning_app.dart';

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp()..selectRoadmap());

  Future<ProviderContainer> start(WidgetTester tester, {String? path}) async {
    await app.pump(tester, path: path);
    return ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
  }

  /// Önbellekten bağımsız olarak dashboard'un kaç kez istendiğini sayar.
  Future<int> fetches(ProviderContainer container) async {
    final before = app.home.dashboardCalls;
    await container.read(coachContextLoaderProvider)();
    return app.home.dashboardCalls - before;
  }

  testWidgets('60 saniye boyunca yeniden çekilmez', (tester) async {
    final container = await start(tester);
    expect(await fetches(container), 1);
    app.now = app.now.add(const Duration(seconds: 59));
    expect(await fetches(container), 0);
    app.now = app.now.add(const Duration(seconds: 1));
    expect(await fetches(container), 1);
  });

  testWidgets('hata saklanmaz', (tester) async {
    final container = await start(tester);
    app.home.onDashboard = () async => throw const ApiException('Hata');
    await expectLater(fetches(container), throwsA(isA<ApiException>()));
    app.home.onDashboard = () async => activeDashboard;
    expect(await fetches(container), 1);
  });

  testWidgets('konu tamamlanınca önbellek temizlenir', (tester) async {
    final container = await start(tester, path: '/roadmap/1/topic/103');
    await fetches(container);
    expect(await fetches(container), 0);

    await tapAndSettle(tester, find.text('Tamamlandı Olarak İşaretle'));
    expect(app.roadmap.saved, hasLength(1));
    expect(await fetches(container), 1);
  });

  testWidgets('tercih kaydedilince sonraki istek yeni değeri taşır', (
    tester,
  ) async {
    final container = await start(tester, path: '/preferences');
    expect((await container.read(coachContextLoaderProvider)()).goal, 'Staj');

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Staj'),
      'İlk iş',
    );
    await tapAndSettle(tester, find.text('Kaydet'));
    final CoachContext context = await container.read(
      coachContextLoaderProvider,
    )();
    expect(context.goal, 'İlk iş');
  });

  testWidgets('"Koç yazıyor…" bağlam beklenirken de görünür', (tester) async {
    await app.pump(tester, size: const Size(420, 900));
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-3')));
    final waiting = Completer<Never>();
    app.home.onDashboard = () => waiting.future;
    await tester.enterText(find.byKey(const ValueKey('chat-input')), 'soru');
    await tester.pump();
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pump();
    expect(find.text('Koç yazıyor…'), findsOneWidget);
    expect(app.ai.requests, isEmpty);
  });

  testWidgets('AI sayfasında gösterge ilk karede görünür', (tester) async {
    await app.pump(tester, path: '/roadmap/1/topic/102');
    final waiting = Completer<Never>();
    app.home.onDashboard = () => waiting.future;
    await tester.tap(find.text(AiTask.explainTopic.label));
    await tester.pump();
    expect(find.text('Koç yazıyor…'), findsOneWidget);
  });
}
