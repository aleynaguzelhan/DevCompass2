import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/preferences_repository.dart';

final preferencesProvider = FutureProvider.autoDispose<UserPreferences>((ref) {
  // Kullanıcı değişince yeniden çekilsin.
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  return ref.watch(preferencesRepositoryProvider).load();
});
