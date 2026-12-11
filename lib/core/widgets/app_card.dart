import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Yüzey renginde, yuvarlak köşeli, hafif gölgeli kart.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.color,
    this.radius = AppRadius.card,
    this.onTap,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// `null` ise temanın yüzey rengi kullanılır ve kenarlık çizilir.
  final Color? color;
  final double radius;
  final VoidCallback? onTap;

  /// Gölge, kartın dokunulabilir görünmesini sağlar.
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: elevated ? AppShadows.card : null,
      ),
      child: Material(
        color: color ?? context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: color == null || color == context.colors.surface
              ? BorderSide(color: context.colors.border)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        // Dokunulamayan kartta dokunma efekti katmanı kurulmaz; kart yine de
        // ekran okuyucuda ayrı bir grup olarak kalır.
        child: onTap == null
            ? Semantics(container: true, child: content)
            : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
