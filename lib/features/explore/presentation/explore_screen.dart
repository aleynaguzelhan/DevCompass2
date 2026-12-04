import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../../home/data/home_models.dart';
import '../../home/presentation/home_providers.dart';
import '../../home/presentation/widgets/area_card.dart';
import '../../home/presentation/widgets/language_grid.dart';
import '../data/terms_repository.dart';
import 'search_filter.dart';

final termsProvider = FutureProvider.autoDispose<List<Term>>(
  (ref) => ref.watch(termsRepositoryProvider).terms(),
);

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setQuery(String value) => setState(() => _query = value.trim());

  Future<void> _refresh() async {
    ref.invalidate(areasProvider);
    ref.invalidate(roadmapSummaryProvider);
    ref.invalidate(languagesProvider);
    ref.invalidate(termsProvider);
    try {
      await ref.read(areasProvider.future);
    } catch (_) {
      // Hata bölümün kendisinde gösterilir.
    }
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.isNotEmpty;
    // Terimler yalnızca arama yapılınca gerekir, ama bir kez yüklensin diye
    // ekran açıkken dinlenir.
    final terms = ref.watch(termsProvider);
    final areas = ref
        .watch(areasProvider)
        .whenData(
          (list) => list
              .where((a) => matchesQuery(_query, [a.name, a.description]))
              .toList(),
        );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // İçerik en fazla 720 genişlikte ve ortada.
          final side = max(
            AppSpacing.lg,
            (constraints.maxWidth - AppSizes.maxContentWidth) / 2 +
                AppSpacing.lg,
          );
          final columns = constraints.maxWidth >= 560 ? 2 : 1;

          Widget box(Widget child) => SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, AppSpacing.md),
            sliver: SliverToBoxAdapter(child: child),
          );

          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                box(
                  TextField(
                    controller: _search,
                    onChanged: _setQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Alan veya terim ara...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.primary,
                      ),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Aramayı temizle',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                _setQuery('');
                              },
                            ),
                    ),
                  ),
                ),
                box(const SectionHeader(title: 'Kariyer Yolları')),
                if (areas.hasValue &&
                    !areas.hasError &&
                    areas.value!.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    sliver: _AreaGrid(areas: areas.value!, columns: columns),
                  )
                else
                  box(
                    AsyncSection<List<LearningArea>>(
                      value: areas,
                      onRetry: () => ref.invalidate(areasProvider),
                      loading: const Skeleton(height: 184),
                      isEmpty: (list) => list.isEmpty,
                      emptyMessage: searching
                          ? 'Eşleşen kariyer yolu yok.'
                          : 'Henüz kariyer yolu eklenmemiş.',
                      builder: (_) => const SizedBox.shrink(),
                    ),
                  ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.lg),
                ),
                if (searching) ...[
                  box(const SectionHeader(title: 'Terimler')),
                  box(
                    AsyncSection<List<Term>>(
                      value: terms.whenData(
                        (list) => list
                            .where(
                              (t) => matchesQuery(_query, [
                                t.name,
                                t.definition,
                                t.category,
                              ]),
                            )
                            .toList(),
                      ),
                      onRetry: () => ref.invalidate(termsProvider),
                      loading: const Skeleton(height: 96),
                      isEmpty: (list) => list.isEmpty,
                      emptyMessage: 'Eşleşen terim yok.',
                      builder: (list) => Column(
                        children: [
                          for (final term in list)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _TermCard(term),
                            ),
                        ],
                      ),
                    ),
                  ),
                ] else
                  box(
                    LanguageGrid(
                      title: 'Yazılım Dilleri',
                      value: ref.watch(languagesProvider),
                      onRetry: () => ref.invalidate(languagesProvider),
                    ),
                  ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.lg),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AreaGrid extends StatelessWidget {
  const _AreaGrid({required this.areas, required this.columns});

  final List<LearningArea> areas;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        mainAxisExtent: MediaQuery.textScalerOf(context).scale(184),
      ),
      itemCount: areas.length,
      itemBuilder: (context, i) => AreaCard(
        key: ValueKey(areas[i].id),
        area: areas[i],
        onTap: () => context.push('/area/${areas[i].id}'),
      ),
    );
  }
}

class _TermCard extends StatelessWidget {
  const _TermCard(this.term);

  final Term term;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(term.name, style: text.titleSmall),
                if (term.category != null) PillBadge(label: term.category!),
                if (term.level != null)
                  PillBadge(label: term.level!, tone: AppTone.teal),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(term.definition, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
