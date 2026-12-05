import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/chat_models.dart';
import '../data/prompt_builder.dart';
import 'ai_error_card.dart';
import 'chat_controller.dart';
import 'markdown_view.dart';

/// "AI Koçu" sekmesi.
class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    if (ref.read(chatControllerProvider.notifier).send(_input.text)) {
      _input.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatControllerProvider);
    final controller = ref.read(chatControllerProvider.notifier);
    final conversation = state.current;
    final error = state.error?.conversationId == conversation?.id
        ? state.error
        : null;
    final pending = conversation != null && state.pendingId == conversation.id;

    return SafeArea(
      child: ContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'AI Koçu',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Geçmiş sohbetler',
                    icon: const Icon(Icons.history),
                    onPressed: () => context.go('/coach/history'),
                  ),
                  IconButton(
                    tooltip: 'Yeni sohbet',
                    icon: const Icon(Icons.add_comment_outlined),
                    onPressed: conversation == null ? null : controller.newChat,
                  ),
                ],
              ),
            ),
            Expanded(
              child: conversation == null
                  ? _Welcome(busy: state.busy, onSelected: controller.send)
                  : _Messages(
                      conversation.messages,
                      // Sohbet değişince kaydırma baştan başlar.
                      key: ValueKey(conversation.id),
                      tail: [
                        if (pending) const _Typing(),
                        if (error != null)
                          AiErrorCard(
                            kind: error.kind,
                            message: error.message,
                            onRetry: controller.retry,
                          ),
                        if (!pending &&
                            error == null &&
                            !conversation.messages.last.fromUser &&
                            looksTruncated(conversation.messages.last.text))
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: state.busy
                                  ? null
                                  : controller.continueAnswer,
                              icon: const Icon(Icons.more_horiz),
                              label: const Text(continueLabel),
                            ),
                          ),
                        // Yanıtı hiç gelmemiş soru (uygulama kapanmış olabilir).
                        if (!pending &&
                            error == null &&
                            conversation.messages.last.fromUser)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: state.busy ? null : controller.retry,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Tekrar dene'),
                            ),
                          ),
                      ],
                    ),
            ),
            _Composer(input: _input, busy: state.busy, onSend: _send),
          ],
        ),
      ),
    );
  }
}

class _Welcome extends ConsumerWidget {
  const _Welcome({required this.busy, required this.onSelected});

  final bool busy;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final auth = ref.watch(authControllerProvider);
    final name = auth is SignedIn ? auth.user.name : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          const IconTile(icon: Icons.chat, tone: AppTone.purple, size: 64),
          const SizedBox(height: AppSpacing.lg),
          Text(
            name == null ? 'Merhaba!' : 'Merhaba, $name!',
            style: text.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Ben yazılım öğrenme koçunum. Seviyene ve yol haritana göre '
            'yardımcı olurum.',
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final suggestion in coachSuggestions)
                ActionChip(
                  label: Text(suggestion),
                  onPressed: busy ? null : () => onSelected(suggestion),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Messages extends StatefulWidget {
  const _Messages(this.messages, {super.key, required this.tail});

  final List<ChatMessage> messages;

  /// Son mesajın altında duranlar.
  final List<Widget> tail;

  @override
  State<_Messages> createState() => _MessagesState();
}

class _MessagesState extends State<_Messages> {
  final _scroll = ScrollController();

  /// Son mesaj koçunsa onun balonu.
  final _answer = GlobalKey();

  @override
  void didUpdateWidget(_Messages old) {
    super.didUpdateWidget(old);
    if (widget.messages.length <= old.messages.length) return;
    final answered = !widget.messages.last.fromUser;
    // Önce en alta inilir ki yeni mesaj çizilsin.
    _afterFrame(() {
      if (_scroll.offset != 0) _scroll.jumpTo(0);
      if (answered) _afterFrame(_showAnswerStart);
    });
  }

  void _afterFrame(VoidCallback action) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) action();
      })
      ..scheduleFrame();
  }

  /// Ekrana sığmayan yanıt baştan okunsun. Kısa yanıtta liste en altta kalır,
  /// çünkü daha aşağısı yoktur.
  void _showAnswerStart() {
    final bubble = _answer.currentContext;
    // Ters listede 1.0, balonun üstünü görünümün üstüne getirir.
    if (bubble != null) Scrollable.ensureVisible(bubble, alignment: 1);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.messages;
    final items = [
      for (final (i, m) in messages.indexed)
        i == messages.length - 1 && !m.fromUser
            ? KeyedSubtree(key: _answer, child: _Bubble(m))
            : _Bubble(m),
      ...widget.tail,
    ];
    return SelectionArea(
      // Ters liste: yeni mesaj gelince en altta kalır.
      child: ListView.builder(
        controller: _scroll,
        reverse: true,
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: items.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: items[items.length - 1 - i],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final user = message.fromUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: user ? 0.85 : 1,
        alignment: user ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: user ? Alignment.centerRight : Alignment.centerLeft,
          child: Semantics(
            container: true,
            label: user ? 'Sen' : 'Koç',
            child: Container(
              key: ValueKey(user ? 'user-bubble' : 'coach-bubble'),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: user ? context.colors.hero : context.colors.surface,
                border: user ? null : Border.all(color: context.colors.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: user
                  ? Text(
                      message.text,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: context.colors.onHero,
                      ),
                    )
                  : MarkdownView(message.text),
            ),
          ),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Semantics(
      liveRegion: true,
      child: Text('Koç yazıyor…', style: Theme.of(context).textTheme.bodySmall),
    ),
  );
}

/// Yazı alanı. Enter gönderir, Shift+Enter yeni satır açar.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.input,
    required this.busy,
    required this.onSend,
  });

  final TextEditingController input;
  final bool busy;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.enter): onSend,
                    const SingleActivator(LogicalKeyboardKey.numpadEnter):
                        onSend,
                  },
                  child: TextField(
                    key: const ValueKey('chat-input'),
                    controller: input,
                    minLines: 1,
                    maxLines: 5,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(maxInputLength),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Koça bir şey sor…',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              ValueListenableBuilder(
                valueListenable: input,
                builder: (_, value, _) => IconButton.filled(
                  tooltip: 'Gönder',
                  icon: const Icon(Icons.send),
                  onPressed: busy || value.text.trim().isEmpty ? null : onSend,
                ),
              ),
            ],
          ),
          Text(
            'Yanıtlar hatalı olabilir. Parola veya anahtar paylaşma.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
