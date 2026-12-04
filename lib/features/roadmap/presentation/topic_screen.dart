import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/roadmap_models.dart';
import 'roadmap_providers.dart';

/// Konunun adı ve açıklaması. Ayrıntılı konu ekranı sonraki adımda gelecek.
class TopicScreen extends ConsumerWidget {
  const TopicScreen({super.key, required this.areaId, required this.topicId});

  final int areaId;
  final int? topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final provider = roadmapProvider(areaId);
    return Scaffold(
      appBar: AppBar(title: const Text('Konu')),
      body: ContentFrame(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AsyncSection<RoadmapTopic?>(
              value: ref
                  .watch(provider)
                  .whenData(
                    (r) => r.topics.where((t) => t.id == topicId).firstOrNull,
                  ),
              onRetry: () => ref.invalidate(provider),
              loading: const Skeleton(height: 160),
              isEmpty: (topic) => topic == null,
              emptyMessage: 'Bu konu bulunamadı.',
              builder: (topic) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(topic!.title, style: text.headlineSmall),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    topic.description ?? 'Bu konu için açıklama yok.',
                    style: text.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
