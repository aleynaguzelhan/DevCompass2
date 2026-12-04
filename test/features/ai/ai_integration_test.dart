import 'dart:async';
import 'dart:convert';

import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/ai/data/ai_coach_repository.dart';
import 'package:codeatlas_mobile/features/ai/data/chat_store.dart';
import 'package:codeatlas_mobile/features/ai/data/prompt_builder.dart';
import 'package:codeatlas_mobile/features/explore/data/terms_repository.dart';
import 'package:codeatlas_mobile/features/projects/data/project_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_explore_repositories.dart';
import '../../support/fakes.dart';
import '../../support/learning_app.dart';

const _context = CoachContext(level: 'Orta', goal: 'Staj');

final _key = ChatStore.keyFor('${userJson['id']}');

String _chat(String text) => jsonEncode([
  {
    'id': '1',
    'title': text,
    'updatedAt': '2026-01-01T00:00:00.000',
    'messages': [
      {'text': text, 'fromUser': true},
      {'text': 'Yanıt.', 'fromUser': false},
    ],
  },
]);

/// Yarıda kalmış görünen uzun yanıt.
final _long = 'kelime ' * 300;

const _plan = '''
Plan:

1. **Modeli çıkar:** sınıfları belirle.
2. Uç noktaları yaz - GET ve POST.
   1. iç madde sayılmaz
```
3. kod içindeki sayılmaz
```
3) Testleri ekle.
''';

UserProject _myProject(String name, {List<ProjectStep> steps = const []}) =>
    UserProject(
      id: 1,
      name: name,
      area: 'Backend',
      level: 'Orta',
      status: ProjectStatus.planned,
      steps: steps,
    );

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp()..selectRoadmap());

  group('prompt_builder', () {
    test('düğme isteği kuralları, ekran bağlamını ve talimatı taşır', () {
      final request = buildTaskRequest(
        task: AiTask.explainTopic,
        context: _context,
        focus: const AiFocus(
          heading: 'Konu',
          subject: 'HashMap',
          area: 'Backend',
          fields: [('Konu seviyesi', 'İleri'), ('Açıklama', '  ')],
        ),
      );
      expect(request.question.indexOf('[Kurallar]'), 0);
      expect(request.question, contains('[Konu]\n- Ad: HashMap'));
      expect(request.question, contains('- Konu seviyesi: İleri'));
      expect(request.question, isNot(contains('- Açıklama:')));
      expect(request.question, endsWith(AiTask.explainTopic.instruction));
      expect(request.area, 'Backend');
      expect(request.level, 'Orta');
    });

    test('uzun bağlam ve yarım yanıt sınırı aşmaz; yanıtın sonu gider', () {
      final request = buildTaskRequest(
        task: AiTask.planProject,
        context: _context,
        focus: AiFocus(
          heading: 'Proje',
          subject: 'P',
          fields: [for (var i = 0; i < 8; i++) ('Alan $i', 'x' * 900)],
        ),
        unfinished: '${'a' * 3000}SON',
      );
      expect(request.question.length, lessThanOrEqualTo(maxQuestionLength));
      expect(request.question, contains('[Yarım kalan yanıtın sonu]'));
      expect(request.question, contains('SON'));
      expect(request.question, endsWith(continueInstruction));
    });

    test('prompt değerlendirmede yalnızca kullanıcının metni gider', () {
      final request = buildPromptReviewRequest(' ${'p' * 4000} ', _context);
      expect(request.prompt.length, maxPromptLength);
      expect(request.prompt, isNot(contains('[Kurallar]')));
      expect(request.toJson().keys, ['prompt', 'alan', 'seviye']);
    });

    test('yarım yanıt tahmini', () {
      expect(looksTruncated('Kısa yanıt'), isFalse);
      expect(looksTruncated('```dart\nvoid main() {'), isTrue);
      expect(looksTruncated(_long), isTrue);
      expect(looksTruncated('$_long bitti.'), isFalse);
    });

    test('plandan yalnızca üst düzey numaralı adımlar alınır', () {
      expect(planSteps(_plan), [
        'Modeli çıkar',
        'Uç noktaları yaz',
        'Testleri ekle',
      ]);
    });
  });

  test('depo: prompt değerlendirme ucu', () async {
    final adapter = FakeAdapter((_) => ok({'yanit': 'İyi', 'model': 'm'}));
    final repository = AiCoachRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    await repository.reviewPrompt(buildPromptReviewRequest('p', _context));
    expect(adapter.requests.single.path, '/api/ai/prompt-review');
  });

  group('konu detayı', () {
    Future<void> open(WidgetTester tester) =>
        app.pump(tester, path: '/roadmap/1/topic/102');

    testWidgets('dört düğme; yanıt alttan açılan sayfada', (tester) async {
      await open(tester);
      for (final task in [
        AiTask.explainTopic,
        AiTask.topicExercise,
        AiTask.topicQuiz,
        AiTask.topicExample,
      ]) {
        await tapAndSettle(tester, find.text(task.label));
        expect(find.byType(BottomSheet), findsOneWidget);
        final request = app.ai.requests.last;
        expect(request.question, contains('- Ad: Konu 2'));
        expect(request.question, contains('Konunun açıklaması.'));
        expect(request.question, contains('- Konu seviyesi: Başlangıç'));
        expect(request.question, endsWith(task.instruction));
        await tapAndSettle(tester, find.byTooltip('Kapat'));
      }
      expect(app.ai.requests, hasLength(4));
    });

    testWidgets('sohbette devam et: AI Koçu sekmesinde yeni sohbet', (
      tester,
    ) async {
      app.stored[_key] = _chat('Eski soru');
      await open(tester);
      await tapAndSettle(tester, find.text(AiTask.topicQuiz.label));
      await tapAndSettle(tester, find.text('Sohbette devam et'));

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byKey(const ValueKey('chat-input')), findsOneWidget);
      expect(find.text('Beni 3 soruyla test et: Konu 2'), findsOneWidget);
      expect(find.text('Eski soru'), findsNothing);
      expect(app.shared.getString(_key), contains('Eski soru'));
    });

    testWidgets('bekleme, hata ve tekrar deneme', (tester) async {
      app.ai.pending = Completer<String>();
      await open(tester);
      await tester.tap(find.text(AiTask.explainTopic.label));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Koç yazıyor…'), findsOneWidget);
      app.ai.pending!.completeError(
        const ApiException('AI koçu henüz yapılandırılmadı.', statusCode: 503),
      );
      await tester.pumpAndSettle();
      expect(find.text('AI koçu henüz yapılandırılmadı'), findsOneWidget);
      expect(find.text('Sohbette devam et'), findsNothing);

      app.ai.pending = null;
      await tapAndSettle(tester, find.text('Tekrar dene'));
      expect(find.text('Sohbette devam et'), findsOneWidget);
    });

    testWidgets('yarım yanıtta Devamını iste', (tester) async {
      app.ai.answer = _long;
      await open(tester);
      await tapAndSettle(tester, find.text(AiTask.explainTopic.label));
      app.ai.answer = 'Ve son.';
      await tapAndSettle(tester, find.text('Devamını iste'));
      expect(app.ai.requests.last.question, contains('[Yarım kalan yanıtın'));
      expect(app.ai.requests.last.question, contains('- Ad: Konu 2'));
      expect(find.text('Devamını iste'), findsNothing);
    });
  });

  testWidgets('sohbette de Devamını iste çalışır', (tester) async {
    app.ai.answer = _long;
    await app.pump(tester, size: const Size(420, 900));
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-3')));
    await tester.enterText(find.byKey(const ValueKey('chat-input')), 'Anlat');
    await tester.pump();
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();

    app.ai.answer = 'Tamam.';
    await tester.tap(find.text('Devamını iste'));
    await tester.pumpAndSettle();
    expect(app.ai.requests.last.question, contains('[Yarım kalan yanıtın'));
    expect(app.ai.requests.last.question, endsWith(continueInstruction));
    expect(find.text('Devamını iste'), findsOneWidget); // kullanıcı balonu
    expect(find.byType(TextButton), findsNothing);
  });

  group('proje planı', () {
    testWidgets('Projelerim detayından adımlar eklenir; yinelenmez', (
      tester,
    ) async {
      app.projects.projects = [
        _myProject(
          'Blog',
          steps: const [ProjectStep(id: 1, title: 'Modeli çıkar', order: 4)],
        ),
      ];
      app.ai.answer = _plan;
      await app.pump(tester, path: '/my-projects/1');
      await tapAndSettle(tester, find.text(AiTask.planProject.label));
      expect(app.ai.requests.single.question, contains('- Ad: Blog'));
      expect(
        app.ai.requests.single.question,
        contains('- Mevcut adımlar: Modeli çıkar'),
      );

      await tapAndSettle(tester, find.text('Adımları projeye ekle'));
      expect(app.projects.calls, [
        'step 1 Uç noktaları yaz 5',
        'step 1 Testleri ekle 6',
      ]);
      expect(find.text('2 adım eklendi.'), findsOneWidget);
      expect(find.text('Adımlar projede ✓'), findsOneWidget);
    });

    testWidgets('konudaki öneri Projelerim\'de değilse eklenemez', (
      tester,
    ) async {
      app.ai.answer = _plan;
      await app.pump(tester, path: '/roadmap/1/topic/102');
      await tapAndSettle(tester, find.text(AiTask.planProject.label));
      expect(app.ai.requests.single.question, contains('Görev takip API'));
      expect(find.textContaining('önce Projelerim'), findsOneWidget);
      expect(find.text('Adımları projeye ekle'), findsNothing);
    });

    testWidgets('konudaki öneri Projelerim\'deyse eklenir', (tester) async {
      app.projects.projects = [_myProject('Görev takip API')];
      app.ai.answer = _plan;
      await app.pump(tester, path: '/roadmap/1/topic/102');
      await tapAndSettle(tester, find.text(AiTask.planProject.label));
      await tapAndSettle(tester, find.text('Adımları projeye ekle'));
      expect(app.projects.calls, hasLength(3));
    });

    testWidgets('ekleme hatası bildirilir', (tester) async {
      app.projects.projects = [_myProject('Blog')];
      app.projects.failure = const ApiException('Sunucu hatası.');
      app.ai.answer = _plan;
      await app.pump(tester, path: '/my-projects/1');
      await tapAndSettle(tester, find.text(AiTask.planProject.label));
      await tapAndSettle(tester, find.text('Adımları projeye ekle'));
      expect(find.textContaining('Sunucu hatası.'), findsOneWidget);
    });
  });

  testWidgets('mülakat: yalnızca kaydedilen cevap, örnek cevap gitmeden', (
    tester,
  ) async {
    await app.pump(tester, path: '/interview');
    await tapAndSettle(tester, find.text('HashMap nasıl çalışır?'));
    expect(find.text(AiTask.reviewAnswer.label), findsNothing);

    await tester.enterText(find.byType(TextField), 'Kovalara dağıtır.');
    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    // Kaydedilmemiş değişiklik değerlendirilmez.
    await tester.enterText(find.byType(TextField), 'taslak');
    await tapAndSettle(tester, find.text(AiTask.reviewAnswer.label));

    final question = app.ai.requests.single.question;
    expect(question, contains('- Cevabım: Kovalara dağıtır.'));
    expect(question, contains('Bucket ve hashCode.'));
    expect(question, isNot(contains('Anahtar kovaya gider.')));
    expect(question, isNot(contains('taslak')));
  });

  testWidgets('algoritma: adım adım açıkla ve ipucu (çözüm gitmez)', (
    tester,
  ) async {
    await app.pump(tester, path: '/algorithms/1');
    await tapAndSettle(tester, find.text(AiTask.explainAlgorithm.label));
    expect(app.ai.requests.last.question, contains('- Ad: Binary Search'));
    expect(app.ai.requests.last.question, contains('Java'));
    await tapAndSettle(tester, find.byTooltip('Kapat'));

    await tapAndSettle(tester, find.text(AiTask.exerciseHint.label));
    final question = app.ai.requests.last.question;
    expect(question, contains('Hedefin indeksini döndür.'));
    expect(question, isNot(contains('İkili arama kullan.')));
    expect(question, endsWith(AiTask.exerciseHint.instruction));
  });

  testWidgets('istenen kategori sözlükte yoksa tüm terimler görünür', (
    tester,
  ) async {
    await app.pump(tester, path: '/glossary?kategori=Yok');
    expect(find.byKey(const ValueKey('term-1')), findsOneWidget);
    expect(chipSelected(tester, 'Tüm kategoriler'), isTrue);
  });

  testWidgets('Prompt Atölyesi: menü, değerlendirme ve sözlük', (tester) async {
    app.terms.onTerms = () async => const [
      sampleTerm,
      Term(
        id: 2,
        name: 'Prompt',
        definition: 'Modele yazılan istek.',
        category: 'AI Kullanımı',
        level: 'Başlangıç',
      ),
    ];
    await app.pump(tester);
    await tapAndSettle(tester, find.byKey(const ValueKey('tab-4')));
    await tapAndSettle(tester, find.text('Prompt Atölyesi'));
    final button = find.widgetWithText(FilledButton, 'Değerlendir');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('prompt-input')),
      'Döngüleri anlat',
    );
    await tester.pump();
    app.ai.answer = 'Hedef belirsiz.';
    await tapAndSettle(tester, button);
    expect(app.ai.reviews.single.prompt, 'Döngüleri anlat');
    expect(app.ai.requests, isEmpty);
    expect(find.text('Sohbette devam et'), findsOneWidget);

    await tapAndSettle(tester, button);
    expect(app.ai.reviews, hasLength(2));

    await tapAndSettle(tester, find.textContaining('Sözlükte'));
    expect(chipSelected(tester, 'AI Kullanımı'), isTrue);
    expect(find.byKey(const ValueKey('term-1')), findsNothing);
  });

  testWidgets('dar ve koyu ekranda AI sayfası taşmaz', (tester) async {
    app.stored['theme_mode'] = 'dark';
    app.ai.answer = _plan;
    app.projects.projects = [_myProject('Blog')];
    await app.pump(tester, path: '/my-projects/1', size: const Size(320, 640));
    await tapAndSettle(tester, find.text(AiTask.planProject.label));
    expect(tester.takeException(), isNull);
  });

  group('gizlilik', () {
    setUp(() {
      app.stored[_key] = _chat('Benim sorum');
      app.stored[ChatStore.keyFor('baska')] = _chat('Başkasının sorusu');
    });

    testWidgets('çıkışta yalnızca o kullanıcının geçmişi silinir', (
      tester,
    ) async {
      await app.pump(tester, path: '/settings');
      await tapAndSettle(tester, find.text('Çıkış Yap'));
      await tapAndSettle(
        tester,
        find.widgetWithText(TextButton, 'Çıkış Yap').last,
      );
      expect(app.shared.getString(_key), isNull);
      expect(app.shared.getString(ChatStore.keyFor('baska')), isNotNull);
    });

    testWidgets('Ayarlar: onayla temizlenir, vazgeçince kalır', (tester) async {
      await app.pump(tester, path: '/settings');
      final button = find.text('AI sohbet geçmişini temizle');
      await tapAndSettle(tester, button);
      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Vazgeç'));
      expect(app.shared.getString(_key), isNotNull);

      await tapAndSettle(tester, button);
      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Sil'));
      expect(find.text('Sohbet geçmişi temizlendi.'), findsOneWidget);
      expect(app.shared.getString(_key), isNull);
    });
  });
}
