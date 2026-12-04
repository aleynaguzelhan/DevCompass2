import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/algorithms/data/algorithm_repository.dart';
import 'package:codeatlas_mobile/features/interview/data/interview_repository.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:codeatlas_mobile/features/projects/data/project_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/learning_app.dart';

Future<void> openProfile(WidgetTester tester) async {
  await tapAndSettle(tester, find.byKey(const ValueKey('tab-4')));
  await tapAndSettle(tester, find.byKey(const ValueKey('user-card')));
}

/// Etiketli satırın değeri.
Finder info(String label, String value) => find.descendant(
  of: find.byKey(ValueKey('info-$label')),
  matching: find.text(value),
);

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp()..selectRoadmap());

  test('depo: tercih kaydı seçili alanı korur', () async {
    int? areaId = 3;
    final adapter = FakeAdapter(
      (request) => request.method == 'GET'
          ? ok({'aktifAlanId': areaId, 'seviye': 'Orta'})
          : ok(<String, Object>{}),
    );
    final repository = PreferencesRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    Future<void> save() => repository.update(
      level: 'İleri',
      goal: 'Staj',
      weeklyMinutes: 120,
      educationStage: 'MEZUN',
      knownLanguages: ['Java'],
      previousTopics: ['Git'],
    );

    await save();
    final put = adapter.requests.last;
    expect((put.method, put.path), ('PUT', '/api/users/me/preferences'));
    expect(put.data, {
      'seviye': 'İleri',
      'egitimAsamasi': 'MEZUN',
      'hedef': 'Staj',
      'aktifAlanId': 3,
      'haftalikDakika': 120,
      'bildigiDiller': ['Java'],
      'oncekiKonular': ['Git'],
    });

    areaId = null;
    adapter.requests.clear();
    await expectLater(save(), throwsA(isA<ApiException>()));
    expect(adapter.requests.map((r) => r.method), ['GET']);
  });

  testWidgets('profil: bilgiler ve gerçek sayılar', (tester) async {
    app.projects.projects = const [
      UserProject(
        id: 1,
        name: 'P',
        area: 'A',
        level: 'Orta',
        status: ProjectStatus.done,
      ),
    ];
    app.interview.history = const [
      InterviewAnswer(questionId: 1, text: 'a'),
      InterviewAnswer(questionId: 1, text: 'b'),
    ];
    app.algorithms.onResults = () async => const [
      ExerciseResult(exerciseId: 7, answer: 'x', completed: true, attempts: 2),
    ];
    await app.pump(tester);
    await openProfile(tester);

    expect(find.text('ada@example.com'), findsOneWidget);
    expect(info('Yol haritası', 'Backend Geliştirme'), findsOneWidget);
    expect(info('Seviye', 'Orta'), findsOneWidget);
    expect(info('Hedef', 'Staj'), findsOneWidget);
    expect(info('Haftalık süre', '5 saat'), findsOneWidget);
    expect(find.text('Eğitim aşaması'), findsNothing);
    expect(info('Tamamlanan konu', '2'), findsOneWidget);
    expect(info('Projelerim', '1'), findsOneWidget);
    expect(info('Cevaplanan mülakat sorusu', '1'), findsOneWidget);
    expect(info('Tamamlanan Git dersi', '1'), findsOneWidget);
    expect(info('Çözülen alıştırma', '1'), findsOneWidget);

    await tapAndSettle(tester, find.text('Yol haritasını değiştir'));
    expect(find.text('Kariyer Yolları'), findsOneWidget);
  });

  testWidgets('alınamayan sayı çizgiyle gösterilir ve yenilenir', (
    tester,
  ) async {
    app.git.loadFailure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester);
    await openProfile(tester);
    expect(info('Tamamlanan Git dersi', '—'), findsOneWidget);
    expect(info('Tamamlanan konu', '2'), findsOneWidget);

    app.git.loadFailure = null;
    await tapAndSettle(
      tester,
      find.text('Bazı sayılar alınamadı. Tekrar Dene'),
    );
    expect(info('Tamamlanan Git dersi', '1'), findsOneWidget);
  });

  testWidgets('yol haritası yoksa düzenleme kapalıdır', (tester) async {
    app = LearningApp();
    await app.pump(tester);
    await openProfile(tester);
    expect(info('Yol haritası', 'Seçilmedi'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Tercihleri Düzenle'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('tercih düzenleme: dolu gelir, doğrular, kaydeder', (
    tester,
  ) async {
    await app.pump(tester);
    await openProfile(tester);
    await tapAndSettle(tester, find.text('Tercihleri Düzenle'));
    expect(chipSelected(tester, 'Orta'), isTrue);
    expect(chipSelected(tester, '5 saat'), isTrue);

    Future<void> fill(String key, String value) =>
        tester.enterText(find.byKey(ValueKey('preference-$key')), value);

    await fill('goal', '  ');
    await fill('languages', 'a' * 41);
    await tapAndSettle(tester, find.text('Kaydet'));
    expect(find.text('Bu alan gerekli.'), findsOneWidget);
    expect(find.text('Her öğe en fazla 40 karakter olabilir.'), findsOneWidget);
    expect(app.preferences.updated, isEmpty);

    await fill('goal', 'İş bulmak');
    await fill('languages', 'Java, , Python ');
    await fill('topics', 'Git\n\nDöngüler, diziler');
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'İleri'));
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, '10 saat'));
    await tapAndSettle(tester, find.byKey(const ValueKey('preference-stage')));
    await tapAndSettle(tester, find.text('Mezun').last);
    await tapAndSettle(tester, find.text('Kaydet'));

    final saved = app.preferences.updated.single;
    expect(saved.level, 'İleri');
    expect(saved.goal, 'İş bulmak');
    expect(saved.weeklyMinutes, 600);
    expect(saved.educationStage, 'MEZUN');
    expect(saved.knownLanguages, ['Java', 'Python']);
    expect(saved.previousTopics, ['Git', 'Döngüler, diziler']);
    expect(find.text('Tercihlerin kaydedildi.'), findsOneWidget);
    expect(info('Eğitim aşaması', 'Mezun'), findsOneWidget);
    expect(info('Hedef', 'İş bulmak'), findsOneWidget);
  });

  testWidgets('tercih kayıt hatasında form kalır', (tester) async {
    app.preferences.onSave = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/preferences');
    await tapAndSettle(tester, find.text('Kaydet'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Tercihleri Düzenle'), findsOneWidget);
  });
}
