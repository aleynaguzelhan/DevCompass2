import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import 'chat_controller.dart';

/// Sohbette ve AI panellerinde ortak hata kartı.
class AiErrorCard extends StatelessWidget {
  const AiErrorCard({
    super.key,
    required this.kind,
    required this.message,
    required this.onRetry,
  });

  final CoachErrorKind kind;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, body) = switch (kind) {
      CoachErrorKind.notConfigured => (
        'AI koçu henüz yapılandırılmadı',
        'Sunucuda yapay zekâ anahtarı ve modeli tanımlanınca koç yanıt '
            'verebilir.',
      ),
      CoachErrorKind.missingPreferences => ('Eksik bilgi', message),
      CoachErrorKind.failed => ('Yanıt alınamadı', message),
    };
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(body),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (kind == CoachErrorKind.missingPreferences) ...[
                  // Alan seçimi de hedef ve haftalık süreyi sorar.
                  TextButton(
                    onPressed: () => context.go('/explore'),
                    child: const Text('Yol haritası seç'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/preferences'),
                    child: const Text('Tercihleri Düzenle'),
                  ),
                ],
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
