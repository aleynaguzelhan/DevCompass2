import 'package:codeatlas_mobile/features/algorithms/data/algorithm_repository.dart';

const binaryTopic = AlgorithmTopic(
  id: 1,
  title: 'Binary Search',
  language: 'Java',
  category: 'Arama',
  level: 'Başlangıç',
  description: 'Aralığı her adımda yarıya indirir.',
  logic: 'Ortayı hesapla; uygun yarıya geç.',
  example: 'int orta = sol + (sag - sol) / 2;',
  timeComplexity: 'O(log n)',
  spaceComplexity: 'O(1)',
);

const mergeTopic = AlgorithmTopic(
  id: 2,
  title: 'Merge Sort',
  language: 'Ortak',
  category: 'Sıralama',
  level: 'Orta',
  description: 'Böl ve yönet sıralaması.',
  logic: 'Diziyi yarıya böl ve birleştir.',
  example: '[5, 2] → [2, 5].',
);

const sampleExercise = AlgorithmExercise(
  id: 7,
  title: 'Sıralı dizide ara',
  problem: 'Hedefin indeksini döndür.',
  sample: '[1,4,7], hedef=7 → 2',
  constraints: 'Dizi sıralıdır.',
  hint: 'Sınırları takip et.',
  testScenarios: 'Boş dizi.',
  difficulty: 'Kolay',
);

typedef SavedAnswer = ({int id, String answer, bool completed});

class FakeAlgorithmRepository implements AlgorithmRepository {
  Future<List<String>> Function() onLanguages = () async => [
    'Java',
    'Python',
    'JavaScript',
  ];
  Future<List<AlgorithmTopic>> Function() onTopics = () async => [
    binaryTopic,
    mergeTopic,
  ];
  Map<int, List<AlgorithmExercise>> exercisesByTopic = {
    1: [sampleExercise],
  };
  Future<List<ExerciseResult>> Function() onResults = () async => [];
  Future<void> Function() onSubmit = () async {};
  final saved = <SavedAnswer>[];

  @override
  Future<List<String>> languages() => onLanguages();

  @override
  Future<List<AlgorithmTopic>> topics() => onTopics();

  @override
  Future<List<AlgorithmExercise>> exercises(
    int topicId, {
    bool withSolution = false,
  }) async => [
    for (final e in exercisesByTopic[topicId] ?? const <AlgorithmExercise>[])
      AlgorithmExercise(
        id: e.id,
        title: e.title,
        problem: e.problem,
        sample: e.sample,
        constraints: e.constraints,
        hint: e.hint,
        testScenarios: e.testScenarios,
        difficulty: e.difficulty,
        solution: withSolution ? 'İkili arama kullan.' : null,
      ),
  ];

  @override
  Future<List<AlgorithmExercise>> allExercises() async => [
    for (final list in exercisesByTopic.values) ...list,
  ];

  @override
  Future<List<ExerciseResult>> results() => onResults();

  @override
  Future<ExerciseResult> submit(
    int exerciseId, {
    required String answer,
    required bool completed,
  }) async {
    await onSubmit();
    saved.add((id: exerciseId, answer: answer, completed: completed));
    final result = ExerciseResult(
      exerciseId: exerciseId,
      answer: answer,
      completed: completed,
      attempts: saved.length,
    );
    onResults = () async => [result];
    return result;
  }
}
