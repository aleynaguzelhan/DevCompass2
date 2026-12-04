import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pill_badge.dart';

/// Seviye rozeti: Başlangıç camgöbeği, Orta mavi, İleri mor.
class LevelBadge extends StatelessWidget {
  const LevelBadge(this.level, {super.key});

  final String level;

  @override
  Widget build(BuildContext context) => PillBadge(
    label: level,
    tone: switch (level) {
      'Başlangıç' => AppTone.teal,
      'İleri' => AppTone.purple,
      _ => AppTone.blue,
    },
  );
}
