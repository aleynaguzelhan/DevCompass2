// Arama ve sıralama simülasyonlarının adımları. Tamamen istemcide üretilir.
import 'dart:math';

/// Simülasyonu olan algoritmalar. Backend'de bulunan arama/sıralama konuları.
enum SimulationKind {
  linearSearch,
  binarySearch,
  selectionSort;

  bool get isSearch => this != selectionSort;

  /// Konu başlığına göre simülasyon; yoksa `null`.
  static SimulationKind? forTitle(String title) {
    final text = title.toLowerCase();
    if (text.contains('binary search')) return binarySearch;
    if (text.contains('doğrusal arama') || text.contains('linear search')) {
      return linearSearch;
    }
    if (text.contains('selection sort')) return selectionSort;
    return null;
  }
}

/// Ekranda gösterilen tek bir an.
class SimStep {
  const SimStep({
    required this.values,
    required this.message,
    this.compared = const {},
    this.swapped = const {},
    this.done = const {},
    this.excluded = const {},
  });

  final List<int> values;
  final String message;

  /// Karşılaştırılan indeksler.
  final Set<int> compared;

  /// Bu adımda yer değiştiren indeksler.
  final Set<int> swapped;

  /// Yerine oturan ya da bulunan indeksler.
  final Set<int> done;

  /// Arama aralığı dışında kalan indeksler.
  final Set<int> excluded;
}

/// Bir simülasyonun girdisi ve adımları.
class ArraySimulation {
  const ArraySimulation({required this.steps, this.target});

  final List<SimStep> steps;

  /// Aramalarda aranan değer.
  final int? target;
}

const simulationSize = 8;

/// Rastgele bir diziyle yeni simülasyon üretir.
ArraySimulation randomSimulation(SimulationKind kind, Random random) {
  final pool = <int>{};
  while (pool.length < simulationSize) {
    pool.add(5 + random.nextInt(95));
  }
  final values = pool.toList()..shuffle(random);
  if (kind == SimulationKind.binarySearch) values.sort();

  int? target;
  if (kind.isSearch) {
    // Dört denemeden birinde aranan değer dizide yoktur.
    target = values[random.nextInt(values.length)];
    if (random.nextInt(4) == 0) {
      do {
        target = 5 + random.nextInt(95);
      } while (pool.contains(target));
    }
  }
  return buildSimulation(kind, values, target: target);
}

/// Verilen dizi için adımları üretir. Binary Search sıralı dizi ister.
ArraySimulation buildSimulation(
  SimulationKind kind,
  List<int> values, {
  int? target,
}) => ArraySimulation(
  target: target,
  steps: switch (kind) {
    SimulationKind.linearSearch => _linear(values, target!),
    SimulationKind.binarySearch => _binary(values, target!),
    SimulationKind.selectionSort => _selection(values),
  },
);

List<SimStep> _linear(List<int> values, int target) {
  final steps = [
    SimStep(
      values: values,
      message: 'Aranan: $target. Baştan sona sırayla bakılacak.',
    ),
  ];
  final checked = <int>{};
  for (var i = 0; i < values.length; i++) {
    if (values[i] == target) {
      steps.add(
        SimStep(
          values: values,
          done: {i},
          excluded: {...checked},
          message: '${values[i]} = $target. ${i + 1}. sırada bulundu.',
        ),
      );
      return steps;
    }
    steps.add(
      SimStep(
        values: values,
        compared: {i},
        excluded: {...checked},
        message: '${values[i]} ≠ $target. Sonraki elemana geç.',
      ),
    );
    checked.add(i);
  }
  steps.add(
    SimStep(values: values, excluded: checked, message: '$target dizide yok.'),
  );
  return steps;
}

List<SimStep> _binary(List<int> values, int target) {
  final steps = [
    SimStep(
      values: values,
      message: 'Aranan: $target. Dizi sıralı; aralık her adımda yarıya iner.',
    ),
  ];
  var low = 0;
  var high = values.length - 1;
  Set<int> outside() => {
    for (var i = 0; i < values.length; i++)
      if (i < low || i > high) i,
  };

  while (low <= high) {
    final middle = low + (high - low) ~/ 2;
    final value = values[middle];
    if (value == target) {
      steps.add(
        SimStep(
          values: values,
          done: {middle},
          excluded: outside(),
          message: 'Ortadaki $value = $target. Bulundu.',
        ),
      );
      return steps;
    }
    steps.add(
      SimStep(
        values: values,
        compared: {middle},
        excluded: outside(),
        message: value < target
            ? 'Ortadaki $value < $target: sol yarı elenir.'
            : 'Ortadaki $value > $target: sağ yarı elenir.',
      ),
    );
    value < target ? low = middle + 1 : high = middle - 1;
  }
  steps.add(
    SimStep(
      values: values,
      excluded: outside(),
      message: '$target dizide yok.',
    ),
  );
  return steps;
}

List<SimStep> _selection(List<int> input) {
  final values = [...input];
  final steps = [
    SimStep(
      values: [...values],
      message: 'Her turda kalanların en küçüğü seçilip başa alınacak.',
    ),
  ];
  final done = <int>{};
  for (var i = 0; i < values.length - 1; i++) {
    var min = i;
    for (var j = i + 1; j < values.length; j++) {
      final smaller = values[j] < values[min];
      steps.add(
        SimStep(
          values: [...values],
          compared: {min, j},
          done: {...done},
          message: smaller
              ? '${values[j]} < ${values[min]}: yeni en küçük ${values[j]}.'
              : '${values[j]} ≥ ${values[min]}: en küçük ${values[min]} kalır.',
        ),
      );
      if (smaller) min = j;
    }
    if (min != i) {
      final held = values[i];
      values[i] = values[min];
      values[min] = held;
      steps.add(
        SimStep(
          values: [...values],
          swapped: {i, min},
          done: {...done},
          message: '${values[i]} ile $held yer değiştirdi.',
        ),
      );
    }
    done.add(i);
    steps.add(
      SimStep(
        values: [...values],
        done: {...done},
        message: '${values[i]} yerine oturdu.',
      ),
    );
  }
  steps.add(
    SimStep(
      values: [...values],
      done: {for (var i = 0; i < values.length; i++) i},
      message: 'Dizi sıralandı.',
    ),
  );
  return steps;
}
