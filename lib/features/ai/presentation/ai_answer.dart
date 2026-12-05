import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../data/ai_coach_repository.dart';
import '../data/ai_context.dart';
import '../data/prompt_builder.dart';
import 'ai_error_card.dart';
import 'chat_controller.dart';
import 'markdown_view.dart';

/// İsteği yapar; [unfinished] doluysa yarım yanıtın devamını ister.
typedef AiRequest = Future<String> Function(String? unfinished);

/// Bir düğmenin AI yanıtı: bekleme, hata, yanıt, "Devamını iste" ve
/// "Sohbette devam et".
class AiAnswer extends ConsumerStatefulWidget {
  const AiAnswer({
    super.key,
    required this.request,
    required this.chatQuestion,
    this.actions,
  });

  final AiRequest request;

  /// Sohbete aktarılırken kullanıcı mesajı olarak yazılır.
  final String chatQuestion;

  /// Yanıtın tamamına göre ek düğmeler (ör. adımları projeye ekle).
  final Widget Function(String answer)? actions;

  @override
  ConsumerState<AiAnswer> createState() => _AiAnswerState();
}

class _AiAnswerState extends ConsumerState<AiAnswer> {
  final _parts = <String>[];
  (CoachErrorKind, String)? _error;

  /// İlk istek açılışta yapılır; gösterge ilk karede de görünür.
  bool _loading = true;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    // İlk kare çizildikten sonra: yeniden çizimde istek tekrarlanmaz.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted || _running) return;
    _running = true;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final answer = await widget.request(_parts.lastOrNull);
      if (mounted) setState(() => _parts.add(answer));
    } catch (error) {
      if (mounted) setState(() => _error = describeFailure(error));
    } finally {
      _running = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _continueInChat() async {
    // Panel kapanınca bu widget yok olur; gerekenler önceden alınır.
    final controller = ref.read(chatControllerProvider.notifier);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final inSheet = ModalRoute.of(context) is PopupRoute;
    final parts = [..._parts];
    await controller.startFrom(widget.chatQuestion, parts);
    if (inSheet) navigator.pop();
    router.go('/coach');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final full = _parts.join('\n\n');
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final part in _parts)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SelectionArea(child: MarkdownView(part)),
          ),
        if (_loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Semantics(
              liveRegion: true,
              child: Text('Koç yazıyor…', style: text.bodySmall),
            ),
          ),
        if (error != null)
          AiErrorCard(kind: error.$1, message: error.$2, onRetry: _load),
        if (_parts.isNotEmpty) ...[
          if (!_loading && error == null && looksTruncated(_parts.last))
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.more_horiz),
                label: const Text(continueLabel),
              ),
            ),
          if (widget.actions != null) widget.actions!(full),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _loading ? null : _continueInChat,
            icon: const Icon(Icons.chat_outlined),
            label: const Text('Sohbette devam et'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Yanıtlar hatalı olabilir.', style: text.bodySmall),
        ],
      ],
    );
  }
}

/// Alttan açılan AI yanıt sayfası.
Future<void> showAiSheet(
  BuildContext context, {
  required String title,
  required AiRequest request,
  required String chatQuestion,
  Widget Function(String answer)? actions,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  backgroundColor: context.colors.surface,
  constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
  builder: (sheet) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(sheet).height * 0.85,
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(sheet).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Kapat',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(sheet).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AiAnswer(
            request: request,
            chatQuestion: chatQuestion,
            actions: actions,
          ),
        ],
      ),
    ),
  ),
);

/// Hazır bir [task] için yanıt sayfasını açar.
Future<void> showAiTask(
  BuildContext context,
  WidgetRef ref, {
  required AiTask task,
  required AiFocus focus,
  Widget Function(String answer)? actions,
}) {
  final loadContext = ref.read(coachContextLoaderProvider);
  final repository = ref.read(aiCoachRepositoryProvider);
  return showAiSheet(
    context,
    title: '${task.label}: ${focus.subject}',
    chatQuestion: _chatQuestion(task, focus),
    actions: actions,
    request: (unfinished) async => repository.ask(
      buildTaskRequest(
        task: task,
        focus: focus,
        context: await loadContext(),
        unfinished: unfinished,
      ),
    ),
  );
}

/// Sohbette devam edilince koç neden bahsedildiğini bilsin.
String _chatQuestion(AiTask task, AiFocus focus) {
  final extra = [
    if (task == AiTask.reviewAnswer)
      for (final (label, value) in focus.fields)
        if (label == 'Cevabım' && value != null) '$label: ${clip(value, 600)}',
  ];
  return ['${task.label}: ${focus.subject}', ...extra].join('\n');
}

/// Başlıklı kart içinde AI düğmeleri.
class AiCard extends StatelessWidget {
  const AiCard({super.key, required this.tasks, required this.onSelected});

  final List<AiTask> tasks;
  final ValueChanged<AiTask> onSelected;

  @override
  Widget build(BuildContext context) => AppCard(
    child: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                size: 18,
                color: AppTone.purple.foreground(context),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text('AI Koçu', style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final task in tasks)
                ActionChip(
                  label: Text(task.label),
                  onPressed: () => onSelected(task),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
