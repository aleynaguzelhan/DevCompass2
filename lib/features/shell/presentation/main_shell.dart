import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';

const _tabs = [
  (icon: Icons.home, label: 'Ana Sayfa'),
  (icon: Icons.search, label: 'Keşfet'),
  (icon: Icons.bar_chart, label: 'Yol Haritalarım'),
  (icon: Icons.chat, label: 'AI Koçu'),
  (icon: Icons.more_horiz, label: 'Daha Fazla'),
];

/// Beş sekmeli ana iskelet.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: Material(
        color: context.colors.surface,
        shape: Border(top: BorderSide(color: context.colors.border)),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppSizes.bottomBarHeight,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == shell.currentIndex,
                      child: IconButton(
                        key: ValueKey('tab-$i'),
                        tooltip: _tabs[i].label,
                        icon: Icon(_tabs[i].icon),
                        color: i == shell.currentIndex
                            ? context.colors.primary
                            : context.colors.iconInactive,
                        // Aktif sekmeye tekrar basınca sekmenin köküne döner.
                        onPressed: () => shell.goBranch(
                          i,
                          initialLocation: i == shell.currentIndex,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
