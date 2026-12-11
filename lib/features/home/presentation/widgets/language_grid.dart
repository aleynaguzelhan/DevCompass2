import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../data/home_models.dart';
import 'topic_style.dart';

/// Başlıklı, iki sütunlu programlama dili ızgarası.
class LanguageGrid extends StatelessWidget {
  const LanguageGrid({
    super.key,
    required this.title,
    required this.value,
    required this.onRetry,
  });

  final String title;
  final AsyncValue<List<LanguageInfo>> value;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: AppSpacing.md),
        AsyncSection<List<LanguageInfo>>(
          value: value,
          onRetry: onRetry,
          loading: const Skeleton(height: 160),
          isEmpty: (languages) => languages.isEmpty,
          emptyMessage: 'Henüz dil eklenmemiş.',
          builder: (languages) => GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              mainAxisExtent: MediaQuery.textScalerOf(context).scale(76),
            ),
            itemCount: languages.length,
            itemBuilder: (context, i) => _LanguageTile(languages[i]),
          ),
        ),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile(this.language);

  final LanguageInfo language;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = topicStyle(language.name);
    final count = language.topicCount;
    // Yalnızca konusu olan dil açılır; diğerleri tıklanabilir görünmez.
    final hasTopics = count != null && count > 0;
    return AppCard(
      elevated: hasTopics,
      onTap: hasTopics
          ? () => context.push(
              Uri(
                path: '/algorithms',
                queryParameters: {'dil': language.name},
              ).toString(),
            )
          : null,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          IconTile(icon: style.icon, tone: style.tone),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  language.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                if (count != null)
                  Text(
                    count == 0 ? 'Yakında' : '$count algoritma konusu',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
