// Backend konuya uymayan kaynaklar da döndürebiliyor. Kural docs/TASARIM.md'dedir.
import '../../home/data/home_models.dart';

const _levels = ['Başlangıç', 'Orta', 'İleri'];

/// Kaynak alanı, adı bu alanla başlamayan yol haritalarında da geçerliyse.
const _extraAreas = {
  'Backend': ['Java Programlama Dili'],
  'Frontend': ['React Geliştirme'],
  'AI/ML': ['Yapay Zekâ ve Makine Öğrenmesi', 'Python Programlama Dili'],
};

/// "Genel" kaynaklardan her alanda anlamlı olanlar.
const _everywhere = {'Git', 'GitHub'};

/// Kaynağın bu konuda gösterilip gösterilmeyeceği.
bool isRelevantResource(
  LearningResource resource, {
  required String areaName,
  required String topicTitle,
  String? topicLevel,
}) {
  // Seviye farkı iki basamaksa (Başlangıç - İleri) gizlenir.
  final wanted = _levels.indexOf(topicLevel ?? '');
  final offered = _levels.indexOf(resource.level ?? '');
  if (wanted >= 0 && offered >= 0 && (wanted - offered).abs() >= 2) {
    return false;
  }

  final technology = resource.technology;
  if (technology != null && _names(topicTitle, technology)) return true;

  final area = resource.area;
  if (area == 'Genel') return _everywhere.contains(technology);
  return matchesArea(resource, areaName);
}

/// Kaynağın alanı [areaName] yol haritasıyla uyuşuyor mu.
bool matchesArea(LearningResource resource, String areaName) {
  final area = resource.area;
  return area != null && areaFits(area, areaName);
}

/// Backend'in kısa alan adı [areaName] yol haritasını kapsıyor mu.
bool areaFits(String area, String areaName) =>
    areaName.startsWith(area) ||
    (_extraAreas[area]?.contains(areaName) ?? false);

/// [word], [text] içinde ayrı bir sözcük olarak geçiyor mu ("Java" ≠ "JavaScript").
bool _names(String text, String word) => RegExp(
  '(?<![\\p{L}\\p{N}])${RegExp.escape(word)}(?![\\p{L}\\p{N}+#])',
  unicode: true,
  caseSensitive: false,
).hasMatch(text);
