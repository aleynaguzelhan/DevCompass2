import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'home_models.dart';

/// Ana sayfanın kullandığı backend uçları.
class HomeRepository {
  const HomeRepository(this._dio);

  final Dio _dio;

  Future<Dashboard> dashboard() async =>
      Dashboard.fromJson(await unwrapData(_dio.get('/api/dashboard')));

  Future<List<LearningArea>> areas() async {
    final list = await unwrapList(_dio.get('/api/areas'));
    return list.map(LearningArea.fromJson).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  Future<RoadmapSummary> roadmapSummary(int areaId) async =>
      RoadmapSummary.fromJson(
        await unwrapData(_dio.get('/api/roadmaps/$areaId')),
      );

  Future<List<LearningResource>> resources() async {
    final list = await unwrapList(_dio.get('/api/resources'));
    return list.map(LearningResource.fromJson).toList();
  }

  Future<List<LanguageInfo>> languages() async {
    final names = (await unwrapList(
      _dio.get('/api/algorithms/languages'),
    )).whereType<String>().toList();

    // Konu sayısı ek bilgidir; alınamazsa diller yine gösterilir.
    final counts = <String, int>{};
    var countsKnown = true;
    try {
      for (final topic in await unwrapList(
        _dio.get('/api/algorithms/topics'),
      )) {
        if (topic is Map && topic['programlamaDili'] is String) {
          counts.update(
            topic['programlamaDili'] as String,
            (n) => n + 1,
            ifAbsent: () => 1,
          );
        }
      }
    } on ApiException {
      counts.clear();
      countsKnown = false;
    }

    return [
      for (final name in names)
        LanguageInfo(
          name: name,
          topicCount: countsKnown ? counts[name] ?? 0 : null,
        ),
    ];
  }
}

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(ref.watch(apiClientProvider)),
);
