import 'package:codeatlas_mobile/core/network/api_client.dart';
import 'package:codeatlas_mobile/core/network/api_exception.dart';
import 'package:codeatlas_mobile/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  late FakeAdapter adapter;
  late AuthRepository repository;

  setUp(() {
    adapter = FakeAdapter((_) => session('abc'));
    repository = AuthRepository(
      createApiClient(
        tokenStorage: MemoryTokenStorage(),
        onSessionExpired: () {},
        adapter: adapter,
      ),
    );
  });

  Future<ApiException> loginError() async {
    try {
      await repository.login(email: 'a@b.co', password: 'x');
    } on ApiException catch (error) {
      return error;
    }
    fail('hata bekleniyordu');
  }

  test('giriş sözleşmedeki gövdeyi gönderir ve oturumu çözer', () async {
    final result = await repository.login(
      email: 'ada@example.com',
      password: 'guclu-sifre-123',
    );
    expect(adapter.requests.single.path, '/api/auth/login');
    expect(adapter.requests.single.data, {
      'eposta': 'ada@example.com',
      'sifre': 'guclu-sifre-123',
    });
    expect(result.token, 'abc');
    expect(result.user.name, 'Ada');
  });

  test('kayıt ad alanını da gönderir ve 201 yanıtını kabul eder', () async {
    adapter.handler = (_) => session('yeni', 201);
    final result = await repository.register(
      name: 'Ada',
      email: 'ada@example.com',
      password: 'guclu-sifre-123',
    );
    expect(adapter.requests.single.path, '/api/auth/register');
    expect((adapter.requests.single.data as Map)['ad'], 'Ada');
    expect(result.token, 'yeni');
  });

  test('401 ve 409 mesajları sunucudan alınır', () async {
    adapter.handler = (_) => failure(401, 'E-posta veya şifre hatalı.');
    expect((await loginError()).message, 'E-posta veya şifre hatalı.');
    adapter.handler = (_) => failure(409, 'Bu e-posta adresi zaten kayıtlı.');
    expect((await loginError()).message, 'Bu e-posta adresi zaten kayıtlı.');
  });

  test('doğrulama hatası alanlara Türkçe mesajla dağıtılır', () async {
    adapter.handler = (_) => failure(400, 'İstek doğrulanamadı.', {
      'eposta': 'must be a well-formed email address',
    });
    final error = await loginError();
    expect(error.fieldErrors, {'eposta': 'E-posta adresi geçersiz.'});
  });

  test('sunucu hatası ve bağlantı hatası Türkçe anlatılır', () async {
    adapter.handler = (_) => failure(500, 'iç ayrıntı');
    expect((await loginError()).message, startsWith('Sunucuda bir hata'));
    adapter.handler = (_) => null;
    expect((await loginError()).message, startsWith('Sunucuya ulaşılamıyor'));
  });

  test('beklenmeyen yanıt biçimi hata sayılır', () async {
    adapter.handler = (_) => (status: 200, body: 'merhaba');
    expect((await loginError()).message, contains('beklenmeyen'));
  });
}
