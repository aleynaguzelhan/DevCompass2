import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'roadmap_models.dart';
import 'topic_cycle.dart';

class RoadmapRepository {
  const RoadmapRepository(this._dio);

  final Dio _dio;

  Future<Roadmap> roadmap(int areaId) async =>
      Roadmap.fromJson(await unwrapData(_dio.get('/api/roadmaps/$areaId')));

  /// Bütün alanlar genelinde tamamlanan (tekrarsız) konu sayısı.
  Future<int> completedTopicCount() async {
    final data = await unwrapData(_dio.get('/api/progress'));
    final count = data['tamamlananKonu'];
    if (count is int) return count;
    throw const ApiException.unexpected();
  }

  Future<TopicCycle> learningCycle(int topicId) async => TopicCycle.fromJson(
    await unwrapData(_dio.get('/api/topics/$topicId/learning-cycle')),
  );

  /// Konuyu tamamlandı olarak işaretler ya da işareti geri alır.
  Future<void> setCompleted(int topicId, bool completed) async {
    // Yanıtta `veri` boştur; yalnızca başarı bilgisine bakılır.
    await unwrapNothing(
      _dio.put(
        '/api/progress/topics/$topicId',
        data: {'tamamlandi': completed},
      ),
    );
  }

  Future<Uint8List> pdf(int areaId) async {
    final Response<List<int>> response;
    try {
      response = await _dio.get<List<int>>(
        '/api/roadmaps/$areaId/pdf',
        queryParameters: {'kapsam': 'hepsi'},
        options: Options(responseType: ResponseType.bytes),
      );
    } on DioException catch (error) {
      // Hata gövdesi de bayt olarak gelir; sunucu mesajı için çözülür.
      final body = error.response?.data;
      if (body is List<int>) {
        try {
          error.response!.data = jsonDecode(utf8.decode(body));
        } on FormatException {
          error.response!.data = null;
        }
      }
      throw ApiException.fromDio(error);
    }
    final bytes = response.data;
    if (bytes == null ||
        !String.fromCharCodes(bytes.take(4)).contains('%PDF')) {
      throw const ApiException.unexpected();
    }
    return Uint8List.fromList(bytes);
  }
}

final roadmapRepositoryProvider = Provider<RoadmapRepository>(
  (ref) => RoadmapRepository(ref.watch(apiClientProvider)),
);
