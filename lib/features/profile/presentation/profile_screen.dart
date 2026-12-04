import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/skeleton.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../explore/presentation/select_area_sheet.dart' show weeklyLabel;
import '../../home/presentation/home_providers.dart';
import '../../roadmap/presentation/roadmap_providers.dart';
import '../../stats/presentation/stats_providers.dart';
import '../data/preferences_repository.dart';
import 'preferences_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth is SignedIn ? auth.user : null;
    final text = Theme.of(context).textTheme;
    final preferences = ref.watch(preferencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ContentFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              const SizedBox(height: AppSpacing.xl),
              DetailSection(
                title: 'Öğrenme tercihlerin',
                child: AsyncSection<UserPreferences>(
                  value: preferences,
                  onRetry: () => ref.invalidate(preferencesProvider),
                  loading: const Skeleton(height: 160),
                  builder: _Preferences.new,
                ),
              ),
              const DetailSection(title: 'Özet', child: _Summary()),
              OutlinedButton.icon(
                onPressed: () => context.push('/statistics'),
                icon: const Icon(Icons.bar_chart),
                label: const Text('İstatistikler'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sol tarafta ad, sağda değer; dar ekranda ikisi de alt satıra kayabilir.
class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      key: ValueKey('info-$label'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: text.bodySmall)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _Preferences extends ConsumerWidget {
  const _Preferences(this.preferences);

  final UserPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const unset = 'Belirtilmedi';
    final areaId = preferences.activeAreaId;
    final areas = ref.watch(areasProvider);
    final areaName = areaId == null
        ? 'Seçilmedi'
        : areas.value?.where((a) => a.id == areaId).firstOrNull?.name ??
              (areas.isLoading ? '…' : '—');
    final minutes = preferences.weeklyMinutes;
    final stage = educationStageLabel(preferences.educationStage);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoRow('Yol haritası', areaName),
          _InfoRow('Seviye', preferences.level ?? unset),
          _InfoRow('Hedef', preferences.goal ?? unset),
          _InfoRow(
            'Haftalık süre',
            minutes == null ? unset : weeklyLabel(minutes),
          ),
          if (stage != null) _InfoRow('Eğitim aşaması', stage),
          if (preferences.knownLanguages.isNotEmpty)
            _InfoRow('Bildiği diller', preferences.knownLanguages.join(', ')),
          if (preferences.previousTopics.isNotEmpty)
            _InfoRow('Önceki konular', preferences.previousTopics.join(', ')),
          const SizedBox(height: AppSpacing.md),
          // Backend tercihleri seçili alan olmadan kaydetmez.
          if (areaId == null) ...[
            Text(
              'Tercihleri düzenlemek için önce bir yol haritası seç.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          FilledButton(
            onPressed: areaId == null
                ? null
                : () => context.push('/preferences'),
            child: const Text('Tercihleri Düzenle'),
          ),
          TextButton(
            onPressed: () => context.go('/explore'),
            child: const Text('Yol haritasını değiştir'),
          ),
        ],
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(completedTopicsProvider);
    final git = ref.watch(gitCountProvider);
    final projects = ref.watch(projectCountProvider);
    final interview = ref.watch(interviewCountProvider);
    final exercises = ref.watch(exerciseCountProvider);

    String show<T>(AsyncValue<T> value, int Function(T) number) {
      if (value.hasValue && !value.hasError) {
        return '${number(value.requireValue)}';
      }
      return value.isLoading ? '…' : '—';
    }

    final failed = [
      topics,
      git,
      projects,
      interview,
      exercises,
    ].any((v) => v.hasError && !v.isLoading);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoRow('Tamamlanan konu', show(topics, (n) => n)),
          _InfoRow('Projelerim', show(projects, (c) => c.total)),
          _InfoRow('Cevaplanan mülakat sorusu', show(interview, (c) => c.done)),
          _InfoRow('Tamamlanan Git dersi', show(git, (c) => c.done)),
          _InfoRow('Çözülen alıştırma', show(exercises, (c) => c.done)),
          if (failed)
            TextButton(
              onPressed: () => invalidateCounts(ref),
              child: const Text('Bazı sayılar alınamadı. Tekrar Dene'),
            ),
        ],
      ),
    );
  }
}
