import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Açık zeminli küçük kare kutu içinde ikon.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.tone = AppTone.blue,
    this.size = AppSizes.iconTile,
  });

  final IconData icon;
  final AppTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.background(context),
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Icon(icon, size: size / 2, color: tone.foreground(context)),
    );
  }
}
