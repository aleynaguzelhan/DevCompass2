import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/chat_models.dart';
import '../data/prompt_builder.dart';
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
                      tail: [
                        if (pending) const _Typing(),
                        if (error != null)
                          _ErrorCard(error, onRetry: controller.retry),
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

class _Messages extends StatelessWidget {
  const _Messages(this.messages, {required this.tail});

  final List<ChatMessage> messages;

  /// Son mesajın altında duranlar.
  final List<Widget> tail;

  @override
  Widget build(BuildContext context) {
    final items = [for (final m in messages) _Bubble(m), ...tail];
    return SelectionArea(
      // Ters liste: yeni mesaj gelince en altta kalır.
      child: ListView.builder(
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

class _ErrorCard extends ConsumerWidget {
  const _ErrorCard(this.error, {required this.onRetry});

  final CoachError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final (title, message) = switch (error.kind) {
      CoachErrorKind.notConfigured => (
        'AI koçu henüz yapılandırılmadı',
        'Sunucuda yapay zekâ anahtarı ve modeli tanımlanınca koç yanıt '
            'verebilir.',
      ),
      CoachErrorKind.missingPreferences => ('Eksik bilgi', error.message),
      CoachErrorKind.failed => ('Yanıt alınamadı', error.message),
    };
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(message),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (error.kind == CoachErrorKind.missingPreferences)
                  // Alan seçimi de hedef ve haftalık süreyi sorar.
                  TextButton(
                    onPressed: () => context.go('/explore'),
                    child: const Text('Yol haritası seç'),
                  ),
                if (error.kind == CoachErrorKind.missingPreferences)
                  TextButton(
                    onPressed: () => context.push('/preferences'),
                    child: const Text('Tercihleri Düzenle'),
                  ),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tekrar dene'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
