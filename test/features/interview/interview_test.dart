import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/interview/data/interview_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/learning_app.dart';

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp());

  test('depo: örnek cevaplar istenir, cevap kaydedilir', () async {
    final adapter = FakeAdapter(
      (request) =>
          request.method == 'GET' ? ok(<Object>[]) : ok(<String, Object>{}),
    );
    final repository = InterviewRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    await repository.questions();
    await repository.submit(3, 'metin');
    expect(adapter.requests[0].uri.query, 'cevapGoster=true');
    expect(adapter.requests[1].path, '/api/interview-questions/3/answers');
    expect(adapter.requests[1].data, {'cevap': 'metin'});
  });

  testWidgets('alan ve seviye filtreleri', (tester) async {
    await app.pump(tester, path: '/interview');
    expect(find.text('2 soru'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'İleri'), findsNothing);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Frontend'));
    expect(find.text('JSX nedir?'), findsOneWidget);
    expect(find.text('HashMap nasıl çalışır?'), findsNothing);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Orta'));
    expect(find.text('Bu filtrelere uyan soru yok.'), findsOneWidget);
  });

  testWidgets('yol haritasından gelince alanı seçili açılır', (tester) async {
    await app.pump(tester, path: '/interview?yol=Backend%20Geli%C5%9Ftirme');
    expect(chipSelected(tester, 'Backend'), isTrue);
    expect(find.text('JSX nedir?'), findsNothing);
    await tapAndSettle(tester, find.text('Tüm alanlar'));
    expect(find.text('JSX nedir?'), findsOneWidget);
  });

  testWidgets('cevap kaydedilir ve soru işaretlenir', (tester) async {
    await app.pump(tester, path: '/interview');
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Cevaplandı'), findsNothing);

    await tapAndSettle(tester, find.text('HashMap nasıl çalışır?'));
    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    expect(find.text('Önce cevabını yaz.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' Kovalar ');
    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    expect(app.interview.history.single.text, 'Kovalar');
    expect(find.text('Cevaplandı'), findsOneWidget);
  });

  testWidgets('örnek cevap istenince açılır, yoksa buton yok', (tester) async {
    await app.pump(tester, path: '/interview');
    await tapAndSettle(tester, find.text('HashMap nasıl çalışır?'));
    expect(find.text('Anahtar kovaya gider.'), findsNothing);
    await tapAndSettle(tester, find.text('Örnek cevabı göster'));
    expect(find.text('Anahtar kovaya gider.'), findsOneWidget);
    expect(find.text('Bucket ve hashCode.'), findsOneWidget);
    await tapAndSettle(tester, find.text('Örnek cevabı gizle'));
    expect(find.text('Anahtar kovaya gider.'), findsNothing);

    await tapAndSettle(tester, find.text('HashMap nasıl çalışır?'));
    await tapAndSettle(tester, find.text('JSX nedir?'));
    expect(find.text('Örnek cevabı göster'), findsNothing);
  });

  testWidgets('en son cevap yüklenir; kayıt hatasında metin kalır', (
    tester,
  ) async {
    app.interview.history = const [
      InterviewAnswer(questionId: 1, text: 'yeni'),
      InterviewAnswer(questionId: 1, text: 'eski'),
    ];
    app.interview.failure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/interview');
    expect(find.text('Cevaplandı'), findsOneWidget);
    await tapAndSettle(tester, find.text('HashMap nasıl çalışır?'));
    expect(find.text('yeni'), findsOneWidget);
    expect(find.text('eski'), findsNothing);

    await tester.enterText(find.byType(TextField), 'başka');
    await tapAndSettle(tester, find.text('Cevabı Kaydet'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('başka'), findsOneWidget);
  });

  testWidgets('hata, boş ve dar ekran', (tester) async {
    app.interview.onQuestions = () async =>
        throw const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/interview', size: const Size(320, 640));
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);

    app.interview.onQuestions = () async => [];
    await tapAndSettle(tester, find.text('Tekrar Dene'));
    expect(find.text('Henüz mülakat sorusu eklenmemiş.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
