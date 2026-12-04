import 'dart:math';

import 'package:codeatlas_mobile/core/theme/app_theme.dart';
import 'package:codeatlas_mobile/features/algorithms/data/simulation.dart';
import 'package:codeatlas_mobile/features/algorithms/presentation/simulator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('yalnızca arama ve Selection Sort konularında simülasyon var', () {
    expect(
      SimulationKind.forTitle('Binary Search'),
      SimulationKind.binarySearch,
    );
    expect(
      SimulationKind.forTitle('Dizide doğrusal arama'),
      SimulationKind.linearSearch,
    );
    expect(
      SimulationKind.forTitle('Selection Sort'),
      SimulationKind.selectionSort,
    );
    for (final title in ['Merge Sort', 'BFS ve DFS', 'Recursion']) {
      expect(SimulationKind.forTitle(title), isNull, reason: title);
    }
  });

  test('Selection Sort diziyi sıralar ve girdiyi değiştirmez', () {
    final input = [5, 2, 9, 1];
    final steps = buildSimulation(SimulationKind.selectionSort, input).steps;
    expect(input, [5, 2, 9, 1]);
    expect(steps.last.values, [1, 2, 5, 9]);
    expect(steps.last.done, {0, 1, 2, 3});
    expect(steps.first.compared, isEmpty);
    expect(steps.firstWhere((s) => s.swapped.isNotEmpty).swapped, {0, 3});
  });

  test('doğrusal arama sırayla bakar', () {
    final found = buildSimulation(SimulationKind.linearSearch, [
      4,
      8,
      6,
    ], target: 8).steps;
    expect(found[1].compared, {0});
    expect(found.last.done, {1});

    final missing = buildSimulation(SimulationKind.linearSearch, [
      4,
      8,
    ], target: 5).steps;
    expect(missing.last.message, '5 dizide yok.');
    expect(missing.last.excluded, {0, 1});
  });

  test('Binary Search aralığı daraltır', () {
    const values = [1, 3, 5, 7, 9, 11, 13];
    final found = buildSimulation(
      SimulationKind.binarySearch,
      values,
      target: 11,
    ).steps;
    expect(found[1].compared, {3});
    expect(found.last.done, {5});
    expect(found.last.excluded, {0, 1, 2, 3});

    final missing = buildSimulation(
      SimulationKind.binarySearch,
      values,
      target: 4,
    ).steps;
    expect(missing.last.message, '4 dizide yok.');
    expect(missing.last.excluded.length, values.length);
  });

  test('rastgele dizi: 8 farklı değer, ikili aramada sıralı', () {
    for (var seed = 0; seed < 30; seed++) {
      final values = randomSimulation(
        SimulationKind.binarySearch,
        Random(seed),
      ).steps.first.values;
      expect(values.toSet().length, simulationSize);
      expect(values, [...values]..sort());
    }
  });

  testWidgets('adım, oynat/durdur, hız ve yeni dizi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AlgorithmSimulator(
            kind: SimulationKind.selectionSort,
            random: Random(3),
          ),
        ),
      ),
    );
    Finder step(int n) => find.textContaining('Adım $n / ');
    bool enabled(String tooltip) =>
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip(tooltip),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed !=
        null;
    List<double> heights() => [
      for (var i = 0; i < simulationSize; i++)
        tester.getSize(find.byKey(ValueKey('bar-$i'))).height,
    ];

    expect(step(1), findsOneWidget);
    expect(enabled('Önceki adım'), isFalse);
    await tester.tap(find.byTooltip('Sonraki adım'));
    await tester.pumpAndSettle();
    expect(step(2), findsOneWidget);
    await tester.tap(find.byTooltip('Önceki adım'));
    await tester.pumpAndSettle();
    expect(step(1), findsOneWidget);

    await tester.tap(find.byTooltip('Oynat'));
    await tester.pump(simulationSpeeds['Normal']!);
    await tester.pump(simulationSpeeds['Normal']!);
    expect(step(3), findsOneWidget);
    await tester.tap(find.byTooltip('Durdur'));
    await tester.pump(const Duration(seconds: 5));
    expect(step(3), findsOneWidget);

    await tester.tap(find.text('Hızlı'));
    await tester.tap(find.byTooltip('Oynat'));
    await tester.pump(simulationSpeeds['Hızlı']!);
    expect(step(4), findsOneWidget);
    // Sona gelince kendiliğinden durur.
    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    expect(find.text('Dizi sıralandı.'), findsOneWidget);
    expect(find.byTooltip('Oynat'), findsOneWidget);
    expect(enabled('Sonraki adım'), isFalse);

    final sorted = heights();
    expect(sorted, [...sorted]..sort());
    await tester.tap(find.text('Yeni dizi'));
    await tester.pumpAndSettle();
    expect(step(1), findsOneWidget);
    expect(heights(), isNot(sorted));
  });
}
