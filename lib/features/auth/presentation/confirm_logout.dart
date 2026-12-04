import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/confirm_dialog.dart';
import 'auth_controller.dart';

/// Onay alıp oturumu kapatır.
Future<void> confirmLogout(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(authControllerProvider.notifier);
  final confirmed = await confirmDelete(
    context,
    title: 'Çıkış yapılsın mı?',
    message: 'Tekrar kullanmak için giriş yapman gerekecek.',
    confirmLabel: 'Çıkış Yap',
  );
  if (confirmed) await controller.logout();
}
