import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/data/home_models.dart';
import '../../home/data/home_repository.dart';
import '../../profile/data/preferences_repository.dart';
import 'prompt_builder.dart';

/// Her AI isteğinden önce `/api/users/me` ve `/api/dashboard`'dan taze bağlam
/// okur; ikisinden biri alınamazsa hata verir ve modele istek gitmez.
final coachContextLoaderProvider = Provider<Future<CoachContext> Function()>((
  ref,
) {
  final preferences = ref.watch(preferencesRepositoryProvider);
  final home = ref.watch(homeRepositoryProvider);
  return () async {
    final results = await Future.wait<Object>([
      preferences.load(),
      home.dashboard(),
    ]);
    return CoachContext.from(
      results[0] as UserPreferences,
      results[1] as Dashboard,
    );
  };
});
