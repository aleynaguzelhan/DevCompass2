import 'dart:math';

import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/learning_app.dart';

/// WCAG kontrast oranı.
double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  test('koyu paletin yazı renkleri okunaklıdır', () {
    const c = AppColors.dark;
    for (final background in [c.background, c.surface]) {
      for (final foreground in [
        c.textPrimary,
        c.textSecondary,
        c.primary,
        c.error,
      ]) {
        expect(contrast(foreground, background), greaterThanOrEqualTo(4.5));
      }
      expect(contrast(c.iconInactive, background), greaterThanOrEqualTo(3));
      expect(contrast(c.teal, background), greaterThanOrEqualTo(3));
    }
    expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
    expect(contrast(c.onHero, c.hero), greaterThanOrEqualTo(4.5));
    expect(contrast(c.teal, c.progressTrack), greaterThanOrEqualTo(3));
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('rozet tonları okunaklıdır (${theme.brightness.name})', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final tone in AppTone.values) {
        expect(
          contrast(tone.foreground(context), tone.background(context)),
          greaterThanOrEqualTo(3),
          reason: tone.name,
        );
      }
    });
  }

  testWidgets('koyu temada dar ekranda sayfalar hatasız açılır', (
    tester,
  ) async {
    final app = LearningApp()..selectRoadmap();
    app.stored['theme_mode'] = 'dark';
    await app.pump(tester, size: const Size(320, 640));
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

    for (final path in [
      '/home',
      '/explore',
      '/roadmaps',
      '/more',
      '/more/profile',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: path);
    }
    router.go('/home');
    await tester.pumpAndSettle();
    for (final path in [
      '/settings',
      '/statistics',
      '/preferences',
      '/roadmap/1',
      '/roadmap/1/topic/103',
      '/algorithms',
      '/algorithms/1',
      '/glossary',
      '/resources',
      '/projects',
      '/projects/1',
      '/my-projects',
      '/my-projects/new',
      '/interview',
      '/git',
      '/git/2',
      '/intro',
    ]) {
      router.push(path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: path);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness,
        Brightness.dark,
        reason: path,
      );
      router.pop();
      await tester.pumpAndSettle();
    }
  });
}
