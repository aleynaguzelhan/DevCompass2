import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import 'auth_controller.dart';

/// Oturum denetlenirken ve sunucuya ulaşılamadığında gösterilir.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ContentFrame(
            maxWidth: AppSizes.maxFormWidth,
            child: Column(
              children: [
                const IconTile(icon: Icons.explore, size: 72),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'CodeAtlas',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (auth is AuthUnreachable) ...[
                  Text(auth.message, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: controller.restore,
                    child: const Text('Tekrar Dene'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: controller.logout,
                    child: const Text('Çıkış Yap'),
                  ),
                ] else
                  const CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
