import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

/// Backend'in kabul ettiği `egitimAsamasi` değerleri.
const educationStages = {
  'MESLEK_LISESI': 'Meslek lisesi',
  'UNIVERSITE_HAZIRLIK': 'Üniversite hazırlık',
  'UNIVERSITE_1': 'Üniversite 1. sınıf',
  'UNIVERSITE_2': 'Üniversite 2. sınıf',
  'UNIVERSITE_3': 'Üniversite 3. sınıf',
  'UNIVERSITE_4': 'Üniversite 4. sınıf',
  'MEZUN': 'Mezun',
  'DIGER': 'Diğer',
};

String? educationStageLabel(String? code) =>
    code == null || code.isEmpty ? null : educationStages[code] ?? code;

/// `GET /api/users/me` içindeki öğrenme tercihleri.
class UserPreferences {
  const UserPreferences({
    this.level,
    this.educationStage,
    this.goal,
    this.activeAreaId,
    this.weeklyMinutes,
    this.knownLanguages = const [],
    this.previousTopics = const [],
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    T? optional<T>(String key) => json[key] is T ? json[key] as T : null;
    List<String> strings(String key) =>
        (json[key] as List? ?? const []).whereType<String>().toList();

    return UserPreferences(
      level: optional<String>('seviye'),
      educationStage: optional<String>('egitimAsamasi'),
      goal: optional<String>('hedef'),
      activeAreaId: optional<int>('aktifAlanId'),
      weeklyMinutes: optional<int>('haftalikDakika'),
      knownLanguages: strings('bildigiDiller'),
      previousTopics: strings('oncekiKonular'),
    );
  }

  final String? level;
  final String? educationStage;
  final String? goal;
  final int? activeAreaId;
  final int? weeklyMinutes;
  final List<String> knownLanguages;
  final List<String> previousTopics;
}

class PreferencesRepository {
  const PreferencesRepository(this._dio);

  final Dio _dio;

  Future<UserPreferences> load() async =>
      UserPreferences.fromJson(await unwrapData(_dio.get('/api/users/me')));

  Future<void> selectArea({
    required int areaId,
    required String level,
    required String goal,
    required int weeklyMinutes,
  }) async {
    // Backend gönderilmeyen alanları siler; mevcut değerler okunup korunur.
    final current = await load();
    await unwrapData(
      _dio.put(
        '/api/users/me/preferences',
        data: {
          'seviye': level,
          'egitimAsamasi': current.educationStage,
          'hedef': goal,
          'aktifAlanId': areaId,
          'haftalikDakika': weeklyMinutes,
          'bildigiDiller': current.knownLanguages,
          'oncekiKonular': current.previousTopics,
        },
      ),
    );
  }

  /// Tercih formunun kaydı. Seçili alan korunur; alan seçilmemişse backend
  /// kaydı reddeder.
  Future<void> update({
    required String level,
    required String goal,
    required int weeklyMinutes,
    required String? educationStage,
    required List<String> knownLanguages,
    required List<String> previousTopics,
  }) async {
    final areaId = (await load()).activeAreaId;
    if (areaId == null) {
      throw const ApiException('Önce bir yol haritası seç.');
    }
    await unwrapData(
      _dio.put(
        '/api/users/me/preferences',
        data: {
          'seviye': level,
          'egitimAsamasi': educationStage,
          'hedef': goal,
          'aktifAlanId': areaId,
          'haftalikDakika': weeklyMinutes,
          'bildigiDiller': knownLanguages,
          'oncekiKonular': previousTopics,
        },
      ),
    );
  }
}

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepository(ref.watch(apiClientProvider)),
);
