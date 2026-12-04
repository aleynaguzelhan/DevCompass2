/// AI koçuna gönderilen bağlam ve kuralların eklendiği TEK yer.
///
/// Backend (`AiKocService`) modele iki mesaj gönderir:
///   1. `system`: backend'de sabit; istemci değiştiremez.
///   2. `user`: "Alan: {alan}\nSeviye: {seviye}\nSoru: {soru}"
/// İstemcinin yönlendirebildiği yalnızca bu üç alandır. Bu yüzden öğretici
/// kurallar, öğrenci bağlamı ve son mesajlar `soru` metninin içine yazılır.
/// `soru` en fazla 5000 karakter olabilir (backend `@Size`).
///
/// Not: bunlar `system` değil `user` mesajında durduğu için model üzerinde
/// bağlayıcılığı daha zayıftır; ekranda ayrıca URL uyarısı gösterilir.
library;

import '../../home/data/home_models.dart';
import '../../profile/data/preferences_repository.dart';
import 'chat_models.dart';

/// Backend sınırları (`AiDtos`).
const maxQuestionLength = 5000;
const maxAreaLength = 80;
const maxLevelLength = 30;
const maxGoalLength = 80;
const maxTopicCount = 100;
const maxTopicLength = 100;

/// İstemci sınırları: yazılan soru ve bağlama eklenen geçmiş.
const maxInputLength = 2000;
const maxHistoryMessages = 6;
const maxHistoryLength = 2000;
const maxHistoryItemLength = 600;

/// Backend `alan` ve `seviye` alanlarını zorunlu tutar; bilinmiyorsa bunlar
/// gönderilir. Bağlam bölümünde ise "belirtilmedi" yazılır.
const fallbackArea = 'Genel yazılım';
const fallbackLevel = 'Başlangıç';

const teachingRules = [
  'Her zaman Türkçe cevap ver.',
  'Ödevi veya alıştırmayı öğrencinin yerine tamamen çözme: önce ipucu ver ve '
      'denemesini iste.',
  'Anlatımı öğrencinin seviyesine uydur.',
  'ASLA bağlantı veya URL yazma, uydurma; kaynak önerirken yalnızca adını '
      'söyle.',
  'Emin olmadığın bilgiyi açıkça belirt.',
  'Kısa yaz; gerekirse Markdown (başlık, liste, kod bloğu) kullan.',
];

/// `/api/users/me` ve `/api/dashboard`'dan derlenen öğrenci bilgisi.
/// Ad ve e-posta bilerek yoktur; modele gönderilmez.
class CoachContext {
  const CoachContext({
    this.level,
    this.goal,
    this.area,
    this.percent = 0,
    this.completedTopics = 0,
    this.totalTopics = 0,
    this.nextTopic,
    this.weeklyMinutes,
    this.educationStage,
    this.previousTopics = const [],
  });

  factory CoachContext.from(UserPreferences user, Dashboard dashboard) =>
      CoachContext(
        level: user.level,
        goal: user.goal,
        area: dashboard.areaName,
        percent: dashboard.percent,
        completedTopics: dashboard.completedTopics,
        totalTopics: dashboard.totalTopics,
        nextTopic: dashboard.nextTopic,
        weeklyMinutes: user.weeklyMinutes,
        educationStage: user.educationStage,
        previousTopics: user.previousTopics,
      );

  final String? level;
  final String? goal;
  final String? area;
  final int percent;
  final int completedTopics;
  final int totalTopics;
  final String? nextTopic;
  final int? weeklyMinutes;

  /// Yalnızca çalışma planı isteğinde kullanılır.
  final String? educationStage;
  final List<String> previousTopics;
}

/// `POST /api/ai/coach` gövdesi.
class CoachRequest {
  const CoachRequest({
    required this.question,
    required this.area,
    required this.level,
  });

  final String question;
  final String area;
  final String level;

  Map<String, Object> toJson() => {
    'soru': question,
    'alan': area,
    'seviye': level,
  };
}

/// `POST /api/ai/study-plan` gövdesi. Serbest metin alanı olmadığından kurallar
/// ve geçmiş eklenemez; yalnızca profil bilgisi gider.
class StudyPlanRequest {
  const StudyPlanRequest({
    required this.area,
    required this.level,
    required this.goal,
    required this.weeklyMinutes,
    this.educationStage,
    this.previousTopics = const [],
  });

  final String area;
  final String level;
  final String goal;
  final int weeklyMinutes;
  final String? educationStage;
  final List<String> previousTopics;

  Map<String, Object?> toJson() => {
    'alan': area,
    'seviye': level,
    'egitimAsamasi': educationStage,
    'hedef': goal,
    'haftalikDakika': weeklyMinutes,
    'oncekiKonular': previousTopics,
  };
}

/// [text]'i en fazla [max] karaktere indirir; çok baytlı karakteri bölmez.
String clip(String text, int max) {
  if (text.length <= max) return text;
  if (max <= 1) return '';
  var end = max - 1;
  final last = text.codeUnitAt(end - 1);
  if (last >= 0xD800 && last <= 0xDBFF) end--;
  return '${text.substring(0, end)}…';
}

String _orDefault(String? value, String fallback) =>
    value == null || value.trim().isEmpty ? fallback : value.trim();

String _contextBlock(CoachContext c) {
  const unknown = 'belirtilmedi';
  String value(String? text) => clip(_orDefault(text, unknown), 200);
  final minutes = c.weeklyMinutes;
  return [
    '[Öğrenci bağlamı]',
    '- Seviye: ${value(c.level)}',
    '- Hedef: ${value(c.goal)}',
    '- Seçili yol haritası: ${value(c.area)}',
    if (c.totalTopics > 0)
      '- İlerleme: %${c.percent} (${c.completedTopics} / ${c.totalTopics} konu)',
    if (c.area != null) '- Sıradaki konu: ${value(c.nextTopic)}',
    '- Haftalık çalışma süresi: '
        '${minutes == null ? unknown : '$minutes dakika'}',
  ].join('\n');
}

/// Sondan başa doğru, sınırlar dolana kadar mesaj alır; eskiden yeniye yazar.
String _historyBlock(List<ChatMessage> history, int budget) {
  const header = '[Önceki konuşma]';
  final lines = <String>[];
  var length = header.length;
  for (final message in history.reversed.take(maxHistoryMessages)) {
    final line =
        '${message.fromUser ? 'Öğrenci' : 'Koç'}: '
        '${clip(message.text.trim(), maxHistoryItemLength)}';
    if (length + line.length + 1 > budget) break;
    length += line.length + 1;
    lines.add(line);
  }
  return lines.isEmpty ? '' : [header, ...lines.reversed].join('\n');
}

/// Sohbet isteği: kurallar + bağlam + son mesajlar + yeni soru.
/// [history] yeni sorudan önceki mesajlardır.
CoachRequest buildCoachRequest({
  required String question,
  required CoachContext context,
  List<ChatMessage> history = const [],
}) {
  final rules = [
    '[Kurallar]',
    for (final r in teachingRules) '- $r',
  ].join('\n');
  final ask = '[Yeni soru]\n${clip(question.trim(), maxInputLength)}';
  final head = '$rules\n\n${_contextBlock(context)}';
  // Geçmişe, zorunlu bölümlerden artan yer verilir (iki boş satır dahil).
  final room = maxQuestionLength - head.length - ask.length - 4;
  final past = _historyBlock(
    history,
    room < maxHistoryLength ? room : maxHistoryLength,
  );
  return CoachRequest(
    question: [head, if (past.isNotEmpty) past, ask].join('\n\n'),
    area: clip(_orDefault(context.area, fallbackArea), maxAreaLength),
    level: clip(_orDefault(context.level, fallbackLevel), maxLevelLength),
  );
}

/// Hedef ya da haftalık süre bilinmiyorsa `null`: backend ikisini de zorunlu
/// tutar ve kullanıcının yerine değer uydurulmaz.
StudyPlanRequest? buildStudyPlanRequest(CoachContext context) {
  final goal = context.goal?.trim() ?? '';
  final minutes = context.weeklyMinutes;
  if (goal.isEmpty || minutes == null) return null;
  return StudyPlanRequest(
    area: clip(_orDefault(context.area, fallbackArea), maxAreaLength),
    level: clip(_orDefault(context.level, fallbackLevel), maxLevelLength),
    goal: clip(goal, maxGoalLength),
    weeklyMinutes: minutes,
    educationStage: context.educationStage,
    previousTopics: [
      for (final topic in context.previousTopics.take(maxTopicCount))
        clip(topic, maxTopicLength),
    ],
  );
}
