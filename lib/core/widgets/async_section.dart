import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// Bir bölümün yükleniyor, hata, boş ve veri durumlarını yönetir.
class AsyncSection<T> extends StatelessWidget {
  const AsyncSection({
    super.key,
    required this.value,
    required this.onRetry,
    required this.loading,
    required this.builder,
    this.isEmpty,
    this.emptyMessage = 'Henüz içerik yok.',
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget loading;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return value.when(
      // "Tekrar Dene" sonrasında eski hata yerine iskelet görünsün.
      skipLoadingOnRefresh: !value.hasError,
      loading: () => loading,
      error: (error, _) => _MessageCard(
        message: error is ApiException
            ? error.message
            : 'Bu bölüm yüklenemedi.',
        onRetry: onRetry,
      ),
      data: (data) => (isEmpty?.call(data) ?? false)
          ? _MessageCard(message: emptyMessage)
          : builder(data),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Tekrar Dene')),
            ],
          ],
        ),
      ),
    );
  }
}
