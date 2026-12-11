import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/algorithms/data/algorithm_repository.dart';
import 'package:codeatlas_mobile/features/algorithms/presentation/simulator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_algorithm_repository.dart';
import '../../support/fakes.dart';
import '../../support/learning_app.dart';

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp());

  test('depo: çözüm isteği ve cevap kaydı', () async {
    final adapter = FakeAdapter(
      (request) => request.method == 'POST'
          ? ok({
              'id': 1,
              'alistirmaId': 7,
              'kullaniciCevabi': 'x',
              'tamamlandi': true,
              'denemeSayisi': 3,
            })
          : ok(<Object>[]),
    );
    final repository = AlgorithmRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    await repository.exercises(4);
    await repository.exercises(4, withSolution: true);
    final result = await repository.submit(7, answer: 'x', completed: true);

    expect(adapter.requests[0].uri.query, 'konuId=4');
    expect(adapter.requests[1].uri.query, 'konuId=4&cozumGoster=true');
    expect(adapter.requests[2].path, '/api/algorithms/exercises/7/attempts');
    expect(adapter.requests[2].data, {'cevap': 'x', 'tamamlandi': true});
    expect(result.attempts, 3);
  });

  testWidgets('dil seçilince konular değişir; ortak konular kalır', (
    tester,
  ) async {
    await app.pump(tester, path: '/algorithms');
    expect(chipSelected(tester, 'Java'), isTrue);
    expect(find.text('Binary Search'), findsOneWidget);
    expect(find.text('Merge Sort'), findsOneWidget);
    expect(find.text('Başlangıç'), findsOneWidget);

    await tapAndSettle(tester, find.text('JavaScript'));
    expect(find.text('JavaScript için özel konu henüz yok.'), findsOneWidget);
    expect(find.text('Binary Search'), findsNothing);
    expect(find.text('Merge Sort'), findsOneWidget);
  });

  testWidgets('adresteki dil seçili açılır', (tester) async {
    await app.pump(tester, path: '/algorithms?dil=Python');
    expect(chipSelected(tester, 'Python'), isTrue);
  });

  testWidgets('hata ve boş durum', (tester) async {
    app.algorithms.onTopics = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/algorithms');
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);

    app.algorithms.onTopics = () async => [];
    await tapAndSettle(tester, find.text('Tekrar Dene'));
    expect(find.text('Henüz algoritma konusu eklenmemiş.'), findsOneWidget);
  });

  testWidgets('konu detayı: bölümler, adımlar, kod kopyalama', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await app.pump(tester, path: '/algorithms');
    await tapAndSettle(tester, find.text('Binary Search'));

    for (final text in [
      'Açıklama',
      '1. Ortayı hesapla',
      '2. uygun yarıya geç.',
      'Görsel Simülasyon',
      'Zaman: O(log n)',
      'Alan: O(1)',
      'Örnek kod',
      'Alıştırma: Sıralı dizide ara',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byType(AlgorithmSimulator), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Kodu kopyala'));
    expect(copied, binaryTopic.example);
    expect(find.text('Kod kopyalandı.'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Geri'));
    expect(find.text('Algoritmalar ve Veri Yapıları'), findsOneWidget);
  });

  testWidgets('simülasyonu ve alıştırması olmayan konu', (tester) async {
    await app.pump(tester, path: '/algorithms/2');
    expect(find.text('Merge Sort'), findsOneWidget);
    expect(find.text('Örnek'), findsOneWidget);
    expect(find.text('Görsel Simülasyon'), findsNothing);
    expect(find.text('Karmaşıklık'), findsNothing);
    expect(find.byTooltip('Kodu kopyala'), findsNothing);
    expect(find.textContaining('Alıştırma:'), findsNothing);
  });

  testWidgets('alıştırma: ipucu, çözüm ve cevabı kaydetme', (tester) async {
    await app.pump(tester, path: '/algorithms/1');
    expect(find.text('Sınırları takip et.'), findsNothing);
    expect(find.text('İkili arama kullan.'), findsNothing);
    await tapAndSettle(tester, find.text('İpucunu göster'));
    expect(find.text('Sınırları takip et.'), findsOneWidget);
    await tapAndSettle(tester, find.text('Çözümü göster'));
    expect(find.text('İkili arama kullan.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    expect(find.text('Önce cevabını yaz.'), findsOneWidget);
    expect(app.algorithms.saved, isEmpty);

    await tester.enterText(find.byType(TextField), '  orta bul  ');
    await tapAndSettle(tester, find.text('Bu alıştırmayı çözdüm'));
    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    expect(app.algorithms.saved, [
      (id: 7, answer: 'orta bul', completed: true),
    ]);
    expect(
      find.text('Deneme sayısı: 1 • Çözdüm olarak işaretli'),
      findsOneWidget,
    );
  });

  testWidgets('önceki cevap yüklenir; kayıt hatasında metin kalır', (
    tester,
  ) async {
    app.algorithms.onResults = () async => const [
      ExerciseResult(
        exerciseId: 7,
        answer: 'eski cevap',
        completed: false,
        attempts: 2,
      ),
    ];
    app.algorithms.onSubmit = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/algorithms/1');
    expect(find.text('eski cevap'), findsOneWidget);
    expect(find.text('Deneme sayısı: 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'yeni cevap');
    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('yeni cevap'), findsOneWidget);
  });

  testWidgets('olmayan konu ve dar ekran', (tester) async {
    await app.pump(tester, path: '/algorithms/99', size: const Size(320, 640));
    expect(find.text('Bu konu bulunamadı.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dar ekranda konu detayı taşmaz', (tester) async {
    await app.pump(tester, path: '/algorithms/1', size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
