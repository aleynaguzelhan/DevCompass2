import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

/// `GET /api/terms` kaydının aramada kullanılan alanları.
class Term {
  const Term({
    required this.id,
    required this.name,
    required this.definition,
    this.category,
    this.level,
  });

  factory Term.fromJson(Object? json) {
    if (json is Map &&
        json['id'] is int &&
        json['ad'] is String &&
        json['basitTanim'] is String) {
      return Term(
        id: json['id'] as int,
        name: json['ad'] as String,
        definition: json['basitTanim'] as String,
        category: json['kategori'] as String?,
        level: json['seviye'] as String?,
      );
    }
    throw const ApiException.unexpected();
  }

  final int id;
  final String name;
  final String definition;
  final String? category;
  final String? level;
}

class TermsRepository {
  const TermsRepository(this._dio);

  final Dio _dio;

  Future<List<Term>> terms() async =>
      (await unwrapList(_dio.get('/api/terms'))).map(Term.fromJson).toList();
}

final termsRepositoryProvider = Provider<TermsRepository>(
  (ref) => TermsRepository(ref.watch(apiClientProvider)),
);
