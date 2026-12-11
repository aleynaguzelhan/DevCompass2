import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'app_user.dart';

class AuthRepository {
  const AuthRepository(this._dio);

  final Dio _dio;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) => _session('/api/auth/login', {'eposta': email, 'sifre': password});

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) => _session('/api/auth/register', {
    'ad': name,
    'eposta': email,
    'sifre': password,
  });

  Future<AppUser> currentUser() async =>
      AppUser.fromJson(await unwrapData(_dio.get('/api/users/me')));

  Future<AuthSession> _session(String path, Map<String, String> body) async {
    final data = await unwrapData(_dio.post(path, data: body));
    final token = data['token'], user = data['kullanici'];
    if (token is! String || token.isEmpty || user is! Map) {
      throw const ApiException('Sunucudan beklenmeyen bir yanıt geldi.');
    }
    return AuthSession(
      token: token,
      user: AppUser.fromJson(Map<String, dynamic>.from(user)),
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
