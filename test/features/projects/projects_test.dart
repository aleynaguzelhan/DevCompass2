import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/projects/data/project_repository.dart';
import 'package:codeatlas_mobile/features/projects/presentation/project_providers.dart';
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

    const draft = ProjectDraft(name: 'Yeni', area: 'A', level: 'Orta');
    await repository.create(draft);
    await repository.update(project, draft);

    final [_, add, put, step, patch, delete, create, update] = adapter.requests;
    expect((create.method, create.path), ('POST', '/api/my-projects'));
    expect(create.data, containsPair('durum', 'PLANLANIYOR'));
    expect((update.method, update.path), ('PUT', '/api/my-projects/1'));
    expect(update.data, containsPair('durum', 'DEVAM_EDIYOR'));
    expect(update.data, containsPair('ad', 'Yeni'));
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
    expect(find.text('Planlanan (1)'), findsOneWidget);
    expect(find.text('Devam Eden (1)'), findsOneWidget);
    expect(find.text('Tamamlanan (0)'), findsOneWidget);
    expect(find.text('1 / 2 adım'), findsOneWidget);
    expect(find.text('Planlanıyor'), findsOneWidget);

    await tapAndSettle(tester, find.text('Planlanan (1)'));
    expect(find.text('Blog'), findsOneWidget);
    expect(find.text('Not Uygulaması'), findsNothing);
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

  test('öneri adımları bölünür; projede olanlar elenir', () {
    const text = '1) Sınıfları çiz. 2) Kayıt ekle. 3) Java 17 ile test et.';
    expect(suggestedSteps(text), [
      'Sınıfları çiz',
      'Kayıt ekle',
      'Java 17 ile test et',
    ]);
    expect(suggestedSteps(null), isEmpty);
    expect(suggestedSteps('1) ${'a' * 200}').single, hasLength(180));

    const suggestion = ProjectSuggestion(
      id: 1,
      title: 'Not Uygulaması',
      area: 'Mobil',
      level: 'Orta',
      steps: '1) Tasarım. 2) Yayın. 3) yayın.',
    );
    expect(missingSteps(_active, suggestion), ['Yayın']);
  });

  const noteSuggestion = ProjectSuggestion(
    id: 3,
    title: 'not uygulaması',
    area: 'Mobil',
    level: 'Orta',
    steps: '1) tasarım. 2) Senkron. 3) Yayın.',
  );

  testWidgets('önerinin adımları bir kez eklenir', (tester) async {
    app.projects.onSuggestions = () async => [noteSuggestion];
    app.projects.projects = [_active];
    await app.pump(tester, path: '/my-projects/1');
    await tapAndSettle(tester, find.text('Önerinin adımlarını ekle'));
    expect(app.projects.calls, ['step 1 Senkron 4', 'step 1 Yayın 5']);
    expect(find.text('1 / 4 adım'), findsOneWidget);
    expect(find.text('Önerinin adımlarını ekle'), findsNothing);
  });

  testWidgets('adım ekleme hatasında buton kalır', (tester) async {
    app.projects.onSuggestions = () async => [noteSuggestion];
    app.projects.projects = [_active];
    app.projects.failure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/my-projects/1');
    await tapAndSettle(tester, find.text('Önerinin adımlarını ekle'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Önerinin adımlarını ekle'), findsOneWidget);
  });

  testWidgets('önerisi olmayan projede buton yok', (tester) async {
    app.projects.projects = [_active];
    await app.pump(tester, path: '/my-projects/1');
    expect(find.text('Önerinin adımlarını ekle'), findsNothing);
  });

  Future<void> fill(WidgetTester tester, String key, String value) =>
      tester.enterText(find.byKey(ValueKey(key)), value);

  testWidgets('yeni proje: doğrulama ve oluşturma', (tester) async {
    await app.pump(tester, path: '/my-projects');
    await tapAndSettle(tester, find.text('Yeni Proje'));
    await tapAndSettle(tester, find.text('Projeyi Oluştur'));
    expect(find.text('Bu alan gerekli.'), findsNWidgets(2));
    expect(app.projects.calls, isEmpty);

    await fill(tester, 'project-name', ' Oyun ');
    await fill(tester, 'project-area', 'Mobil');
    await fill(tester, 'project-github', 'https://example.com/a');
    await tapAndSettle(tester, find.text('Projeyi Oluştur'));
    expect(
      find.text('https://github.com/ ile başlayan bir adres yaz.'),
      findsOneWidget,
    );

    await fill(tester, 'project-github', 'https://github.com/a/oyun');
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Orta'));
    await tapAndSettle(tester, find.text('Projeyi Oluştur'));
    expect(app.projects.calls, ['create Oyun']);
    final created = app.projects.projects.single;
    expect(created.level, 'Orta');
    expect(created.githubUrl, 'https://github.com/a/oyun');
    expect(created.description, isNull);
    expect(find.text('Proje oluşturuldu.'), findsOneWidget);
    expect(find.text('Tümü (1)'), findsOneWidget);
  });

  testWidgets('düzenleme: alanlar dolu gelir, durum korunur', (tester) async {
    app.projects.projects = [_active];
    await app.pump(tester, path: '/my-projects/1');
    await tapAndSettle(tester, find.text('Bilgileri düzenle'));
    expect(find.text('Not tutar.'), findsOneWidget);
    await fill(tester, 'project-name', 'Not Defteri');
    await fill(tester, 'project-description', '');
    await tapAndSettle(tester, find.text('Kaydet'));

    expect(app.projects.calls, ['update 1 Not Defteri']);
    final updated = app.projects.projects.single;
    expect(updated.status, ProjectStatus.active);
    expect(updated.description, isNull);
    expect(updated.steps, hasLength(2));
    expect(find.text('Proje güncellendi.'), findsOneWidget);
  });

  testWidgets('form hatasında yazılanlar kalır; dar ekran', (tester) async {
    app.projects.failure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(
      tester,
      path: '/my-projects/new',
      size: const Size(320, 640),
    );
    await fill(tester, 'project-name', 'Oyun');
    await fill(tester, 'project-area', 'Mobil');
    // Odaktaki alan görünümü kendine geri kaydırmasın.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Projeyi Oluştur'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Oyun'), findsOneWidget);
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
