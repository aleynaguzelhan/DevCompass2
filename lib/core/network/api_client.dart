import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/api_config.dart';
import 'token_storage.dart';

const _authPathPrefix = '/api/auth/';
const _sentTokenKey = 'sentToken';

/// Token'ı ekleyen ve oturum düştüğünde [onSessionExpired] çağıran Dio.
Dio createApiClient({
  required TokenStorage tokenStorage,
  required void Function() onSessionExpired,
  HttpClientAdapter? adapter,
  String baseUrl = apiBaseUrl,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      // AI uçları backend'de 30 saniyeye kadar bekleyebilir.
      receiveTimeout: const Duration(seconds: 45),
      contentType: Headers.jsonContentType,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Giriş/kayıt isteklerine token eklenmez: backend, süresi dolmuş bir
        // token gördüğünde bu açık uçlarda bile 401 döndürür.
        if (!options.path.startsWith(_authPathPrefix)) {
          try {
            final token = await tokenStorage.read();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
              options.extra[_sentTokenKey] = token;
            }
          } catch (error) {
            return handler.reject(
              DioException(requestOptions: options, error: error),
            );
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final sent = error.requestOptions.extra[_sentTokenKey];
        if (error.response?.statusCode == 401 && sent != null) {
          // Eski bir isteğin geç gelen 401'i yeni oturumu silmesin.
          if (await tokenStorage.read() == sent) {
            await tokenStorage.clear();
            onSessionExpired();
          }
        }
        handler.next(error);
      },
    ),
  );
  return dio;
}

/// Oturum düştü bildirimi. Ağ katmanı yazar, oturum denetleyicisi dinler.
final sessionExpiredProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

/// Testlerde sahte sunucu bağlamak için.
final httpAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

final apiClientProvider = Provider<Dio>((ref) {
  final expired = ref.watch(sessionExpiredProvider);
  return createApiClient(
    tokenStorage: ref.watch(tokenStorageProvider),
    onSessionExpired: () => expired.add(null),
    adapter: ref.watch(httpAdapterProvider),
  );
});
