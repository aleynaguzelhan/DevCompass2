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

/// `/api/ai/prompt-review` sınırı.
const maxPromptLength = 3000;

/// Ekran bağlamı (konu, proje, soru...) ve yarım yanıtın sonu için sınırlar.
const maxFocusLength = 1800;
const maxFocusFieldLength = 600;
const maxUnfinishedTail = 1000;

const continueInstruction =
    'Yanıtın yarıda kaldı. Aşağıdaki son kısımdan itibaren devam et; baştan '
    'başlama ve tekrar etme.';

/// Ekranlardaki hazır AI düğmeleri. Modele giden soru [instruction]'dır.
enum AiTask {
  explainTopic(
    'Basitçe anlat',
    'Bu konuyu basit, günlük dille ve bir benzetmeyle anlat. Sonunda '
        'anladığımı yoklayan tek bir soru sor.',
  ),
  topicExercise(
    'Somut bir görev ver',
    'Bu konu için küçük ve somut bir pratik görev ver: amaç, adımlar ve '
        'başarı ölçütü. Çözümü yazma.',
  ),
  topicQuiz(
    'Beni 3 soruyla test et',
    'Bu konudan beni 3 soruyla test et. Cevapları yazma; ben cevaplayınca '
        'değerlendir.',
  ),
  topicExample(
    'Gerçek hayattan örnek ver',
    'Bu konunun gerçek hayatta nerede kullanıldığını somut bir örnekle anlat.',
  ),
  planProject(
    'AI ile planla',
    'Bu projeyi seviyeme uygun, sırayla yapılacak 4-8 adıma böl. Her adımı '
        'tek satırda "1. Kısa başlık: açıklama" biçiminde numaralı listeyle '
        'yaz. Kod yazma. Projede zaten bulunan adımları tekrarlama.',
  ),
  reviewAnswer(
    'AI cevabımı değerlendirsin',
    'Mülakat sorusuna verdiğim cevabı değerlendir. Üç başlık kullan: '
        '"Güçlü yanlar", "Eksikler", "Geliştirme önerisi". İdeal veya örnek '
        'cevabı yazma; eksikler için ipucu ver ve yeniden denememi iste.',
  ),
  explainAlgorithm(
    'AI ile adım adım açıkla',
    'Bu algoritmayı küçük bir örnek girdi üzerinde adım adım açıkla.',
  ),
  exerciseHint(
    'İpucu al',
    'Bu alıştırma için yalnızca bir sonraki adıma götüren küçük bir ipucu '
        'ver. Çözümü, tam algoritmayı veya kodu ASLA yazma.',
  );

  const AiTask(this.label, this.instruction);

  final String label;
  final String instruction;
}

/// Sorunun hangi içerikle ilgili olduğu.
class AiFocus {
  const AiFocus({
    required this.heading,
    required this.subject,
    this.fields = const [],
    this.area,
  });

  /// "Konu", "Proje" gibi bölüm başlığı.
  final String heading;

  /// Konu/proje/soru adı; sohbete aktarırken de kullanılır.
  final String subject;

  /// Etiket ve değer çiftleri; boş değerler atlanır.
  final List<(String, String?)> fields;

  /// İçeriğin alanı biliniyorsa profildeki alanın yerine geçer.
  final String? area;

  String get block => [
    '[$heading]',
    '- Ad: ${clip(subject.trim(), maxFocusFieldLength)}',
    for (final (label, value) in fields)
      if (value != null && value.trim().isNotEmpty)
        '- $label: ${clip(value.trim(), maxFocusFieldLength)}',
  ].join('\n');
}

const teachingRules = [
  'Her zaman Türkçe cevap ver.',
  'Ödevi veya alıştırmayı öğrencinin yerine tamamen çözme: önce ipucu ver ve '
      'denemesini iste.',
  'Anlatımı öğrencinin seviyesine uydur.',
  'ASLA bağlantı veya URL yazma, uydurma; kaynak önerirken yalnızca adını '
      'söyle.',
  'Emin olmadığın bilgiyi açıkça belirt.',
  'Kısa yaz; gerekirse Markdown (başlık, liste, kod bloğu) kullan.',
  "Boş övgüyle başlama ('Harika bir soru!' gibi); doğrudan konuya gir.",
  'Kısa ve öz yaz; uzun anlatım gerekiyorsa önce özet ver, ayrıntıyı '
      'kullanıcı isterse anlat.',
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

/// Yarım kalan yanıtın son kısmı; devam isteğinde eklenir.
String _unfinishedBlock(String answer) {
  var text = answer.trim();
  if (text.length > maxUnfinishedTail) {
    var start = text.length - maxUnfinishedTail;
    final first = text.codeUnitAt(start);
    if (first >= 0xDC00 && first <= 0xDFFF) start++;
    text = '…${text.substring(start)}';
  }
  return '[Yarım kalan yanıtın sonu]\n$text';
}

/// Her sohbet ve düğme isteği buradan geçer: kurallar + bağlam + (varsa) ekran
/// bağlamı, son mesajlar, yarım yanıt + yeni soru.
/// [history] yeni sorudan önceki mesajlardır.
CoachRequest buildCoachRequest({
  required String question,
  required CoachContext context,
  List<ChatMessage> history = const [],
  AiFocus? focus,
  String? unfinished,
}) {
  final rules = [
    '[Kurallar]',
    for (final r in teachingRules) '- $r',
  ].join('\n');
  final ask = '[Yeni soru]\n${clip(question.trim(), maxInputLength)}';
  final tail = unfinished == null ? '' : _unfinishedBlock(unfinished);
  var head = '$rules\n\n${_contextBlock(context)}';
  if (focus != null) {
    // Soru ve yarım yanıt için yer ayrıldıktan sonra kalan kadar eklenir.
    final left = maxQuestionLength - head.length - ask.length - tail.length - 8;
    final block = clip(
      focus.block,
      left < maxFocusLength ? left : maxFocusLength,
    );
    if (block.isNotEmpty) head = '$head\n\n$block';
  }
  // Geçmişe, zorunlu bölümlerden artan yer verilir (iki boş satır dahil).
  final room = maxQuestionLength - head.length - ask.length - tail.length - 6;
  final past = _historyBlock(
    history,
    room < maxHistoryLength ? room : maxHistoryLength,
  );
  return CoachRequest(
    question: [
      head,
      if (past.isNotEmpty) past,
      if (tail.isNotEmpty) tail,
      ask,
    ].join('\n\n'),
    area: clip(
      _orDefault(focus?.area ?? context.area, fallbackArea),
      maxAreaLength,
    ),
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

/// Konu, proje, soru gibi ekran düğmelerinin isteği. [unfinished] verilirse
/// aynı bağlamla yarım yanıtın devamı istenir.
CoachRequest buildTaskRequest({
  required AiTask task,
  required AiFocus focus,
  required CoachContext context,
  String? unfinished,
}) => buildCoachRequest(
  question: unfinished == null ? task.instruction : continueInstruction,
  context: context,
  focus: focus,
  unfinished: unfinished,
);

/// `POST /api/ai/prompt-review` gövdesi.
class PromptReviewRequest {
  const PromptReviewRequest({
    required this.prompt,
    required this.area,
    required this.level,
  });

  final String prompt;
  final String area;
  final String level;

  Map<String, Object> toJson() => {
    'prompt': prompt,
    'alan': area,
    'seviye': level,
  };
}

/// Kurallar ve bağlam metni `prompt` alanına EKLENMEZ: model onları da
/// kullanıcının prompt'u sanıp değerlendirirdi. Yalnızca alan ve seviye gider.
PromptReviewRequest buildPromptReviewRequest(
  String prompt,
  CoachContext context,
) => PromptReviewRequest(
  prompt: clip(prompt.trim(), maxPromptLength),
  area: clip(_orDefault(context.area, fallbackArea), maxAreaLength),
  level: clip(_orDefault(context.level, fallbackLevel), maxLevelLength),
);

/// Backend yanıtın neden bittiğini bildirmez (`max_tokens: 1200`), bu yüzden
/// tahmin edilir: kapanmamış kod bloğu, ya da uzun yanıtın cümle sonu olmadan
/// bitmesi.
bool looksTruncated(String answer) {
  final text = answer.trimRight();
  if ('```'.allMatches(text).length.isOdd) return true;
  if (text.length < truncationCheckLength) return false;
  return !RegExp(r'''[.!?…:)\]`"'»*|]$''').hasMatch(text);
}

const truncationCheckLength = 1500;

/// Plandaki en üst düzey numaralı satırların kısa başlıkları.
List<String> planSteps(String answer) {
  final steps = <String>[];
  var inCode = false;
  final item = RegExp(r'^(?:#{1,6}\s*)?(?:\*\*)?\d{1,2}[.)]\s+(.*)$');
  for (final line in answer.split('\n')) {
    if (line.startsWith('```')) inCode = !inCode;
    final match = inCode ? null : item.firstMatch(line.trimRight());
    if (match == null) continue;
    var title = match[1]!.replaceAll(RegExp(r'\*\*|__|`'), '');
    // "Başlık: açıklama" ya da "Başlık - açıklama" ise yalnızca başlık.
    title = title.split(RegExp(r':\s|\s[–—-]\s')).first;
    title = title.replaceAll(RegExp(r'[\s.:]+$'), '').trim();
    if (title.isNotEmpty) steps.add(clip(title, 180));
    if (steps.length == 12) break;
  }
  return steps;
}
