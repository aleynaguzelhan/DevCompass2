import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/code_block.dart';

/// Koç yanıtları için küçük bir Markdown görüntüleyici: başlık, liste, alıntı,
/// ayraç, kod bloğu, `kod`, **kalın**, *eğik*.
///
/// Paket yerine elle yazılmasının nedeni: modelin yazdığı hiçbir şey
/// tıklanabilir olmasın ve resim adresleri indirilmesin.

const unverifiedLinkWarning = '⚠ doğrulanmamış bağlantı';

/// `http://…`, `www.…` ve yol içeren alan adları (`site.com/sayfa`).
/// `java.io` gibi paket adları bağlantı sayılmaz.
final linkPattern = RegExp(
  r'(?:https?://|www\.)[^\s<>()\[\]`"]+[^\s<>()\[\]`".,;:!?*]'
  r'|\b(?:[a-z0-9-]+\.)+(?:com|org|net|io|dev|edu|gov|app|ai|tr)/'
  r'[^\s<>()\[\]`"]*',
  caseSensitive: false,
);

/// `[yazı](adres)` ve `![yazı](adres)`.
final _markdownLink = RegExp(r'!?\[([^\]]*)\]\(\s*([^)\s]+)[^)]*\)');

/// Bağlantı yazımlarını düz metne çevirir ve her adresin yanına uyarı koyar.
String markLinks(String text) {
  final flat = text.replaceAllMapped(_markdownLink, (m) {
    final label = m[1]!.trim();
    final url = m[2]!;
    return label.isEmpty || label == url ? url : '$label: $url';
  });
  return flat.replaceAllMapped(
    linkPattern,
    (m) => '${m[0]} ($unverifiedLinkWarning)',
  );
}

enum BlockKind { paragraph, heading, bullet, numbered, quote, code, rule }

class Block {
  const Block(this.kind, [this.text = '', this.level = 0, this.marker = '']);

  final BlockKind kind;
  final String text;

  /// Başlık düzeyi ya da liste girintisi.
  final int level;
  final String marker;
}

final _fence = RegExp(r'^\s*(```|~~~)');
final _heading = RegExp(r'^\s{0,3}(#{1,6})\s+(.*)$');
final _bullet = RegExp(r'^(\s*)[-*+]\s+(.*)$');
final _numbered = RegExp(r'^(\s*)(\d{1,3})[.)]\s+(.*)$');
final _rule = RegExp(r'^\s*([-*_])(\s*\1){2,}\s*$');
final _quote = RegExp(r'^\s*>\s?(.*)$');

List<Block> parseMarkdown(String source) {
  final blocks = <Block>[];
  final paragraph = <String>[];
  void flush() {
    if (paragraph.isEmpty) return;
    blocks.add(Block(BlockKind.paragraph, paragraph.join('\n')));
    paragraph.clear();
  }

  final lines = source.replaceAll('\r\n', '\n').split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final fence = _fence.firstMatch(line);
    if (fence != null) {
      flush();
      final code = <String>[];
      // Kapanmayan blok sona kadar kod sayılır.
      for (i++; i < lines.length; i++) {
        if (lines[i].trim().startsWith(fence[1]!)) break;
        code.add(lines[i]);
      }
      blocks.add(Block(BlockKind.code, code.join('\n')));
      continue;
    }
    RegExpMatch? match;
    if (line.trim().isEmpty) {
      flush();
    } else if (_rule.hasMatch(line)) {
      flush();
      blocks.add(const Block(BlockKind.rule));
    } else if ((match = _heading.firstMatch(line)) != null) {
      flush();
      blocks.add(Block(BlockKind.heading, match![2]!, match[1]!.length));
    } else if ((match = _bullet.firstMatch(line)) != null) {
      flush();
      blocks.add(
        Block(BlockKind.bullet, match![2]!, match[1]!.length ~/ 2, '•'),
      );
    } else if ((match = _numbered.firstMatch(line)) != null) {
      flush();
      blocks.add(
        Block(
          BlockKind.numbered,
          match![3]!,
          match[1]!.length ~/ 2,
          '${match[2]}.',
        ),
      );
    } else if ((match = _quote.firstMatch(line)) != null) {
      flush();
      blocks.add(Block(BlockKind.quote, match![1]!));
    } else {
      paragraph.add(line.trim());
    }
  }
  flush();
  return blocks;
}

/// 1: `kod`, 2: **kalın**, 3: __kalın__, 4: *eğik*. Kalın ve eğiğin içi
/// yeniden ayrıştırılır; kod parçasındaki * işaretleri biçimi kapatmaz.
final _inline = RegExp(
  r'`([^`]+)`'
  r'|\*\*((?:`[^`]*`|(?!\*\*(?!\*))[^`])+)\*\*(?!\*)'
  r'|__((?:`[^`]*`|(?!__)[^`])+)__'
  r'|\*(?![\s*])((?:`[^`]*`|\*\*(?:`[^`]*`|[^*`])+\*\*|[^*`])+?)\*(?!\*)',
);

/// Satır içi biçimler. Adresler düz metindir ve uyarı eklenir.
List<TextSpan> inlineSpans(BuildContext context, String text) => _spans(
  markLinks(text),
  TextStyle(
    fontFamily: 'monospace',
    backgroundColor: context.colors.background,
  ),
);

List<TextSpan> _spans(String text, TextStyle code) {
  final links = linkPattern.allMatches(text).toList();
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in _inline.allMatches(text)) {
    // Adresin içindeki _ ve * biçim sayılmaz.
    if (links.any((link) => m.start >= link.start && m.start < link.end)) {
      continue;
    }
    spans.add(TextSpan(text: text.substring(last, m.start)));
    if (m[1] != null) {
      spans.add(TextSpan(text: m[1], style: code));
    } else {
      spans.add(
        TextSpan(
          style: m[4] != null
              ? const TextStyle(fontStyle: FontStyle.italic)
              : const TextStyle(fontWeight: FontWeight.w700),
          children: _spans(m[2] ?? m[3] ?? m[4]!, code),
        ),
      );
    }
    last = m.end;
  }
  spans.add(TextSpan(text: text.substring(last)));
  return spans;
}

class MarkdownView extends StatelessWidget {
  const MarkdownView(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    Widget rich(String text, [TextStyle? style]) => Text.rich(
      TextSpan(children: inlineSpans(context, text)),
      style: style ?? theme.bodyLarge,
    );

    Widget block(Block b) => switch (b.kind) {
      BlockKind.paragraph => rich(b.text),
      BlockKind.heading => rich(
        b.text,
        b.level <= 2 ? theme.titleMedium : theme.titleSmall,
      ),
      BlockKind.bullet || BlockKind.numbered => Padding(
        padding: EdgeInsets.only(left: AppSpacing.lg * b.level.clamp(0, 3)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${b.marker} ', style: theme.bodyLarge),
            Expanded(child: rich(b.text)),
          ],
        ),
      ),
      BlockKind.quote => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: context.colors.border, width: 3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm),
          child: rich(b.text, theme.bodySmall),
        ),
      ),
      BlockKind.code => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CodeBlock(b.text),
          if (linkPattern.hasMatch(b.text))
            Text('$unverifiedLinkWarning (kod içinde)', style: theme.bodySmall),
        ],
      ),
      BlockKind.rule => const Divider(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, b) in parseMarkdown(source).indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.sm),
            child: block(b),
          ),
      ],
    );
  }
}
