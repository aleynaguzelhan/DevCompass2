import '../../../core/network/api_exception.dart';

/// Backend'in kullanıcı özetinden bu adımda kullanılan alanlar.
class AppUser {
  const AppUser({required this.id, required this.name, required this.email});

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'], name = json['ad'], email = json['eposta'];
    if (id is! String || name is! String || email is! String) {
      throw const ApiException('Sunucudan beklenmeyen bir yanıt geldi.');
    }
    return AppUser(id: id, name: name, email: email);
  }

  final String id;
  final String name;
  final String email;
}

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;
}
