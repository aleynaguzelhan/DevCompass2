import 'package:codeatlas_mobile/features/auth/presentation/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('e-posta biçimi denetlenir', () {
    expect(AuthValidators.email(''), isNotNull);
    expect(AuthValidators.email('ada'), isNotNull);
    expect(AuthValidators.email(' ada@example.com '), isNull);
  });

  test('yeni şifre en az 8 karakter ve en çok 72 bayt olmalı', () {
    expect(AuthValidators.newPassword('1234567'), isNotNull);
    expect(AuthValidators.newPassword('12345678'), isNull);
    expect(AuthValidators.newPassword('        '), isNotNull);
    expect(AuthValidators.newPassword('a' * 72), isNull);
    expect(AuthValidators.newPassword('ş' * 37), isNotNull);
  });

  test('ad boş olamaz', () {
    expect(AuthValidators.name('  '), isNotNull);
    expect(AuthValidators.name('Ada'), isNull);
  });
}
