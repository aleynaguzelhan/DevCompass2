import 'package:dio/dio.dart';

/// Kullanıcıya gösterilebilecek Türkçe API hatası.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  const ApiException.unexpected()
    : this('Sunucudan beklenmeyen bir yanıt geldi.');

  factory ApiException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'Sunucu zamanında yanıt vermedi. Lütfen tekrar dene.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'Sunucuya ulaşılamıyor. Bağlantını ve sunucunun çalıştığını '
          'kontrol et.',
        );
      default:
        break;
    }

    final status = error.response?.statusCode;
    if (status == null) {
      return const ApiException('İstek gönderilemedi. Lütfen tekrar dene.');
    }

    final body = error.response?.data;
    final serverMessage = body is Map && body['mesaj'] is String
        ? body['mesaj'] as String
        : null;
    final data = body is Map ? body['veri'] : null;
    // Doğrulama hatalarında `veri`, alan adı -> mesaj eşlemesidir.
    final fields = status == 400 && data is Map
        ? data.keys.map((key) => '$key').toSet()
        : const <String>{};

    final String message;
    if (fields.isNotEmpty) {
      message = 'Bilgileri kontrol edip tekrar dene.';
    } else if (status >= 500 && status != 503) {
      message = 'Sunucuda bir hata oluştu. Lütfen daha sonra tekrar dene.';
    } else {
      message = serverMessage ?? 'İstek başarısız oldu (kod $status).';
    }

    return ApiException(
      message,
      statusCode: status,
      fieldErrors: {for (final field in fields) field: _fieldMessage(field)},
    );
  }

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  // Sunucunun alan mesajları sistem diline göre değişebildiği için kendi
  // Türkçe metnimizi kullanıyoruz.
  static String _fieldMessage(String field) => switch (field) {
    'ad' => 'Ad geçersiz.',
    'eposta' => 'E-posta adresi geçersiz.',
    'sifre' => 'Şifre geçersiz.',
    _ => 'Bu alan geçersiz.',
  };

  @override
  String toString() => message;
}

/// `{basari, mesaj, veri}` zarfını açıp `veri` nesnesini döndürür.
Future<Map<String, dynamic>> unwrapData(
  Future<Response<dynamic>> request,
) async {
  final data = await _unwrap(request);
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const ApiException.unexpected();
}

/// `veri` döndürmeyen işlemler için; yalnızca `basari` denetlenir.
Future<void> unwrapNothing(Future<Response<dynamic>> request) async {
  await _unwrap(request);
}

/// `veri` alanı liste olan yanıtlar için.
Future<List<dynamic>> unwrapList(Future<Response<dynamic>> request) async {
  final data = await _unwrap(request);
  if (data is List) return data;
  throw const ApiException.unexpected();
}

Future<Object?> _unwrap(Future<Response<dynamic>> request) async {
  final Response<dynamic> response;
  try {
    response = await request;
  } on DioException catch (error) {
    throw ApiException.fromDio(error);
  }
  final body = response.data;
  if (body is Map && body['basari'] == true) return body['veri'];
  throw const ApiException.unexpected();
}
