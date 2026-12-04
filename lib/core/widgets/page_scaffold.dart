import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'content_frame.dart';

/// Sekmelerin üzerine açılan sayfa: geri butonu, başlık ve ortalanmış içerik.
class PageScaffold extends StatelessWidget {
  const PageScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        // Aşağıdaki durum (yazılan cevap, simülasyon) kaydırınca kaybolmasın
        // diye tembel liste kullanılmaz.
        child: SingleChildScrollView(
          child: ContentFrame(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.lg),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
