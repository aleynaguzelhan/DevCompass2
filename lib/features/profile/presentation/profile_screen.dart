import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../auth/presentation/auth_controller.dart';

/// Şimdilik yalnızca oturumdaki ad ve e-postayı gösterir.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ContentFrame(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (user != null)
              AppCard(
                child: Row(
                  children: [
                    const IconTile(icon: Icons.person_outline, size: 56),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: text.titleSmall),
                          Text(user.email, style: text.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            const Center(child: PillBadge(label: 'Profil ayarları yakında')),
          ],
        ),
      ),
    );
  }
}
