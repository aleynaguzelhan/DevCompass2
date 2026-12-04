import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// İnce, yuvarlak uçlu ilerleme çubuğu. [value] 0–1 aralığına sınırlanır.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
  });

  final double value;

  /// `null` ise temanın turkuazı ve ray rengi kullanılır.
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(AppRadius.pill);
    return Semantics(
      label: 'İlerleme',
      value: '%${(clamped * 100).round()}',
      child: Container(
        height: AppSizes.progressHeight,
        decoration: BoxDecoration(
          color: trackColor ?? context.colors.progressTrack,
          borderRadius: radius,
        ),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: clamped,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color ?? context.colors.teal,
              borderRadius: radius,
            ),
          ),
        ),
      ),
    );
  }
}
