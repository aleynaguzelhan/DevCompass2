import 'package:codeatlas_mobile/config/api_config.dart';
import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late MemoryTokenStorage storage;
  late FakeAdapter adapter;
  late Dio dio;
  late int expiredCount;

  setUp(() {
    storage = MemoryTokenStorage('t1');
    adapter = FakeAdapter((_) => ok({}));
    expiredCount = 0;
    dio = createApiClient(
      tokenStorage: storage,
      onSessionExpired: () => expiredCount++,
      adapter: adapter,
    );
  });

  test('varsayılan adres 8081 portudur', () {
    expect(apiBaseUrl, 'http://localhost:8081');
    expect(dio.options.baseUrl, apiBaseUrl);
  });

  test('token Bearer başlığı olarak eklenir', () async {
    await dio.get('/api/users/me');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer t1');
  });

  test('giriş ve kayıt isteklerine token eklenmez', () async {
    await dio.post('/api/auth/login');
    await dio.post('/api/auth/register');
    for (final request in adapter.requests) {
      expect(request.headers.containsKey('Authorization'), isFalse);
    }
  });

  test('401 gelirse token silinir ve oturum düştü bildirilir', () async {
    adapter.handler = (_) => failure(401, 'Kimlik doğrulaması gerekli.');
    await expectLater(dio.get('/api/dashboard'), throwsA(isA<DioException>()));
    expect(storage.token, isNull);
    expect(expiredCount, 1);
  });

  test('eski token ile gelen 401 yeni oturumu silmez', () async {
    adapter.handler = (_) {
      storage.token = 'yeni';
      return failure(401, 'Kimlik doğrulaması gerekli.');
    };
    await expectLater(dio.get('/api/dashboard'), throwsA(isA<DioException>()));
    expect(storage.token, 'yeni');
    expect(expiredCount, 0);
  });

  test('yanlış şifrenin 401 yanıtı oturumu düşürmez', () async {
    adapter.handler = (_) => failure(401, 'E-posta veya şifre hatalı.');
    await expectLater(
      dio.post('/api/auth/login'),
      throwsA(isA<DioException>()),
    );
    expect(storage.token, 't1');
    expect(expiredCount, 0);
  });
}
