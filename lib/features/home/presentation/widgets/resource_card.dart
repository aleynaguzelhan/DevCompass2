import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../data/home_models.dart';
import 'topic_style.dart';

class ResourceCard extends StatelessWidget {
  const ResourceCard({super.key, required this.resource, required this.onTap});

  final LearningResource resource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = topicStyle(
      resource.technology ?? resource.area ?? resource.title,
    );
    final footer = [
      ?(resource.technology ?? resource.area),
      ?resource.level,
    ].join(' • ');

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: style.icon, tone: style.tone, size: 36),
              const Spacer(),
              Icon(
                Icons.open_in_new,
                size: 16,
                color: context.colors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: Text(
              resource.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge,
            ),
          ),
          Text(
            footer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
