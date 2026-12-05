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

  testWidgets('iç içe biçimler', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );

    /// Her yazı parçası ve üstlerinden gelen biçimler.
    List<(String, String)> styled(String source) {
      final result = <(String, String)>[];
      void walk(InlineSpan span, Set<String> marks) {
        span as TextSpan;
        final all = {
          ...marks,
          if (span.style?.fontWeight == FontWeight.w700) 'kalın',
          if (span.style?.fontStyle == FontStyle.italic) 'eğik',
          if (span.style?.fontFamily == 'monospace') 'kod',
        };
        if (span.text?.isNotEmpty ?? false) {
          result.add((span.text!, (all.toList()..sort()).join('+')));
        }
        for (final child in span.children ?? const <InlineSpan>[]) {
          walk(child, all);
        }
      }

      walk(TextSpan(children: inlineSpans(context, source)), {});
      return result;
    }

    expect(styled('*önce `new` yaz*'), [
      ('önce ', 'eğik'),
      ('new', 'eğik+kod'),
      (' yaz', 'eğik'),
    ]);
    expect(styled('**`void` metodu**'), [
      ('void', 'kalın+kod'),
      (' metodu', 'kalın'),
    ]);
    expect(styled('__a `b` c__').map((s) => s.$2), [
      'kalın',
      'kalın+kod',
      'kalın',
    ]);
    expect(styled('**a *b `c`***'), [
      ('a ', 'kalın'),
      ('b ', 'eğik+kalın'),
      ('c', 'eğik+kalın+kod'),
    ]);
    expect(styled('*a **b** c*'), [
      ('a ', 'eğik'),
      ('b', 'eğik+kalın'),
      (' c', 'eğik'),
    ]);
    expect(styled('***x***'), [('x', 'eğik+kalın')]);
    // Kodun içindeki yıldızlar biçim değildir.
    expect(styled('**`a**b`** ve `*p`'), [
      ('a**b', 'kalın+kod'),
      (' ve ', ''),
      ('*p', 'kod'),
    ]);
    expect(styled('2 * 3 * 4'), [('2 * 3 * 4', '')]);
    expect(styled('**iki** ayrı **kalın**'), [
      ('iki', 'kalın'),
      (' ayrı ', ''),
      ('kalın', 'kalın'),
    ]);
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
