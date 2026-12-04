import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../../explore/data/terms_repository.dart';

class TermScreen extends ConsumerWidget {
  const TermScreen({super.key, required this.termId});

  final int? termId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final term = ref
        .watch(termsProvider)
        .whenData((list) => list.where((t) => t.id == termId).firstOrNull);

    return PageScaffold(
      title: term.value?.name ?? 'Terim',
      children: [
        AsyncSection<Term?>(
          value: term,
          onRetry: () => ref.invalidate(termsProvider),
          loading: const Skeleton(height: 240),
          isEmpty: (value) => value == null,
          emptyMessage: 'Bu terim bulunamadı.',
          builder: (value) => _TermBody(value!),
        ),
      ],
    );
  }
}

class _TermBody extends StatelessWidget {
  const _TermBody(this.term);

  final Term term;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    Widget section(String title, String? value) => value == null
        ? const SizedBox.shrink()
        : DetailSection(
            title: title,
            child: Text(value, style: style),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (term.category != null) PillBadge(label: term.category!),
            if (term.level != null) LevelBadge(term.level!),
            if (term.area != null)
              PillBadge(label: term.area!, tone: AppTone.orange),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        section('Tanım', term.definition),
        if (term.example != null)
          DetailSection(title: 'Örnek', child: CodeBlock(term.example!)),
        section('Benzetme', term.analogy),
        section('Teknik açıklama', term.technical),
        section('Kullanım alanı', term.usage),
        section('Yaygın yanlış anlama', term.misconception),
        section('Adım adım', term.walkthrough),
        section('Kendini dene', term.practice),
      ],
    );
  }
}
