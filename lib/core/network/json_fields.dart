import 'api_exception.dart';

/// Backend JSON'undan alan okuma. Zorunlu alan eksikse [ApiException].
Map<dynamic, dynamic> jsonMap(Object? json) {
  if (json is Map) return json;
  throw const ApiException.unexpected();
}

/// Boş metin `null` sayılır.
String? optionalText(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

String requiredText(Map<dynamic, dynamic> json, String key) =>
    optionalText(json, key) ?? (throw const ApiException.unexpected());

int requiredInt(Map<dynamic, dynamic> json, String key) =>
    json[key] is int ? json[key] as int : throw const ApiException.unexpected();
