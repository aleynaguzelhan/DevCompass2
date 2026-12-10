import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/confirm_logout.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
    return SafeArea(
      child: ContentFrame(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              'Daha Fazla',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (user != null) ...[
              _MenuRow(
                key: const ValueKey('user-card'),
                icon: Icons.person_outline,
                title: user.name,
                subtitle: '${user.email}\nProfilim',
                onTap: () => context.go('/more/profile'),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            _MenuRow(
              icon: Icons.bar_chart,
              tone: AppTone.teal,
              title: 'İstatistikler',
              subtitle: 'İlerlemen ve eksik konular',
              onTap: () => context.push('/statistics'),
            ),
            const SizedBox(height: AppSpacing.xl),
            _MenuRow(
              icon: Icons.account_tree_outlined,
              tone: AppTone.purple,
              title: 'Algoritmalar',
              subtitle: 'Konular, alıştırmalar ve görsel simülasyon',
              onTap: () => context.push('/algorithms'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.menu_book_outlined,
              tone: AppTone.teal,
              title: 'Sözlük',
              subtitle: 'Yazılım terimleri ve açıklamaları',
              onTap: () => context.push('/glossary'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.link,
              tone: AppTone.green,
              title: 'Kaynaklar',
              subtitle: 'Dokümantasyon ve eğitim bağlantıları',
              onTap: () => context.push('/resources'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.folder_outlined,
              tone: AppTone.orange,
              title: 'Projeler',
              subtitle: 'Proje önerileri ve kendi projelerin',
              onTap: () => context.push('/projects'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.record_voice_over_outlined,
              title: 'Mülakat',
              subtitle: 'Sorulara cevap ver, örnekle karşılaştır',
              onTap: () => context.push('/interview'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.merge_type,
              tone: AppTone.purple,
              title: 'Git ve GitHub',
              subtitle: 'Adım adım dersler ve komutlar',
              onTap: () => context.push('/git'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.auto_awesome,
              tone: AppTone.purple,
              title: 'Prompt Atölyesi',
              subtitle: 'Yapay zekâya yazdığın isteği geliştir',
              onTap: () => context.push('/prompt-workshop'),
            ),
            const SizedBox(height: AppSpacing.xl),
            _MenuRow(
              icon: Icons.settings_outlined,
              title: 'Ayarlar',
              onTap: () => context.push('/settings'),
            ),
            const SizedBox(height: AppSpacing.md),
            _MenuRow(
              icon: Icons.logout,
              tone: AppTone.error,
              title: 'Çıkış Yap',
              onTap: () => confirmLogout(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.tone = AppTone.blue,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final AppTone tone;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon: icon, tone: tone),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                if (subtitle != null)
                  Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.colors.textSecondary),
        ],
      ),
    );
  }
}
