import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/git/data/git_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/learning_app.dart';

void main() {
  late LearningApp app;
  setUp(() => app = LearningApp());

  test('depo: dersler sıralanır, ilerleme kaydedilir', () async {
    Map<String, Object> lesson(int order) => {
      'id': order,
      'baslik': 'D$order',
      'sira': order,
    };
    final adapter = FakeAdapter(
      (request) => request.method == 'GET'
          ? ok({
              'tamamlananDers': 0,
              'toplamDers': 2,
              'ilerlemeYuzdesi': 0,
              'dersler': [lesson(2), lesson(1)],
            })
          : (status: 200, body: {'basari': true, 'veri': null}),
    );
    final repository = GitLessonRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
    final progress = await repository.progress();
    expect(progress.lessons.map((l) => l.order), [1, 2]);
    await repository.setCompleted(2, true);
    expect(adapter.requests.last.method, 'PUT');
    expect(adapter.requests.last.path, '/api/git/lessons/2/progress');
    expect(adapter.requests.last.uri.query, 'tamamlandi=true');
  });

  testWidgets('liste: ilerleme ve tamamlanan işareti', (tester) async {
    await app.pump(tester, path: '/git');
    expect(find.text('%50 Tamamlandı'), findsOneWidget);
    expect(find.text('1 / 2 ders'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('1. Git nedir')).dy,
      lessThan(tester.getTopLeft(find.text('2. İlk commit')).dy),
    );
  });

  testWidgets('ders: içerik, komut kopyalama, tamamla ve geri al', (
    tester,
  ) async {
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
    await app.pump(tester, path: '/git');
    await tapAndSettle(tester, find.text('2. İlk commit'));
    for (final text in [
      'İlk commit anlatımı.',
      'Örnek komutlar',
      'İlk commit görevi.',
      'İlk commit ölçütü.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tapAndSettle(tester, find.byTooltip('Kodu kopyala'));
    expect(copied, 'git add .\ngit commit');

    await tapAndSettle(tester, find.text('Dersi tamamladım'));
    expect(app.git.done, {1, 2});
    expect(find.text('Tamamlandı'), findsOneWidget);
    await tapAndSettle(tester, find.text('Tamamlandı işaretini geri al'));
    expect(app.git.done, {1});
    expect(find.text('Dersi tamamladım'), findsOneWidget);

    await tapAndSettle(tester, find.text('Dersi tamamladım'));
    await tapAndSettle(tester, find.byTooltip('Geri'));
    expect(find.text('%100 Tamamlandı'), findsOneWidget);
  });

  testWidgets('komutu olmayan ders ve sıradaki derse geçiş', (tester) async {
    await app.pump(tester, path: '/git/1');
    expect(find.text('Örnek komutlar'), findsNothing);
    await tapAndSettle(tester, find.text('Sıradaki ders: İlk commit →'));
    expect(find.text('İlk commit anlatımı.'), findsOneWidget);
    expect(find.textContaining('Sıradaki ders:'), findsNothing);
  });

  testWidgets('kayıt hatasında durum değişmez', (tester) async {
    app.git.saveFailure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/git/2', size: const Size(320, 640));
    await tapAndSettle(tester, find.text('Dersi tamamladım'));
    expect(find.text('Kaydedilemedi. Sunucuya ulaşılamıyor.'), findsOneWidget);
    expect(find.text('Dersi tamamladım'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hata, boş ve bulunamayan ders', (tester) async {
    app.git.loadFailure = const ApiException('Sunucuya ulaşılamıyor.');
    await app.pump(tester, path: '/git');
    expect(find.text('Sunucuya ulaşılamıyor.'), findsOneWidget);
    app.git.loadFailure = null;
    app.git.empty = true;
    await tapAndSettle(tester, find.text('Tekrar Dene'));
    expect(find.text('Henüz ders eklenmemiş.'), findsOneWidget);
  });

  testWidgets('olmayan ders açıklanır', (tester) async {
    await app.pump(tester, path: '/git/9');
    expect(find.text('Bu ders bulunamadı.'), findsOneWidget);
  });
}
