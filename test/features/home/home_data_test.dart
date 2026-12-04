import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/core/network/link_opener.dart';
import 'package:codeatlas_mobile/features/home/data/home_models.dart';
import 'package:codeatlas_mobile/features/home/data/home_repository.dart';
import 'package:codeatlas_mobile/features/home/presentation/home_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late HomeRepository repository;

  setUp(() {
    adapter = FakeAdapter((_) => null);
    repository = HomeRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage('t1'),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
  });

  test('dashboard alanları sözleşmedeki adlarla çözülür', () async {
    adapter.handler = (_) => ok({
      'alan': 'Backend Geliştirme',
      'ilerlemeYuzdesi': 10,
      'tamamlananKonu': 2,
      'toplamKonu': 21,
      'sonCalisilanKonu': null,
      'siradakiKonu': 'Java ve OOP',
      'onerilenKaynaklar': [
        {'id': 3, 'baslik': 'Java', 'url': 'https://docs.oracle.com'},
      ],
    });
    final result = await repository.dashboard();
    expect(adapter.requests.single.path, '/api/dashboard');
    expect(result.areaName, 'Backend Geliştirme');
    expect(result.lastTopic, isNull);
    expect(result.nextTopic, 'Java ve OOP');
    expect(result.recommendedResources.single.id, 3);
  });

  test('alanlar sira değerine göre dizilir', () async {
    adapter.handler = (_) => ok([
      {'id': 2, 'ad': 'B', 'sira': 2},
      {'id': 1, 'ad': 'A', 'sira': 1},
    ]);
    expect((await repository.areas()).map((a) => a.name), ['A', 'B']);
  });

  test('yol haritasından konu sayısı ve seviye aralığı hesaplanır', () async {
    adapter.handler = (_) => ok({
      'konular': [
        {'seviye': 'Orta'},
        {'seviye': 'Başlangıç'},
        {'seviye': 'İleri'},
      ],
    });
    final summary = await repository.roadmapSummary(7);
    expect(adapter.requests.single.path, '/api/roadmaps/7');
    expect(summary.topicCount, 3);
    expect(summary.levelLabel, 'Başlangıç - İleri');
    expect(RoadmapSummary.levelRange(['Orta']), 'Orta');
    expect(RoadmapSummary.levelRange([]), isNull);
  });

  test('dillerin konu sayısı algoritma konularından bulunur', () async {
    adapter.handler = (request) => request.path.endsWith('languages')
        ? ok(['Java', 'C'])
        : ok([
            {'programlamaDili': 'Java'},
            {'programlamaDili': 'Java'},
          ]);
    final languages = await repository.languages();
    expect(languages.map((l) => l.name), ['Java', 'C']);
    expect(languages.map((l) => l.topicCount), [2, null]);
  });

  test('konu listesi alınamazsa diller yine döner', () async {
    adapter.handler = (request) => request.path.endsWith('languages')
        ? ok(['Java'])
        : failure(500, 'hata');
    expect((await repository.languages()).single.topicCount, isNull);
  });

  test('beklenmeyen biçim ApiException olur', () async {
    adapter.handler = (_) => ok({'yanlis': true});
    await expectLater(repository.areas(), throwsA(isA<ApiException>()));
  });

  test('önerilen kaynaklar başa alınır, tekrar etmez, 10 ile sınırlanır', () {
    LearningResource r(int id) =>
        LearningResource(id: id, title: '$id', url: 'https://x.dev');
    final all = [for (var i = 1; i <= 15; i++) r(i)];
    final ordered = orderResources(all, [r(9), r(4)]);
    expect(ordered.map((e) => e.id), [9, 4, 1, 2, 3, 5, 6, 7, 8, 10]);
  });

  test('yalnızca web adresleri açılır', () {
    expect(webUri('https://dart.dev'), isNotNull);
    expect(webUri('file:///C:/x.exe'), isNull);
    expect(webUri('javascript:alert(1)'), isNull);
  });
}
