import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';
import '../../profile/data/preferences_repository.dart';
import 'prompt_builder.dart';

/// Bağlam bu süre boyunca yeniden çekilmez. Başka cihazdaki değişiklikler en
/// geç bu kadar sonra görünür.
const coachContextLifetime = Duration(seconds: 60);

/// Testlerde zaman ilerletilebilsin diye.
final coachClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// AI isteklerine eklenen bağlamı `/api/users/me` ve `/api/dashboard`'dan okur
/// ve kısa süre saklar; ikisinden biri alınamazsa hata verir, modele istek
/// gitmez ve hata saklanmaz.
///
/// Uygulamada ilerlemeyi veya tercihleri değiştiren her yer bu sağlayıcıyı
/// `invalidate` ederek saklananı siler.
final coachContextLoaderProvider = Provider<Future<CoachContext> Function()>((
  ref,
) {
  // Başka kullanıcının bağlamı kalmasın.
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  final preferences = ref.watch(preferencesRepositoryProvider);
  final home = ref.watch(homeRepositoryProvider);
  final now = ref.watch(coachClockProvider);

  Future<CoachContext> fetch() async {
    final results = await Future.wait<Object>([
      preferences.load(),
      home.dashboard(),
    ]);
    return CoachContext.from(
      results[0] as UserPreferences,
      results[1] as Dashboard,
    );
  }

  Future<CoachContext>? cached;
  var loadedAt = DateTime(0);
  return () {
    final current = cached;
    if (current != null && now().difference(loadedAt) < coachContextLifetime) {
      return current;
    }
    loadedAt = now();
    final next = cached = fetch();
    next.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(cached, next)) cached = null;
      },
    );
    return next;
  };
});
