import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/projects/data/project_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_step7_repositories.dart';
import '../../support/fakes.dart';
import '../../support/learning_app.dart';

const _active = UserProject(
  id: 1,
  name: 'Not Uygulaması',
  area: 'Mobil',
  level: 'Orta',
  status: ProjectStatus.active,
  description: 'Not tutar.',
  steps: [
    ProjectStep(id: 11, title: 'Tasarım', order: 1, completed: true),
    ProjectStep(id: 12, title: 'Kayıt', order: 3),
  ],
);

const _planned = UserProject(
  id: 2,
  name: 'Blog',
  area: 'Backend',
  level: 'Başlangıç',
  status: ProjectStatus.planned,
);

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp());

  test('depo: istek gövdeleri ve yolları', () async {
    final adapter = FakeAdapter(
      (request) => request.method == 'GET'
          ? ok([
              {
                'id': 1,
                'ad': 'P',
                'alan': 'A',
                'seviye': 'Orta',
                'durum': 'DEVAM_EDIYOR',
                'githubUrl': 'https://github.com/a/b',
                'teknolojiler': 'Dart',
                'adimlar': [
                  {'id': 5, 'baslik': 'S', 'sira': 1, 'tamamlandi': true},
                ],
              },
            ])
          : ok(<String, Object>{}),
    );
    final repository = ProjectRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    final project = (await repository.myProjects()).single;
    expect(project.status, ProjectStatus.active);
    expect(project.completedSteps, 1);

    await repository.add(bankSuggestion);
    await repository.setStatus(project, ProjectStatus.done);
    await repository.addStep(1, title: 'Y', order: 2);
    await repository.setStep(1, 5, false);
    await repository.delete(1);

    final [_, add, put, step, patch, delete] = adapter.requests;
    expect((add.method, add.path), ('POST', '/api/my-projects'));
    expect(add.data, containsPair('durum', 'PLANLANIYOR'));
    expect(add.data, containsPair('ad', 'Banka Simülasyonu'));
    // PUT diğer alanları da göndermeli; yoksa backend onları siler.
    expect((put.method, put.path), ('PUT', '/api/my-projects/1'));
    expect(put.data, containsPair('githubUrl', 'https://github.com/a/b'));
    expect(put.data, containsPair('teknolojiler', 'Dart'));
    expect(put.data, containsPair('durum', 'TAMAMLANDI'));
    expect(step.data, {'baslik': 'Y', 'sira': 2});
    expect(patch.method, 'PATCH');
    expect(patch.uri.query, 'tamamlandi=false');
    expect((delete.method, delete.path), ('DELETE', '/api/my-projects/1'));
  });

  testWidgets('öneriler: filtreler ve detay alanları', (tester) async {
    await app.pump(tester, path: '/projects');
    expect(find.text('Banka Simülasyonu'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Orta'));
    expect(find.text('Banka Simülasyonu'), findsNothing);
    expect(find.text('Kütüphane Yönetimi'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'OOP ve Java'));
    expect(find.text('Bu filtrelere uyan proje yok.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Tüm zorluklar'));
    await tapAndSettle(tester, find.text('Banka Simülasyonu'));
    for (final text in [
      'Amaç',
      'Sınıf tasarımı',
      'Geliştirme adımları',
      'Test senaryoları',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('projelerime ekle bir kez eklenir', (tester) async {
    await app.pump(tester, path: '/projects');
    await tapAndSettle(tester, find.text('Banka Simülasyonu'));
    await tapAndSettle(tester, find.text('Projelerime Ekle'));
    expect(app.projects.calls, ['add 1']);
    expect(find.text('Projelerimde ✓'), findsOneWidget);
    await tester.tap(find.text('Projelerimde ✓'));
    await tester.pumpAndSettle();
    expect(app.projects.calls, ['add 1']);

    await tapAndSettle(tester, find.byTooltip('Geri'));
    expect(find.text('Projelerimde'), findsOneWidget);
  });

  testWidgets('ekleme hatası ve liste alınamaması', (tester) async {
    app.projects.listFailure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/projects/1');
    expect(find.text('Projelerime Ekle'), findsNothing);
    app.projects.listFailure = null;
    await tapAndSettle(
      tester,
      find.text('Projelerim yüklenemedi. Tekrar Dene'),
    );

    app.projects.failure = const ApiException('Sunucuya ulaşılamıyor.');
    await tapAndSettle(tester, find.text('Projelerime Ekle'));
    expect(find.text('Eklenemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Projelerime Ekle'), findsOneWidget);
  });

  testWidgets('Projelerim: sekmeler, kart ve boş durum', (tester) async {
    app.projects.projects = [_active, _planned];
    await app.pump(tester, path: '/my-projects');
    expect(find.text('Tümü (2)'), findsOneWidget);
    expect(find.text('Devam Eden (1)'), findsOneWidget);
    expect(find.text('Tamamlanan (0)'), findsOneWidget);
    expect(find.text('1 / 2 adım'), findsOneWidget);
    expect(find.text('Planlanıyor'), findsOneWidget);

    await tapAndSettle(tester, find.text('Devam Eden (1)'));
    expect(find.text('Not Uygulaması'), findsOneWidget);
    expect(find.text('Blog'), findsNothing);
    await tapAndSettle(tester, find.text('Tamamlanan (0)'));
    expect(find.text('Henüz tamamladığın proje yok.'), findsOneWidget);
  });

  testWidgets('proje detayı: durum, adımlar ve notlar', (tester) async {
    app.projects.projects = [_active];
    await app.pump(tester, path: '/my-projects/1');
    expect(find.text('1 / 2 adım'), findsOneWidget);
    expect(find.text('Henüz not yok.'), findsOneWidget);

    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Tamamlandı'));
    expect(chipSelected(tester, 'Tamamlandı'), isTrue);

    await tapAndSettle(tester, find.text('Kayıt'));
    expect(find.text('2 / 2 adım'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('new-step')), ' Yayın ');
    await tapAndSettle(tester, find.text('Adım ekle'));
    expect(find.text('2 / 3 adım'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('new-note')), 'Fikir');
    await tapAndSettle(tester, find.text('Not ekle'));
    expect(find.text('Fikir'), findsOneWidget);

    // Sıra numarası en büyük sıranın bir fazlasıdır.
    expect(app.projects.calls, [
      'status 1 TAMAMLANDI',
      'setStep 12 true',
      'step 1 Yayın 4',
      'note Fikir',
    ]);

    await tapAndSettle(tester, find.byTooltip('Notu sil'));
    await tapAndSettle(tester, find.text('Vazgeç'));
    expect(find.text('Fikir'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Notu sil'));
    await tapAndSettle(tester, find.text('Sil'));
    expect(find.text('Fikir'), findsNothing);
    expect(app.projects.calls.last, 'deleteNote 1');
  });

  testWidgets('kayıt hatasında durum değişmez, metin kalır', (tester) async {
    app.projects.projects = [_active];
    app.projects.failure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/my-projects/1');
    await tester.enterText(find.byKey(const ValueKey('new-note')), 'Fikir');
    await tapAndSettle(tester, find.text('Not ekle'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Fikir'), findsOneWidget);
    expect(chipSelected(tester, 'Devam Ediyor'), isTrue);
  });

  testWidgets('projeyi silme onay ister ve listeye döner', (tester) async {
    app.projects.projects = [_active, _planned];
    await app.pump(tester, path: '/my-projects');
    await tapAndSettle(tester, find.text('Not Uygulaması'));

    await tapAndSettle(tester, find.text('Projeyi sil'));
    expect(find.text('Proje silinsin mi?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Vazgeç'));
    expect(app.projects.calls, isEmpty);

    await tapAndSettle(tester, find.text('Projeyi sil'));
    await tapAndSettle(tester, find.text('Sil'));
    expect(app.projects.calls, ['delete 1']);
    expect(find.text('Projelerim'), findsOneWidget);
    expect(find.text('Tümü (1)'), findsOneWidget);
    expect(find.text('Proje silindi.'), findsOneWidget);
    expect(find.text('Bu proje bulunamadı.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dar ekran ve bulunamayan proje', (tester) async {
    app.projects.projects = [_active];
    await app.pump(tester, path: '/my-projects/9', size: const Size(320, 640));
    expect(find.text('Bu proje bulunamadı.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dar ekranda proje detayı taşmaz', (tester) async {
    app.projects.projects = [_active];
    await app.pump(tester, path: '/my-projects/1', size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
