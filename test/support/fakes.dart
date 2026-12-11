import 'dart:convert';
import 'dart:typed_data';

import 'package:codeatlas_mobile/core/network/token_storage.dart';
import 'package:dio/dio.dart';

class MemoryTokenStorage implements TokenStorage {
  MemoryTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

typedef FakeReply = ({int status, Object? body});

/// Sahte sunucu. [handler] `null` döndürürse bağlantı hatası oluşur.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  FakeReply? Function(RequestOptions request) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = handler(options);
    if (reply == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'kapalı',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const userJson = {'id': 'u-1', 'ad': 'Ada', 'eposta': 'ada@example.com'};

FakeReply ok(Object data, [int status = 200]) =>
    (status: status, body: {'basari': true, 'mesaj': 'Tamam.', 'veri': data});

FakeReply failure(int status, String message, [Object? data]) =>
    (status: status, body: {'basari': false, 'mesaj': message, 'veri': data});

FakeReply session(String token, [int status = 200]) =>
    ok({'token': token, 'tokenTuru': 'Bearer', 'kullanici': userJson}, status);
