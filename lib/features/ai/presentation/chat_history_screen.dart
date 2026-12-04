import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../data/chat_models.dart';
import 'chat_controller.dart';

class ChatHistoryScreen extends ConsumerWidget {
  const ChatHistoryScreen({super.key});

  static String _date(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(time.day)}.${two(time.month)}.${time.year} '
        '${two(time.hour)}:${two(time.minute)}';
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Conversation conversation,
  ) async {
    final controller = ref.read(chatControllerProvider.notifier);
    final confirmed = await confirmDelete(
      context,
      title: 'Sohbet silinsin mi?',
      message: conversation.title,
    );
    if (confirmed) await controller.delete(conversation.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(
      chatControllerProvider.select((s) => s.conversations),
    );
    final text = Theme.of(context).textTheme;

    void openChat(VoidCallback select) {
      select();
      context.go('/coach');
    }

    return PageScaffold(
      title: 'Geçmiş sohbetler',
      children: [
        FilledButton.icon(
          onPressed: () =>
              openChat(ref.read(chatControllerProvider.notifier).newChat),
          icon: const Icon(Icons.add),
          label: const Text('Yeni sohbet'),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (conversations.isEmpty) const Text('Henüz sohbetin yok.'),
        for (final conversation in conversations)
          Padding(
            key: ValueKey('chat-${conversation.id}'),
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: AppCard(
              onTap: () => openChat(
                () => ref
                    .read(chatControllerProvider.notifier)
                    .open(conversation.id),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(conversation.title, style: text.titleSmall),
                        Text(
                          _date(conversation.updatedAt),
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sohbeti sil',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, ref, conversation),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text('Sohbetler yalnızca bu cihazda saklanır.', style: text.bodySmall),
      ],
    );
  }
}
