import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';
import '../data/onboarding_repository.dart';

const _pages = [
  (
    icon: Icons.map_outlined,
    tone: AppTone.blue,
    title: 'Yolunu keşfet',
    text:
        'Yazılım alanlarını incele ve sana uygun öğrenme yol haritasını '
        'adım adım takip et.',
  ),
  (
    icon: Icons.bar_chart,
    tone: AppTone.teal,
    title: 'İlerlemeni takip et',
    text:
        'Tamamladığın konuları işaretle, nerede olduğunu ve sırada ne '
        'olduğunu gör.',
  ),
  (
    icon: Icons.chat_outlined,
    tone: AppTone.purple,
    title: 'AI koçuna sor',
    text:
        'Takıldığın konularda sorularını sor, kendi başına öğrenmen için '
        'yönlendirme al.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  /// Ayarlardan yeniden açıldıysa bitince geldiği sayfaya döner.
  final bool replay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page == _pages.length - 1;

  void _next() {
    if (_isLast && widget.replay) {
      context.pop();
    } else if (_isLast) {
      // Yönlendirici bu değişikliği görüp giriş ekranına geçer.
      ref.read(onboardingSeenProvider.notifier).markSeen();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: widget.replay ? AppBar(leading: const CloseButton()) : null,
      body: SafeArea(
        child: ContentFrame(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    for (final page in _pages)
                      Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          child: Column(
                            children: [
                              IconTile(
                                icon: page.icon,
                                tone: page.tone,
                                size: 112,
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                              Text(
                                page.title,
                                style: text.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                page.text,
                                style: text.bodyLarge?.copyWith(
                                  color: context.colors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Semantics(
                label: 'Sayfa ${_page + 1} / ${_pages.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: i == _page
                              ? context.colors.primary
                              : context.colors.progressTrack,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxFormWidth,
                  ),
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(
                      !_isLast
                          ? 'İleri'
                          : widget.replay
                          ? 'Kapat'
                          : 'Başla',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
