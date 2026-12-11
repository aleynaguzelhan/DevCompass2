import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/core/widgets/progress_bar.dart';
import 'package:codeatlas_mobile/core/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('ProgressBar değeri 0-1 aralığına sınırlar', (tester) async {
    for (final (input, expected) in [(-1.0, 0.0), (0.5, 0.5), (3.0, 1.0)]) {
      await tester.pumpWidget(host(ProgressBar(value: input)));
      final box = tester.widget<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(box.widthFactor, expected);
    }
  });

  testWidgets('SectionHeader bağlantıyı yalnızca eylem varsa gösterir', (
    tester,
  ) async {
    await tester.pumpWidget(host(const SectionHeader(title: 'Başlık')));
    expect(find.text('Tümünü Gör'), findsNothing);

    var taps = 0;
    await tester.pumpWidget(
      host(SectionHeader(title: 'Başlık', onSeeAll: () => taps++)),
    );
    await tester.tap(find.text('Tümünü Gör'));
    expect(taps, 1);
  });
}
