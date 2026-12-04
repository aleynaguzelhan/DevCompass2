import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/pdf_store.dart';
import '../data/roadmap_models.dart';
import '../data/roadmap_repository.dart';
import 'roadmap_providers.dart';

class RoadmapDetailScreen extends ConsumerStatefulWidget {
  const RoadmapDetailScreen({
    super.key,
    required this.areaId,
    this.scrollToNext = false,
  });

  final int areaId;

  /// Açılışta sıradaki konuya kaydır.
  final bool scrollToNext;

  @override
  ConsumerState<RoadmapDetailScreen> createState() =>
      _RoadmapDetailScreenState();
}

class _RoadmapDetailScreenState extends ConsumerState<RoadmapDetailScreen> {
  final _nextKey = GlobalKey();
  late bool _pendingScroll = widget.scrollToNext;

  void _scrollOnce() {
    // Üstünde konu sayfası varken çizilmez; öne gelince yeniden denenir.
    // (`ModalRoute.of` bu değişimde ekranı yeniden kurar.)
    if (!_pendingScroll || ModalRoute.of(context)?.isCurrent == false) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pendingScroll) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;
      _pendingScroll = false;
      final target = _nextKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.2,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = roadmapProvider(widget.areaId);
    return Scaffold(
      appBar: AppBar(title: const Text('Yol Haritası')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(provider);
          try {
            await ref.read(provider.future);
          } catch (_) {
            // Hata ekranda gösterilir.
          }
        },
        // Tembel olmayan liste: sıradaki konu ekran dışındayken de kurulmalı.
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ContentFrame(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AsyncSection<Roadmap>(
                value: ref.watch(provider),
                onRetry: () => ref.invalidate(provider),
                loading: const Column(
                  children: [
                    Skeleton(height: 140),
                    SizedBox(height: AppSpacing.lg),
                    Skeleton(height: 320),
                  ],
                ),
                builder: (roadmap) {
                  _scrollOnce();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Summary(roadmap),
                      const SizedBox(height: AppSpacing.lg),
                      ..._timeline(roadmap),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _timeline(Roadmap roadmap) {
    if (roadmap.topics.isEmpty) {
      return const [AppCard(child: Text('Bu yolda henüz konu yok.'))];
    }
    final next = roadmap.nextTopic;
    final widgets = <Widget>[];
    String? level;
    for (final (index, topic) in roadmap.topics.indexed) {
      // Seviye değiştikçe grup başlığı.
      if (topic.level != null && topic.level != level) {
        level = topic.level;
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(
              topic.level!,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        );
      }
      final isNext = topic.id == next?.id;
      widgets.add(
        _TopicRow(
          key: isNext ? _nextKey : ValueKey('topic-${topic.id}'),
          topic: topic,
          isNext: isNext,
          isLast: index == roadmap.topics.length - 1,
          onTap: () =>
              context.push('/roadmap/${widget.areaId}/topic/${topic.id}'),
        ),
      );
    }
    return widgets;
  }
}

class _Summary extends ConsumerStatefulWidget {
  const _Summary(this.roadmap);

  final Roadmap roadmap;

  @override
  ConsumerState<_Summary> createState() => _SummaryState();
}

class _SummaryState extends ConsumerState<_Summary> {
  bool _downloading = false;

  Future<void> _download() async {
    setState(() => _downloading = true);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(roadmapRepositoryProvider);
    final save = ref.read(pdfSaverProvider);
    final open = ref.read(fileOpenerProvider);
    String message;
    try {
      final bytes = await repository.pdf(widget.roadmap.areaId);
      final path = await save(widget.roadmap.areaName, bytes);
      message = await open(path)
          ? 'PDF kaydedildi: $path'
          : 'PDF kaydedildi ama açılamadı: $path';
    } on ApiException catch (error) {
      message = 'PDF indirilemedi. ${error.message}';
    } catch (_) {
      message = 'PDF kaydedilemedi.';
    }
    if (!mounted) return;
    setState(() => _downloading = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final roadmap = widget.roadmap;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(roadmap.areaName, style: text.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Text('%${roadmap.percent} Tamamlandı', style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          ProgressBar(value: roadmap.percent / 100),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${roadmap.completedTopics} / ${roadmap.totalTopics} konu',
            style: text.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _downloading ? null : _download,
            icon: _downloading
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: const Text('PDF indir'),
          ),
        ],
      ),
    );
  }
}

/// Zaman çizelgesinde bir konu: solda durum işareti ve bağlantı çizgisi.
class _TopicRow extends StatelessWidget {
  const _TopicRow({
    super.key,
    required this.topic,
    required this.isNext,
    required this.isLast,
    required this.onTap,
  });

  final RoadmapTopic topic;
  final bool isNext;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (icon, color, status) = topic.completed
        ? (Icons.check_circle, AppTone.green.foreground(context), 'Tamamlandı')
        : isNext
        ? (Icons.radio_button_checked, context.colors.primary, 'Sıradaki konu')
        : (Icons.circle_outlined, context.colors.textSecondary, 'Bekliyor');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                Icon(icon, size: 22, color: color, semanticLabel: status),
                if (!isLast)
                  const Expanded(
                    child: VerticalDivider(width: 2, thickness: 2),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                color: isNext
                    ? AppTone.blue.background(context)
                    : context.colors.surface,
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isNext) ...[
                      Text(
                        'Sıradaki',
                        style: text.labelMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    Text(topic.title, style: text.titleSmall),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
