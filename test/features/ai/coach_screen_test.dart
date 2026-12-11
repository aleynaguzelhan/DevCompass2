import 'dart:async';

import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/ai/data/ai_coach_repository.dart';
import 'package:codeatlas_mobile/features/ai/data/ai_context.dart';
import 'package:codeatlas_mobile/features/ai/data/chat_store.dart';
import 'package:codeatlas_mobile/features/ai/data/prompt_builder.dart';
import 'package:codeatlas_mobile/features/ai/presentation/chat_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/learning_app.dart';

final _input = find.byKey(const ValueKey('chat-input'));
final _userBubble = find.byKey(const ValueKey('user-bubble'));
final _coachBubble = find.byKey(const ValueKey('coach-bubble'));

/// Test kullanıcısının geçmiş anahtarı.
final _key = ChatStore.keyFor('${userJson['id']}');

Future<void> openCoach(WidgetTester tester, LearningApp app) async {
  await app.pump(tester, size: const Size(420, 900));
  await tapAndSettle(tester, find.byKey(const ValueKey('tab-3')));
}

Future<void> write(WidgetTester tester, String text) async {
  await tester.enterText(_input, text);
  await tester.pump();
}

Future<void> sendButton(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Gönder'));
  await tester.pumpAndSettle();
}

bool canSend(WidgetTester tester) =>
    tester
        .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send))
        .onPressed !=
    null;

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp()..selectRoadmap());

  test('depo: uçlar, gövdeler ve 503 ayrımı', () async {
    var status = 200;
    var message = '';
    final adapter = FakeAdapter(
      (_) => status == 200
          ? ok({'yanit': ' Merhaba ', 'model': 'm'})
          : failure(status, message),
    );
    final repository = AiCoachRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    const ask = CoachRequest(question: 's', area: 'a', level: 'l');
    expect(await repository.ask(ask), 'Merhaba');
    await repository.studyPlan(
      const StudyPlanRequest(
        area: 'a',
        level: 'l',
        goal: 'h',
        weeklyMinutes: 60,
      ),
    );
    expect(adapter.requests[0].path, '/api/ai/coach');
    expect(adapter.requests[0].data, {'soru': 's', 'alan': 'a', 'seviye': 'l'});
    expect(adapter.requests[1].path, '/api/ai/study-plan');

    status = 503;
    for (final (text, expected) in [
      ('AI koçu henüz yapılandırılmadı. AI_API_KEY ...', true),
      ('AI sağlayıcısından yanıt alınamadı.', false),
    ]) {
      message = text;
      await expectLater(
        repository.ask(ask),
        throwsA(
          isA<ApiException>().having(isNotConfigured, 'ayar yok', expected),
        ),
      );
    }
  });

  testWidgets('karşılama ve öneri çipleri; çip gönderilir', (tester) async {
    await openCoach(tester, app);
    expect(find.text('Merhaba, Ada!'), findsOneWidget);
    for (final suggestion in coachSuggestions) {
      expect(find.widgetWithText(ActionChip, suggestion), findsOneWidget);
    }
    await tapAndSettle(tester, find.text('Bana bir pratik görev ver'));
    expect(_userBubble, findsOneWidget);
    expect(_coachBubble, findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);

    final request = app.ai.requests.single;
    expect(request.level, 'Orta');
    expect(request.area, 'Backend Geliştirme');
    expect(request.question, contains('- Hedef: Staj'));
    expect(request.question, contains('- Sıradaki konu: HTTP ve REST API'));
    expect(request.question, endsWith('Bana bir pratik görev ver'));
  });

  testWidgets('boş mesaj gönderilemez; beklerken tekrar gönderilemez', (
    tester,
  ) async {
    await openCoach(tester, app);
    expect(canSend(tester), isFalse);
    await write(tester, '   ');
    expect(canSend(tester), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(app.ai.requests, isEmpty);

    app.ai.pending = Completer<String>();
    await write(tester, 'ilk');
    await sendButton(tester);
    expect(find.text('Koç yazıyor…'), findsOneWidget);
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);

    await write(tester, 'ikinci');
    expect(canSend(tester), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(app.ai.requests, hasLength(1));
    // Gönderilemeyen metin silinmez.
    expect(find.text('ikinci'), findsOneWidget);

    app.ai.pending!.complete('tamam');
    await tester.pumpAndSettle();
    expect(find.text('Koç yazıyor…'), findsNothing);
    expect(canSend(tester), isTrue);
  });

  testWidgets('Enter gönderir; sonraki istekte geçmiş eklenir', (tester) async {
    await openCoach(tester, app);
    await write(tester, 'REST nedir?');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(app.ai.requests, hasLength(1));
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);

    // Shift+Enter göndermez.
    await write(tester, 'devam');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(app.ai.requests, hasLength(1));

    await sendButton(tester);
    final question = app.ai.requests.last.question;
    expect(question, contains('Öğrenci: REST nedir?'));
    expect(question, contains('Koç: Önce **mantığı** düşünelim.'));
  });

  testWidgets('yapılandırılmamış AI kartı ve tekrar deneme', (tester) async {
    app.ai.failure = const ApiException(
      'AI koçu henüz yapılandırılmadı.',
      statusCode: 503,
    );
    await openCoach(tester, app);
    await write(tester, 'soru');
    await sendButton(tester);
    expect(find.text('AI koçu henüz yapılandırılmadı'), findsOneWidget);
    expect(_coachBubble, findsNothing);

    app.ai.failure = null;
    await tapAndSettle(tester, find.text('Tekrar dene'));
    expect(_coachBubble, findsOneWidget);
    expect(_userBubble, findsOneWidget);
    expect(app.ai.requests, hasLength(2));
    // Tekrar denemede soru geçmişe ikinci kez yazılmaz.
    expect(app.ai.requests.last.question, isNot(contains('[Önceki konuşma]')));
  });

  testWidgets('zaman aşımı ve bağlam hatasında Tekrar dene', (tester) async {
    app.ai.failure = const ApiException(
      'Sunucu zamanında yanıt vermedi. Lütfen tekrar dene.',
    );
    await openCoach(tester, app);
    await write(tester, 'soru');
    await sendButton(tester);
    expect(find.text('Yanıt alınamadı'), findsOneWidget);
    expect(find.textContaining('zamanında yanıt vermedi'), findsOneWidget);

    app.ai.failure = null;
    app.home.onDashboard = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    // Saklanan bağlamın süresi dolsun.
    app.now = app.now.add(coachContextLifetime);
    await tapAndSettle(tester, find.text('Tekrar dene'));
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);
    // Bağlam alınamadan modele istek gitmez.
    expect(app.ai.requests, hasLength(1));
  });

  testWidgets('çalışma planı çipi plan ucunu kullanır', (tester) async {
    await openCoach(tester, app);
    await tapAndSettle(tester, find.text(studyPlanSuggestion));
    expect(app.ai.requests, isEmpty);
    final plan = app.ai.plans.single;
    expect(plan.goal, 'Staj');
    expect(plan.weeklyMinutes, 300);
    expect(_coachBubble, findsOneWidget);
  });

  testWidgets('hedef yoksa plan için tercih istenir', (tester) async {
    app = LearningApp();
    await openCoach(tester, app);
    await tapAndSettle(tester, find.text(studyPlanSuggestion));
    expect(app.ai.plans, isEmpty);
    expect(find.text('Eksik bilgi'), findsOneWidget);
    expect(find.text('Tercihleri Düzenle'), findsOneWidget);
    await tapAndSettle(tester, find.text('Yol haritası seç'));
    expect(find.text('Kariyer Yolları'), findsOneWidget);
  });

  testWidgets('geçmiş saklanır, yeni sohbet, açma ve silme', (tester) async {
    await openCoach(tester, app);
    await write(tester, 'birinci sohbet');
    await sendButton(tester);
    await tapAndSettle(tester, find.byTooltip('Yeni sohbet'));
    expect(find.byType(ActionChip), findsWidgets);
    await write(tester, 'ikinci sohbet');
    await sendButton(tester);
    // Yeni sohbete eskisinin geçmişi eklenmez.
    expect(app.ai.requests.last.question, isNot(contains('birinci sohbet')));
    expect(app.shared.getString(_key), contains('birinci sohbet'));

    await tapAndSettle(tester, find.byTooltip('Geçmiş sohbetler'));
    await tapAndSettle(tester, find.text('birinci sohbet'));
    expect(
      find.descendant(of: _userBubble, matching: find.text('birinci sohbet')),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.byTooltip('Geçmiş sohbetler'));
    await tapAndSettle(tester, find.byTooltip('Sohbeti sil').first);
    await tapAndSettle(tester, find.text('Vazgeç'));
    expect(find.byTooltip('Sohbeti sil'), findsNWidgets(2));
    await tapAndSettle(tester, find.byTooltip('Sohbeti sil').first);
    await tapAndSettle(tester, find.text('Sil'));
    expect(find.byTooltip('Sohbeti sil'), findsOneWidget);
    expect(app.shared.getString(_key), isNot(contains('ikinci sohbet')));
  });

  testWidgets('saklı geçmiş açılışta yalnız sahibine yüklenir', (tester) async {
    const stored =
        '[{"id":"1","title":"eski","updatedAt":"2026-12-01T10:00:00",'
        '"messages":[{"text":"eski soru","fromUser":true}]}]';
    app.stored[_key] = stored;
    app.stored[ChatStore.keyFor('baskasi')] = stored.replaceAll(
      'eski',
      'gizli',
    );
    await openCoach(tester, app);
    expect(find.text('eski soru'), findsOneWidget);
    expect(find.textContaining('gizli'), findsNothing);
    // Yanıtsız kalan soru yeniden gönderilebilir.
    await tapAndSettle(tester, find.text('Tekrar dene'));
    expect(_coachBubble, findsOneWidget);
  });

  testWidgets('bozuk kayıt boş geçmiş sayılır', (tester) async {
    app.stored[_key] = '{bozuk';
    await openCoach(tester, app);
    expect(find.text('Merhaba, Ada!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('beklerken silinen sohbete yanıt yazılmaz', (tester) async {
    await openCoach(tester, app);
    app.ai.pending = Completer<String>();
    await write(tester, 'silinecek');
    await sendButton(tester);
    await tapAndSettle(tester, find.byTooltip('Geçmiş sohbetler'));
    await tapAndSettle(tester, find.byTooltip('Sohbeti sil'));
    await tapAndSettle(tester, find.text('Sil'));
    app.ai.pending!.complete('geç yanıt');
    await tester.pumpAndSettle();
    expect(find.text('Henüz sohbetin yok.'), findsOneWidget);
    expect(app.shared.getString(_key), '[]');
  });

  testWidgets('yanıttaki adres uyarılı gösterilir; dar ve koyu ekran', (
    tester,
  ) async {
    app.stored['theme_mode'] = 'dark';
    app.ai.answer =
        '## Plan\n\n1. Oku: https://example.com/cok/uzun/bir/adres/daha\n\n'
        '```java\nSystem.out.println("uzun uzun uzun uzun bir satır");\n```';
    await app.pump(tester, size: const Size(320, 640));
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-3')));
    await tapAndSettle(tester, find.text('Mülakata hazırlan'));
    expect(find.textContaining('doğrulanmamış bağlantı'), findsOneWidget);
    await tester.tap(find.textContaining('doğrulanmamış bağlantı'));
    await tester.pumpAndSettle();
    expect(app.openedLinks, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
