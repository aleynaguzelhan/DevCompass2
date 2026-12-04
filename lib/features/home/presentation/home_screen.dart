import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/link_opener.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../profile/data/preferences_repository.dart';
import '../data/home_models.dart';
import 'home_providers.dart';
import 'widgets/area_card.dart';
import 'widgets/continue_learning_card.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/language_grid.dart';
import 'widgets/resource_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => refreshHome(ref),
        // Kaydırma alanı tüm genişliği kaplar; içerik ortalanır.
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ContentFrame(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Greeting(),
                  const SizedBox(height: AppSpacing.lg),
                  HomeSearchBar(onTap: () => context.go('/explore')),
                  const SizedBox(height: AppSpacing.lg),
                  const _ContinueSection(),
                  const SizedBox(height: AppSpacing.xl),
                  const _AreasSection(),
                  const SizedBox(height: AppSpacing.xl),
                  const _ResourcesSection(),
                  const SizedBox(height: AppSpacing.xl),
                  LanguageGrid(
                    title: 'Yazılım Dilleri ve Teknolojiler',
                    value: ref.watch(languagesProvider),
                    onRetry: () => ref.invalidate(languagesProvider),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ad, oturum açılırken /api/users/me veya giriş yanıtından gelir.
    final name = ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.user.name : ''),
    );
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Merhaba, $name 👋', style: text.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Bugün ne öğrenmek istiyorsun?',
          style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ContinueSection extends ConsumerWidget {
  const _ContinueSection();

  Future<void> _continue(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    // Dashboard alan numarasını vermez; seçili alan profilden okunur.
    final int? areaId;
    try {
      areaId =
          (await ref.read(preferencesRepositoryProvider).load()).activeAreaId;
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    if (!context.mounted) return;
    if (areaId == null) {
      context.go('/explore');
    } else {
      context.push('/roadmap/$areaId?scroll=next');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncSection<Dashboard>(
      value: ref.watch(dashboardProvider),
      onRetry: () => ref.invalidate(dashboardProvider),
      loading: const Skeleton(height: 180, radius: AppRadius.hero),
      builder: (data) => data.areaName == null
          ? ChooseRoadmapCard(onChoose: () => context.go('/explore'))
          : ContinueLearningCard(
              dashboard: data,
              onContinue: () => _continue(context, ref),
            ),
    );
  }
}

class _AreasSection extends ConsumerWidget {
  const _AreasSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Kariyer Yolları',
          onSeeAll: () => context.go('/explore'),
        ),
        const SizedBox(height: AppSpacing.md),
        AsyncSection<List<LearningArea>>(
          value: ref.watch(areasProvider),
          onRetry: () => ref.invalidate(areasProvider),
          loading: const _CardRowSkeleton(width: 240, height: 184),
          isEmpty: (areas) => areas.isEmpty,
          emptyMessage: 'Henüz kariyer yolu eklenmemiş.',
          builder: (areas) => _CardRow(
            width: 240,
            height: 184,
            count: areas.length,
            itemBuilder: (i) => AreaCard(
              area: areas[i],
              onTap: () => context.push('/area/${areas[i].id}'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResourcesSection extends ConsumerWidget {
  const _ResourcesSection();

  Future<void> _open(BuildContext context, WidgetRef ref, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await ref.read(linkOpenerProvider)(url)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dashboard alınamasa da kaynaklar listelenir.
    final recommended =
        ref.watch(dashboardProvider).value?.recommendedResources ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Önerilen Kaynaklar'),
        const SizedBox(height: AppSpacing.md),
        AsyncSection<List<LearningResource>>(
          value: ref.watch(resourcesProvider),
          onRetry: () => ref.invalidate(resourcesProvider),
          loading: const _CardRowSkeleton(width: 215, height: 148),
          isEmpty: (all) => all.isEmpty,
          emptyMessage: 'Henüz kaynak eklenmemiş.',
          builder: (all) {
            final items = orderResources(all, recommended);
            return _CardRow(
              width: 215,
              height: 148,
              count: items.length,
              itemBuilder: (i) => ResourceCard(
                resource: items[i],
                onTap: () => _open(context, ref, items[i].url),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Yatay kaydırılan sabit genişlikli kartlar.
class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.width,
    required this.height,
    required this.count,
    required this.itemBuilder,
  });

  final double width;
  final double height;
  final int count;
  final Widget Function(int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Büyük yazı ayarında kartlar taşmasın.
      height: MediaQuery.textScalerOf(context).scale(height),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
        itemBuilder: (_, i) => SizedBox(width: width, child: itemBuilder(i)),
      ),
    );
  }
}

class _CardRowSkeleton extends StatelessWidget {
  const _CardRowSkeleton({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => _CardRow(
    width: width,
    height: height,
    count: 3,
    itemBuilder: (_) => Skeleton(height: height),
  );
}
