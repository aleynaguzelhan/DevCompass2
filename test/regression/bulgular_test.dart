// e2e/BULGULAR.md maddelerinin regresyon testleri.
import 'package:codeatlas_mobile/app.dart';
import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/token_storage.dart';
import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/home/presentation/widgets/language_grid.dart';
import 'package:codeatlas_mobile/features/onboarding/data/onboarding_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_models.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:codeatlas_mobile/features/roadmap/data/topic_cycle.dart';
import 'package:codeatlas_mobile/features/roadmap/presentation/topic_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_home_repository.dart';
import '../support/fake_roadmap_repository.dart';
import '../support/fakes.dart';

Map<String, Object?> resource(
  int id,
  String title,
  String area,
  String technology,
  String level,
) => {
  'id': id,
  'baslik': title,
  'url': 'https://example.com/$id',
  'alan': area,
  'teknoloji': technology,
  'seviye': level,
};

Map<String, Object?> project(int? id, String title) => {
  'id': id,
  'baslik': title,
  'aciklama': '$title açıklaması',
  'gelistirmeAdimlari': '1) $title adımı',
  'testSenaryolari': '$title kontrolü',
};

/// Backend'in `learning-cycle` yanıtı biçiminde.
Map<String, dynamic> cycle({
  List<Object?> resources = const [],
  List<Object?> projects = const [],
}) => {
  'konu': {
    'aciklama': 'Konu açıklaması',
    'kaynaklar': 'Kaynak: resmî dokümantasyonu incele.',
  },
  'alistirmalar': <Object>[],
  'kaynaklar': resources,
  'projeler': projects,
  'mulakatSorulari': [
    {'soru': 'Spring nedir?', 'cevapBeklentisi': 'Çerçeve'},
  ],
};

Future<void> pumpTopic(
  WidgetTester tester,
  Map<String, dynamic> json, {
  String title = 'Programlama Temelleri',
  String level = 'Başlangıç',
}) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeRoadmapRepository()
    ..roadmaps[1] = Roadmap(
      areaId: 1,
      areaName: 'Backend Geliştirme',
      totalTopics: 1,
      topics: [RoadmapTopic(id: 11, title: title, level: level)],
    )
    ..onCycle = (_) async => TopicCycle.fromJson(json);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [roadmapRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const TopicScreen(areaId: 1, topicId: 11),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpLanguages(
  WidgetTester tester,
  List<LanguageInfo> languages,
) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: LanguageGrid(
            title: 'Diller',
            value: AsyncData(languages),
            onRetry: () {},
          ),
        ),
      ),
    ),
  );
}

double top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('B2: geri butonunun ipucu Türkçedir', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage('t1')),
          httpAdapterProvider.overrideWithValue(
            FakeAdapter((_) => ok(userJson)),
          ),
          homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
        ],
        child: const CodeAtlasApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tab-4')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Çıkış Yap'), 200);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Geri'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('B3: seviyesi ve alanı ilgisiz kaynaklar gizlenir', (
    tester,
  ) async {
    await pumpTopic(
      tester,
      cycle(
        resources: [
          resource(1, 'PyTorch Tutorials', 'AI/ML', 'Python', 'İleri'),
          resource(2, 'NumPy User Guide', 'AI/ML', 'Python', 'Başlangıç'),
          resource(3, 'OWASP API Security', 'Backend', 'Güvenlik', 'İleri'),
          resource(4, 'cppreference', 'Genel', 'C++', 'Orta'),
          resource(5, 'Java Documentation', 'Backend', 'Java', 'Başlangıç'),
          resource(6, 'Git Reference', 'Genel', 'Git', 'Başlangıç'),
        ],
      ),
    );
    for (final hidden in [
      'PyTorch Tutorials',
      'NumPy User Guide',
      'OWASP API Security',
      'cppreference',
    ]) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
    expect(find.text('Java Documentation'), findsOneWidget);
    expect(find.text('Git Reference'), findsOneWidget);
  });

  testWidgets('B4: konuya özel öneri en üstte "Önerilen" kutusundadır', (
    tester,
  ) async {
    await pumpTopic(
      tester,
      cycle(
        resources: [
          resource(5, 'Java Documentation', 'Backend', 'Java', 'Başlangıç'),
        ],
      ),
    );
    expect(find.text('Önerilen'), findsOneWidget);
    const advice = 'Kaynak: resmî dokümantasyonu incele.';
    expect(top(tester, advice), lessThan(top(tester, 'Java Documentation')));
  });

  testWidgets('B5: mülakat soruları alan geneli olarak ve en altta sunulur', (
    tester,
  ) async {
    await pumpTopic(tester, cycle(projects: [project(null, 'Mini')]));
    expect(find.text('Mülakat Soruları'), findsNothing);
    expect(
      top(tester, 'Bu alandan mülakat soruları'),
      greaterThan(top(tester, 'Örnek Proje')),
    );
  });

  testWidgets('B6: kalıp proje adımları ve kontrol listesi gizlenir', (
    tester,
  ) async {
    await pumpTopic(
      tester,
      cycle(projects: [project(null, 'Mini proje'), project(7, 'Katalog')]),
    );
    expect(find.text('Mini proje'), findsOneWidget);
    expect(find.text('Mini proje açıklaması'), findsOneWidget);
    expect(find.text('1) Mini proje adımı'), findsNothing);
    expect(find.text('Mini proje kontrolü'), findsNothing);
    // Katalogdaki gerçek projenin adımları korunur.
    expect(find.text('1) Katalog adımı'), findsOneWidget);
    expect(find.text('Katalog kontrolü'), findsOneWidget);
  });

  // Adım 6: konusu olan kartlar tıklanabilir oldu; kural, tıklanmayanlar için.
  testWidgets('B7: tıklanmayan dil kartı tıklanabilir görünmez', (
    tester,
  ) async {
    await pumpLanguages(tester, const [
      LanguageInfo(name: 'C', topicCount: 0),
      LanguageInfo(name: 'JavaScript'),
    ]);
    Finder inGrid(Finder matching) =>
        find.descendant(of: find.byType(GridView), matching: matching);

    expect(inGrid(find.byType(InkWell)), findsNothing);
    final shadows = tester
        .widgetList<DecoratedBox>(inGrid(find.byType(DecoratedBox)))
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .where((decoration) => decoration.boxShadow?.isNotEmpty ?? false);
    expect(shadows, isEmpty);
  });

  testWidgets('B7: konusu olan dil kartı tıklanabilirdir', (tester) async {
    await pumpLanguages(tester, const [
      LanguageInfo(name: 'Java', topicCount: 5),
      LanguageInfo(name: 'C', topicCount: 0),
    ]);
    final ink = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    expect(ink, findsOneWidget);
    expect(
      find.descendant(of: ink, matching: find.text('Java')),
      findsOneWidget,
    );
  });

  testWidgets('B8: konusu olmayan dilde "Yakında" yazar', (tester) async {
    await pumpLanguages(tester, const [
      LanguageInfo(name: 'Java', topicCount: 5),
      LanguageInfo(name: 'C', topicCount: 0),
    ]);
    expect(find.text('Yakında'), findsOneWidget);
    expect(find.text('0 algoritma konusu'), findsNothing);
    expect(find.text('5 algoritma konusu'), findsOneWidget);
  });

  test('B8: konusu olmayan dilin sayısı 0, alınamazsa bilinmez', () async {
    var topicsFail = false;
    final repository = HomeRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: FakeAdapter(
          (request) => request.path == '/api/algorithms/languages'
              ? ok(['Java', 'C'])
              : topicsFail
              ? failure(500, 'hata')
              : ok([
                  {'programlamaDili': 'Java'},
                ]),
        ),
      ),
    );
    final counts = (await repository.languages()).map((l) => l.topicCount);
    expect(counts, [1, 0]);

    topicsFail = true;
    final unknown = (await repository.languages()).map((l) => l.topicCount);
    expect(unknown, [null, null]);
  });
}
