import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/onboarding/data/onboarding_repository.dart';

/// Uçtan uca testler için: `--dart-define=E2E=true`.
const _e2e = bool.fromEnvironment('E2E');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Playwright ekranı erişilebilirlik ağacından okur. Yalnızca web test
  // derlemesinde zorlanır; diğer derlemelerin davranışı değişmez.
  if (kIsWeb && _e2e) SemanticsBinding.instance.ensureSemantics();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      // Hatalı sağlayıcılar kendiliğinden yeniden denenmesin.
      retry: (_, _) => null,
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const CodeAtlasApp(),
    ),
  );
}
