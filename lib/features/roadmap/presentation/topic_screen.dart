import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/roadmap_models.dart';
import '../data/roadmap_repository.dart';
import '../data/topic_cycle.dart';
import 'roadmap_providers.dart';
import 'topic_sections.dart';

/// Konu detayı: öğrenme döngüsü, önceki/sonraki geçişi ve tamamlama.
class TopicScreen extends ConsumerStatefulWidget {
  const TopicScreen({super.key, required this.areaId, required this.topicId});

  final int areaId;
  final int? topicId;

  @override
  ConsumerState<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends ConsumerState<TopicScreen> {
  bool _saving = false;

  /// Aynı yol haritasındaki başka konuya geçer; geri tuşu birikmez.
  void _openTopic(int topicId) =>
      context.pushReplacement('/roadmap/${widget.areaId}/topic/$topicId');

  Future<void> _setCompleted(RoadmapTopic topic, bool completed) async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    // Kaydederken ekrandan çıkılsa da diğer ekranlar yenilensin.
    final container = ProviderScope.containerOf(context);
    try {
      await container
          .read(roadmapRepositoryProvider)
          .setCompleted(topic.id, completed);
    } on ApiException catch (error) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Kaydedilemedi. ${error.message}')),
      );
      return;
    }
    invalidateProgress(container);

    Roadmap? fresh;
    try {
      fresh = await container.read(roadmapProvider(widget.areaId).future);
    } catch (_) {
      // Kayıt başarılı; yalnızca yenileme başarısız. Ekran hatayı gösterir.
    }
    if (!mounted) return;
    setState(() => _saving = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            completed ? 'Konu tamamlandı.' : 'Tamamlandı işareti kaldırıldı.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    if (completed && fresh != null && fresh.isCompleted) {
      await _congratulate(fresh.areaName);
    }
  }

  Future<void> _congratulate(String areaName) async {
    final showAll = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: Icon(
          Icons.emoji_events,
          size: 40,
          color: AppTone.orange.foreground(context),
        ),
        title: const Text('Tebrikler!'),
        content: Text(
          '$areaName yol haritasındaki bütün konuları tamamladın.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Kapat'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Yol Haritalarım'),
          ),
        ],
      ),
    );
    if (showAll == true && mounted) context.go('/roadmaps');
  }

  @override
  Widget build(BuildContext context) {
    final provider = roadmapProvider(widget.areaId);
    final value = ref.watch(provider);
    final roadmap = value.hasError ? null : value.value;
    final index =
        roadmap?.topics.indexWhere((t) => t.id == widget.topicId) ?? -1;
    final topic = index < 0 ? null : roadmap!.topics[index];

    return Scaffold(
      appBar: AppBar(title: const Text('Konu')),
      body: SingleChildScrollView(
        child: ContentFrame(
          child: Padding(
            // İşaretleyince alt bar büyür ve bildirim açılır; sayfa sonundaki
            // geçiş butonları altlarında kalmasın.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSizes.stickyBarClearance,
            ),
            child: AsyncSection<Roadmap>(
              value: value,
              onRetry: () => ref.invalidate(provider),
              loading: const Skeleton(height: 160),
              isEmpty: (_) => topic == null,
              emptyMessage: 'Bu konu bulunamadı.',
              builder: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(roadmap: data, topic: topic!),
                  _Cycle(areaName: data.areaName, topic: topic),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: index > 0 && !_saving
                              ? () => _openTopic(data.topics[index - 1].id)
                              : null,
                          icon: const Icon(Icons.arrow_back, size: 16),
                          label: const Text('Önceki'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: index < data.topics.length - 1 && !_saving
                              ? () => _openTopic(data.topics[index + 1].id)
                              : null,
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.arrow_forward, size: 16),
                          label: const Text('Sonraki'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: topic == null
          ? null
          : _CompletionBar(
              topic: topic,
              next: roadmap!.nextTopic,
              saving: _saving,
              onChanged: (completed) => _setCompleted(topic, completed),
              onOpenNext: _openTopic,
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.roadmap, required this.topic});

  final Roadmap roadmap;
  final RoadmapTopic topic;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Backend'de yalnızca tamamlandı bilgisi var; "devam ediyor" yoktur.
    final (status, tone, icon) = topic.completed
        ? ('Tamamlandı', AppTone.green, Icons.check_circle)
        : roadmap.nextTopic?.id == topic.id
        ? ('Sıradaki', AppTone.blue, Icons.radio_button_checked)
        : ('Başlanmadı', AppTone.purple, Icons.circle_outlined);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(roadmap.areaName, style: text.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Text(topic.title, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (topic.level != null)
              PillBadge(
                label: topic.level!,
                tone: AppTone.teal,
                icon: Icons.signal_cellular_alt,
              ),
            PillBadge(label: status, tone: tone, icon: icon),
          ],
        ),
      ],
    );
  }
}

class _Cycle extends ConsumerWidget {
  const _Cycle({required this.areaName, required this.topic});

  final String areaName;
  final RoadmapTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = topicCycleProvider(topic.id);
    final value = ref.watch(provider);
    return AsyncSection<TopicCycle>(
      value: value,
      onRetry: () => ref.invalidate(provider),
      loading: const Padding(
        padding: EdgeInsets.only(top: AppSpacing.xl),
        child: Skeleton(height: 240),
      ),
      builder: (cycle) =>
          TopicSections(cycle: cycle, areaName: areaName, topic: topic),
    );
  }
}

class _CompletionBar extends StatelessWidget {
  const _CompletionBar({
    required this.topic,
    required this.next,
    required this.saving,
    required this.onChanged,
    required this.onOpenNext,
  });

  final RoadmapTopic topic;
  final RoadmapTopic? next;
  final bool saving;
  final ValueChanged<bool> onChanged;
  final ValueChanged<int> onOpenNext;

  @override
  Widget build(BuildContext context) {
    final spinner = const SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    return Material(
      color: context.colors.surface,
      shape: Border(top: BorderSide(color: context.colors.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!topic.completed)
                    FilledButton(
                      onPressed: saving ? null : () => onChanged(true),
                      child: saving
                          ? spinner
                          : const Text('Tamamlandı Olarak İşaretle'),
                    )
                  else ...[
                    FilledButton(
                      onPressed: null,
                      style: FilledButton.styleFrom(
                        disabledBackgroundColor: AppTone.green.background(
                          context,
                        ),
                        disabledForegroundColor: AppTone.green.foreground(
                          context,
                        ),
                      ),
                      child: saving ? spinner : const Text('Tamamlandı ✓'),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        TextButton(
                          onPressed: saving ? null : () => onChanged(false),
                          child: const Text('Geri Al'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (next != null)
                          Expanded(
                            child: TextButton(
                              onPressed: saving
                                  ? null
                                  : () => onOpenNext(next!.id),
                              child: Text(
                                'Sıradaki: ${next!.title} →',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
