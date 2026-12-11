import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Alan, dil veya teknoloji adına göre ikon ve renk. Yalnızca görünüm içindir.
({IconData icon, AppTone tone}) topicStyle(String name) {
  final text = name.toLowerCase();
  // Kısa adlar ("ai", "git") başka kelimelerin içinde eşleşmesin.
  final words = text.split(RegExp(r'[^a-zçğıöşü+]+')).toSet();
  bool has(List<String> parts) => parts.any(text.contains);
  bool word(List<String> exact) => exact.any(words.contains);

  if (has(['android', 'mobil', 'flutter', 'kotlin'])) {
    return (icon: Icons.smartphone, tone: AppTone.teal);
  }
  if (has(['yapay', 'makine']) || word(['ai', 'ml'])) {
    return (icon: Icons.auto_awesome, tone: AppTone.purple);
  }
  if (has(['frontend', 'react', 'html', 'css'])) {
    return (icon: Icons.web, tone: AppTone.blue);
  }
  if (has(['siber', 'güvenlik', 'owasp'])) {
    return (icon: Icons.shield_outlined, tone: AppTone.orange);
  }
  if (has(['veri', 'sql', 'postgres', 'analist'])) {
    return (icon: Icons.storage, tone: AppTone.green);
  }
  if (word(['git', 'github'])) {
    return (icon: Icons.account_tree_outlined, tone: AppTone.orange);
  }
  if (has(['backend', 'spring'])) {
    return (icon: Icons.dns_outlined, tone: AppTone.blue);
  }
  if (has(['python', 'java']) || word(['c', 'c++'])) {
    return (icon: Icons.terminal, tone: AppTone.blue);
  }
  return (icon: Icons.menu_book_outlined, tone: AppTone.blue);
}
