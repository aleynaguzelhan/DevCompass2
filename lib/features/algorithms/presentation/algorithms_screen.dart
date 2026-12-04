import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/algorithm_repository.dart';
import 'algorithm_providers.dart';

class AlgorithmsScreen extends ConsumerStatefulWidget {
  const AlgorithmsScreen({super.key, this.initialLanguage});

  /// Ana sayfadaki dil kartından gelindiyse seçili açılacak dil.
  final String? initialLanguage;

  @override
  ConsumerState<AlgorithmsScreen> createState() => _AlgorithmsScreenState();
}

class _AlgorithmsScreenState extends ConsumerState<AlgorithmsScreen> {
  late String? _language = widget.initialLanguage;

  @override
  Widget build(BuildContext context) {
    final languages = ref.watch(algorithmLanguagesProvider);
    final topics = ref.watch(algorithmTopicsProvider);

    return PageScaffold(
      title: 'Algoritmalar ve Veri Yapıları',
      children: [
        AsyncSection<List<String>>(
          value: languages,
          onRetry: () => ref.invalidate(algorithmLanguagesProvider),
          loading: const Skeleton(height: 48),
          isEmpty: (list) => list.isEmpty,
          emptyMessage: 'Henüz dil eklenmemiş.',
          builder: (names) {
            // Seçim yapılmadıysa konusu olan ilk dil açılır.
            final selected = names.contains(_language)
                ? _language!
                : names.firstWhere(
                    (name) =>
                        topics.value?.any((t) => t.language == name) ?? false,
                    orElse: () => names.first,
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilterChips(
                  options: names,
                  selected: selected,
                  onSelected: (value) => setState(() => _language = value),
                ),
                const SizedBox(height: AppSpacing.xl),
                AsyncSection<List<AlgorithmTopic>>(
                  value: topics,
                  onRetry: () => ref.invalidate(algorithmTopicsProvider),
                  loading: const Skeleton(height: 240),
                  isEmpty: (list) => list.isEmpty,
                  emptyMessage: 'Henüz algoritma konusu eklenmemiş.',
                  builder: (all) => _TopicLists(all: all, language: selected),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TopicLists extends StatelessWidget {
  const _TopicLists({required this.all, required this.language});

  final List<AlgorithmTopic> all;
  final String language;

  @override
  Widget build(BuildContext context) {
    List<AlgorithmTopic> of(String name) =>
        all.where((t) => t.language == name).toList();
    final own = of(language);
    final common = of(commonLanguage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: '$language konuları'),
        const SizedBox(height: AppSpacing.md),
        if (own.isEmpty)
          AppCard(child: Text('$language için özel konu henüz yok.'))
        else
          for (final topic in own) _TopicCard(topic),
        if (common.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Tüm diller için ortak konular'),
          const SizedBox(height: AppSpacing.md),
          for (final topic in common) _TopicCard(topic),
        ],
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard(this.topic);

  final AlgorithmTopic topic;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        key: ValueKey('algorithm-${topic.id}'),
        onTap: () => context.push('/algorithms/${topic.id}'),
        child: Row(
          children: [
            IconTile(icon: _icon(topic.category)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(topic.title, style: text.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (topic.level != null) LevelBadge(topic.level!),
                      if (topic.category != null)
                        Text(topic.category!, style: text.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  static IconData _icon(String? category) => switch (category) {
    'Arama' => Icons.search,
    'Sıralama' => Icons.sort,
    'Veri Yapısı' => Icons.layers_outlined,
    'Graph' => Icons.hub_outlined,
    'Diziler' => Icons.view_week_outlined,
    _ => Icons.functions,
  };
}
