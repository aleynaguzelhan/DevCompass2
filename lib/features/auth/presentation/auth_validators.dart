import 'dart:convert';

/// Backend kurallarıyla (AuthDtos) uyumlu form doğrulamaları.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Adını yaz.';
    if (text.length > 120) return 'Ad en fazla 120 karakter olabilir.';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'E-posta adresini yaz.';
    if (text.length > 180 || !_email.hasMatch(text)) {
      return 'Geçerli bir e-posta adresi yaz.';
    }
    return null;
  }

  static String? loginPassword(String? value) =>
      (value ?? '').trim().isEmpty ? 'Şifreni yaz.' : null;

  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.trim().isEmpty) return 'Bir şifre belirle.';
    if (text.length < 8) return 'Şifre en az 8 karakter olmalı.';
    // Sunucudaki BCrypt sınırı 72 bayttır; Türkçe harfler 2 bayt sayılır.
    if (utf8.encode(text).length > 72) return 'Şifre çok uzun.';
    return null;
  }
}
