import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/skeleton.dart';
import '../../explore/data/terms_repository.dart';
import '../../explore/presentation/search_filter.dart';
import 'turkish_order.dart';

class GlossaryScreen extends ConsumerStatefulWidget {
  const GlossaryScreen({super.key, this.initialCategory});

  /// Başka ekrandan gelindiyse seçili açılan kategori.
  final String? initialCategory;

  @override
  ConsumerState<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends ConsumerState<GlossaryScreen> {
  final _search = TextEditingController();
  String _query = '';
  late String? _category = widget.initialCategory;
  String? _level;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Term> _filter(List<Term> all, String? category) => [
    for (final term in all)
      if ((category == null || term.category == category) &&
          (_level == null || term.level == _level) &&
          matchesQuery(_query, [term.name, term.definition, term.category]))
        term,
  ]..sort((a, b) => compareTurkish(a.name, b.name));

  @override
  Widget build(BuildContext context) {
    final terms = ref.watch(termsProvider);
    final all = terms.value ?? const <Term>[];
    final categories = {for (final term in all) ?term.category}.toList()
      ..sort(compareTurkish);
    // Dışarıdan istenen kategori sözlükte yoksa tümü gösterilir.
    final category = categories.contains(_category) ? _category : null;

    return PageScaffold(
      title: 'Yazılım Sözlüğü',
      children: [
        TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value.trim()),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Terim ara...',
            prefixIcon: Icon(Icons.search, color: context.colors.primary),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Aramayı temizle',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _search.clear();
                      _query = '';
                    }),
                  ),
          ),
        ),
        if (all.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('Kategori', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm kategoriler',
            options: categories,
            selected: category,
            onSelected: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Seviye', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm seviyeler',
            options: presentLevels(all.map((t) => t.level)),
            selected: _level,
            onSelected: (value) => setState(() => _level = value),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        AsyncSection<List<Term>>(
          value: terms.whenData((list) => _filter(list, category)),
          onRetry: () => ref.invalidate(termsProvider),
          loading: const Skeleton(height: 280),
          isEmpty: (list) => list.isEmpty,
          emptyMessage: all.isEmpty
              ? 'Henüz terim eklenmemiş.'
              : 'Eşleşen terim yok.',
          builder: (list) => _GroupedTerms(list),
        ),
      ],
    );
  }
}

/// Sıralı listeyi harf başlıklarıyla gösterir.
class _GroupedTerms extends StatelessWidget {
  const _GroupedTerms(this.terms);

  final List<Term> terms;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    String? letter;
    final children = <Widget>[];
    for (final term in terms) {
      final initial = initialOf(term.name);
      if (initial != letter) {
        letter = initial;
        children.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                initial,
                key: ValueKey('letter-$initial'),
                style: text.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
        );
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            key: ValueKey('term-${term.id}'),
            onTap: () => context.push('/glossary/${term.id}'),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(term.name, style: text.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (term.level != null) LevelBadge(term.level!),
                          if (term.category != null)
                            Text(term.category!, style: text.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.colors.textSecondary),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
