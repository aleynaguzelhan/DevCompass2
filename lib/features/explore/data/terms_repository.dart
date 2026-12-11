import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

/// `GET /api/terms` kaydı.
class Term {
  const Term({
    required this.id,
    required this.name,
    required this.definition,
    this.category,
    this.level,
    this.area,
    this.analogy,
    this.technical,
    this.example,
    this.usage,
    this.misconception,
    this.practice,
    this.walkthrough,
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
        area: _text(json, 'alan'),
        analogy: _text(json, 'benzetme'),
        technical: _text(json, 'teknikAciklama'),
        example: _text(json, 'kodOrnegi'),
        usage: _text(json, 'kullanimAlani'),
        misconception: _text(json, 'yanlisAnlama'),
        practice: _text(json, 'alistirma'),
        walkthrough: _text(json, 'simulasyonAdimlari'),
      );
    }
    throw const ApiException.unexpected();
  }

  final int id;
  final String name;
  final String definition;
  final String? category;
  final String? level;
  final String? area;
  final String? analogy;
  final String? technical;
  final String? example;
  final String? usage;
  final String? misconception;
  final String? practice;
  final String? walkthrough;
}

String? _text(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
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

final termsProvider = FutureProvider.autoDispose<List<Term>>(
  (ref) => ref.watch(termsRepositoryProvider).terms(),
);
