import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/data/theme_mode_setting.dart';

class CodeAtlasApp extends ConsumerWidget {
  const CodeAtlasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'CodeAtlas',
      debugShowCheckedModeBanner: false,
      // Uygulama yalnızca Türkçedir; Flutter'ın hazır metinleri de Türkçe olsun.
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      scrollBehavior: const _AppScrollBehavior(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// Masaüstünde kaydırmalı alanlar fareyle de sürüklenebilsin.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}
