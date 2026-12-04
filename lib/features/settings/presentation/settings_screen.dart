import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../auth/presentation/confirm_logout.dart';
import '../data/theme_mode_setting.dart';

/// `pubspec.yaml` içindeki sürümle aynı olmalı.
const appVersion = '1.0.0';

const _themeLabels = {
  ThemeMode.light: 'Açık',
  ThemeMode.dark: 'Koyu',
  ThemeMode.system: 'Sistem',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final mode = ref.watch(themeModeProvider);

    return PageScaffold(
      title: 'Ayarlar',
      children: [
        DetailSection(
          title: 'Tema',
          child: FilterChips(
            options: _themeLabels.values.toList(),
            selected: _themeLabels[mode],
            onSelected: (label) {
              for (final entry in _themeLabels.entries) {
                if (entry.value == label) {
                  ref.read(themeModeProvider.notifier).select(entry.key);
                }
              }
            },
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => context.push('/intro'),
          icon: const Icon(Icons.slideshow_outlined),
          label: const Text('Karşılama ekranlarını tekrar göster'),
        ),
        const SizedBox(height: AppSpacing.xl),
        DetailSection(
          title: 'Hakkında',
          child: AppCard(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CodeAtlas', style: text.titleSmall),
                  Text('Sürüm $appVersion', style: text.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  Text('Ekip', style: text.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  const Text('Backend: Aleyna'),
                  const Text('Arayüz: Fatma'),
                  const Text('Test/QA ve AI: Dilara'),
                ],
              ),
            ),
          ),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          onPressed: () => confirmLogout(context, ref),
          icon: const Icon(Icons.logout),
          label: const Text('Çıkış Yap'),
        ),
      ],
    );
  }
}
