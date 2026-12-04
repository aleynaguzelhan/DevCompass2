import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/core/widgets/code_block.dart';
import 'package:codeatlas_mobile/features/ai/presentation/markdown_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, String source) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: SingleChildScrollView(child: MarkdownView(source))),
  ),
);

/// Ekrandaki bütün düz yazı.
String _allText(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((w) => w.text.toPlainText())
    .join('\n');

void main() {
  test('bloklar ayrıştırılır', () {
    final blocks = parseMarkdown(
      '## Başlık\n\nbir\niki\n- a\n  - b\n2. c\n> d\n---\n```java\nint x;\n\n'
      'x++;\n```\nson',
    );
    expect(blocks.map((b) => b.kind), [
      BlockKind.heading,
      BlockKind.paragraph,
      BlockKind.bullet,
      BlockKind.bullet,
      BlockKind.numbered,
      BlockKind.quote,
      BlockKind.rule,
      BlockKind.code,
      BlockKind.paragraph,
    ]);
    expect(blocks[1].text, 'bir\niki');
    expect(blocks[3].level, 1);
    expect(blocks[4].marker, '2.');
    expect(blocks[7].text, 'int x;\n\nx++;');
  });

  test('kapanmayan kod bloğu sona kadar koddur', () {
    final block = parseMarkdown('```\n# yorum').single;
    expect((block.kind, block.text), (BlockKind.code, '# yorum'));
  });

  test('adreslerin yanına uyarı konur', () {
    const mark = '($unverifiedLinkWarning)';
    expect(
      markLinks('Bak: https://example.com/a_b.'),
      'Bak: https://example.com/a_b $mark.',
    );
    expect(markLinks('www.example.org'), 'www.example.org $mark');
    expect(markLinks('spring.io/guides oku'), 'spring.io/guides $mark oku');
    expect(
      markLinks('[Belge](https://example.com)'),
      'Belge: https://example.com $mark',
    );
    expect(
      markLinks('![resim](https://example.com/x.png)'),
      'resim: https://example.com/x.png $mark',
    );
    for (final plain in ['import java.io.File;', 'System.out.println', 'a/b']) {
      expect(markLinks(plain), plain);
    }
  });

  testWidgets('biçimler görünür, bağlantı tıklanamaz', (tester) async {
    await _pump(
      tester,
      '# Konu\n\n**kalın** ve `kod` ve *eğik*\n\n- madde\n\n'
      '[Rehber](https://example.com/__x__) ![g](http://example.com/p.png)',
    );
    final text = _allText(tester);
    expect(text, contains('Konu'));
    expect(text, contains('kalın ve kod ve eğik'));
    expect(text, isNot(contains('**')));
    // Adresteki alt çizgiler korunur.
    expect(text, contains('https://example.com/__x__'));
    expect(unverifiedLinkWarning.allMatches(text), hasLength(2));
    expect(find.byType(Image), findsNothing);
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      rich.text.visitChildren((span) {
        expect((span as TextSpan).recognizer, isNot(isA<GestureRecognizer>()));
        return true;
      });
    }
  });

  testWidgets('kod bloğunda kopyala düğmesi ve adres uyarısı', (tester) async {
    await _pump(tester, '```\ncurl https://example.com/x\n```');
    expect(find.byType(CodeBlock), findsOneWidget);
    expect(find.byTooltip('Kodu kopyala'), findsOneWidget);
    expect(find.text('$unverifiedLinkWarning (kod içinde)'), findsOneWidget);
  });
}
