import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';

/// Arama kutusu görünümünde düğme; yazma Keşfet ekranında yapılacak.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AppCard(
        onTap: onTap,
        radius: AppRadius.field,
        child: Row(
          children: [
            Icon(Icons.search, color: context.colors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Python, Flutter, AI veya teknoloji ara...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            Icon(Icons.tune, size: 18, color: context.colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
