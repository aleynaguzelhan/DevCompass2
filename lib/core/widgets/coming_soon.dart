import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';
import 'content_frame.dart';
import 'icon_tile.dart';
import 'pill_badge.dart';

/// Henüz yazılmamış sekmeler için yer tutucu.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.icon,
    this.tone = AppTone.blue,
  });

  final String title;
  final IconData icon;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ContentFrame(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  IconTile(icon: icon, tone: tone, size: 64),
                  const SizedBox(height: AppSpacing.lg),
                  PillBadge(label: 'Yakında', tone: tone),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Bu bölüm henüz hazır değil.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
