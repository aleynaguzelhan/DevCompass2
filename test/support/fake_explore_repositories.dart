import 'package:codeatlas_mobile/features/explore/data/terms_repository.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';

const sampleTerm = Term(
  id: 1,
  name: 'API',
  definition: 'Yazılımların birbiriyle konuşma kuralları.',
  category: 'Web',
  level: 'Başlangıç',
);

class FakeTermsRepository implements TermsRepository {
  Future<List<Term>> Function() onTerms = () async => [sampleTerm];

  @override
  Future<List<Term>> terms() => onTerms();
}

typedef SavedSelection = ({
  int areaId,
  String level,
  String goal,
  int weeklyMinutes,
});

class FakePreferencesRepository implements PreferencesRepository {
  UserPreferences current = const UserPreferences();
  Future<void> Function() onSave = () async {};
  final saved = <SavedSelection>[];

  final updated = <UserPreferences>[];

  @override
  Future<UserPreferences> load() async => current;

  @override
  Future<void> update({
    required String level,
    required String goal,
    required int weeklyMinutes,
    required String? educationStage,
    required List<String> knownLanguages,
    required List<String> previousTopics,
  }) async {
    await onSave();
    current = UserPreferences(
      level: level,
      goal: goal,
      weeklyMinutes: weeklyMinutes,
      educationStage: educationStage,
      knownLanguages: knownLanguages,
      previousTopics: previousTopics,
      activeAreaId: current.activeAreaId,
    );
    updated.add(current);
  }

  @override
  Future<void> selectArea({
    required int areaId,
    required String level,
    required String goal,
    required int weeklyMinutes,
  }) async {
    saved.add((
      areaId: areaId,
      level: level,
      goal: goal,
      weeklyMinutes: weeklyMinutes,
    ));
    await onSave();
  }
}
