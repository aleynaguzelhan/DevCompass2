import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/token_storage.dart';
import '../../ai/data/chat_store.dart';
import '../../onboarding/data/onboarding_repository.dart';
import '../data/app_user.dart';
import '../data/auth_repository.dart';

sealed class AuthState {
  const AuthState();
}

/// Açılışta kayıtlı token doğrulanıyor.
class AuthChecking extends AuthState {
  const AuthChecking();
}

class SignedOut extends AuthState {
  const SignedOut({this.sessionExpired = false});

  final bool sessionExpired;
}

class SignedIn extends AuthState {
  const SignedIn(this.user);

  final AppUser user;
}

/// Token var ama sunucuya ulaşılamadığı için doğrulanamadı.
class AuthUnreachable extends AuthState {
  const AuthUnreachable(this.message);

  final String message;
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final subscription = ref.watch(sessionExpiredProvider).stream.listen((_) {
      state = const SignedOut(sessionExpired: true);
    });
    ref.onDispose(subscription.cancel);
    Future.microtask(restore);
    return const AuthChecking();
  }

  TokenStorage get _storage => ref.read(tokenStorageProvider);
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> restore() async {
    state = const AuthChecking();
    try {
      if (await _storage.read() == null) {
        state = const SignedOut();
        return;
      }
      state = SignedIn(await _repository.currentUser());
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 404) {
        // 404: token geçerli ama kullanıcı artık yok.
        await _storage.clear();
        state = SignedOut(sessionExpired: error.statusCode == 401);
      } else {
        state = AuthUnreachable(error.message);
      }
    } catch (_) {
      // Güvenli depo okunamadı.
      state = const SignedOut();
    }
  }

  /// Hata durumunda [ApiException] fırlatır; ekran gösterir.
  Future<void> login({required String email, required String password}) async =>
      _start(await _repository.login(email: email, password: password));

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async => _start(
    await _repository.register(name: name, email: email, password: password),
  );

  Future<void> logout() async {
    // Gizlilik: AI sohbetleri cihazda kalmasın. Oturum süresi dolunca değil,
    // yalnızca kullanıcı çıkış yapınca silinir.
    final current = state;
    try {
      await ChatStore(
        ref.read(sharedPreferencesProvider),
      ).clear(current is SignedIn ? current.user.id : null);
    } catch (_) {
      // Depo yoksa ya da yazılamıyorsa çıkış yine yapılır.
    }
    // Backend'de çıkış ucu yok; token'ı cihazdan silmek yeterli.
    await _storage.clear();
    state = const SignedOut();
  }

  Future<void> _start(AuthSession session) async {
    await _storage.write(session.token);
    state = SignedIn(session.user);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
