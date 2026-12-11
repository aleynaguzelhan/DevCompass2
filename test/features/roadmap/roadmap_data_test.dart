import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/roadmap/data/pdf_store.dart';
import 'package:codeatlas_mobile/features/roadmap/data/roadmap_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

/// Ham bayt döndüren sahte sunucu.
class BytesAdapter implements HttpClientAdapter {
  BytesAdapter(this.status, this.bytes);

  final int status;
  final List<int> bytes;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromBytes(bytes, status);
  }

  @override
  void close({bool force = false}) {}
}

RoadmapRepository repository(HttpClientAdapter adapter) => RoadmapRepository(
  createApiClient(
    tokenStorage: MemoryTokenStorage('t1'),
    onSessionExpired: () {},
    adapter: adapter,
  ),
);

void main() {
  test('yol haritası ve genel ilerleme okunur', () async {
    final repo = repository(
      FakeAdapter(
        (request) => request.path == '/api/progress'
            ? ok({'tamamlananKonu': 3})
            : ok({
                'alanId': 1,
                'alan': 'Backend',
                'ilerlemeYuzdesi': 50,
                'tamamlananKonu': 1,
                'toplamKonu': 2,
                'konular': [
                  {
                    'konuId': 7,
                    'baslik': 'Git',
                    'aciklama': 'Sürüm denetimi',
                    'seviye': 'Başlangıç',
                    'tamamlandi': true,
                  },
                  {
                    'konuId': 8,
                    'baslik': 'REST',
                    'seviye': 'İleri',
                    'tamamlandi': false,
                  },
                ],
              }),
      ),
    );
    expect(await repo.completedTopicCount(), 3);
    final roadmap = await repo.roadmap(1);
    expect(roadmap.nextTopic?.title, 'REST');
    expect(roadmap.levelLabel, 'Başlangıç - İleri');
    expect(roadmap.isCompleted, isFalse);
  });

  test('PDF bayt olarak, token ile istenir', () async {
    final adapter = BytesAdapter(200, utf8.encode('%PDF-1.7 içerik'));
    final bytes = await repository(adapter).pdf(5);
    expect(bytes, adapter.bytes);
    expect(adapter.request!.path, '/api/roadmaps/5/pdf');
    expect(adapter.request!.queryParameters, {'kapsam': 'hepsi'});
    expect(adapter.request!.headers['Authorization'], 'Bearer t1');
  });

  test('PDF hatasında sunucu mesajı korunur, PDF olmayan reddedilir', () async {
    final notFound = BytesAdapter(
      404,
      utf8.encode(
        jsonEncode({'basari': false, 'mesaj': 'Öğrenme alanı bulunamadı.'}),
      ),
    );
    await expectLater(
      repository(notFound).pdf(9),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Öğrenme alanı bulunamadı.',
        ),
      ),
    );
    await expectLater(
      repository(BytesAdapter(200, utf8.encode('<html>'))).pdf(1),
      throwsA(isA<ApiException>()),
    );
  });

  test('dosya adı temizlenir, var olan dosyanın üzerine yazılmaz', () async {
    expect(pdfBaseName('UI/UX Tasarım'), 'CodeAtlas-UI-UX-Tasarım');

    final directory = await Directory.systemTemp.createTemp('codeatlas');
    addTearDown(() => directory.delete(recursive: true));
    final bytes = Uint8List.fromList([1, 2, 3]);
    final first = await writePdf(directory, 'Backend', bytes);
    final second = await writePdf(directory, 'Backend', bytes);
    expect(first.path, endsWith('CodeAtlas-Backend.pdf'));
    expect(second.path, endsWith('CodeAtlas-Backend (2).pdf'));
    expect(await second.readAsBytes(), bytes);
  });
}
