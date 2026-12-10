import 'package:codeatlas_mobile/features/ai/data/chat_models.dart';
import 'package:codeatlas_mobile/features/ai/data/prompt_builder.dart';
import 'package:codeatlas_mobile/features/profile/data/preferences_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_home_repository.dart';

const _context = CoachContext(
  level: 'Orta',
  goal: 'Staj',
  area: 'Backend Geliştirme',
  percent: 29,
  completedTopics: 6,
  totalTopics: 21,
  nextTopic: 'HTTP ve REST API',
  weeklyMinutes: 300,
  educationStage: 'MEZUN',
  previousTopics: ['Git'],
);

ChatMessage _user(String text) => ChatMessage(text: text, fromUser: true);
ChatMessage _coach(String text) => ChatMessage(text: text, fromUser: false);

void main() {
  test('kurallar, bağlam ve soru sırayla yazılır', () {
    final request = buildCoachRequest(
      question: '  REST nedir?  ',
      context: _context,
    );
    expect(request.area, 'Backend Geliştirme');
    expect(request.level, 'Orta');
    final q = request.question;
    for (final rule in teachingRules) {
      expect(q, contains('- $rule'));
    }
    for (final line in [
      '- Seviye: Orta',
      '- Hedef: Staj',
      '- Seçili yol haritası: Backend Geliştirme',
      '- İlerleme: %29 (6 / 21 konu)',
      '- Sıradaki konu: HTTP ve REST API',
      '- Haftalık çalışma süresi: 300 dakika',
    ]) {
      expect(q, contains(line));
    }
    expect(q, isNot(contains('[Önceki konuşma]')));
    expect(q, endsWith('[Yeni soru]\nREST nedir?'));
    expect(q.indexOf('[Kurallar]'), 0);
    expect(q.indexOf('[Öğrenci bağlamı]'), lessThan(q.indexOf('[Yeni soru]')));
    expect(request.toJson().keys, ['soru', 'alan', 'seviye']);
  });

  test('kurallar Türkçe cevap, ipucu, URL yasağı ve belirsizliği içerir', () {
    final rules = teachingRules.join(' ');
    for (final part in ['Türkçe', 'ipucu', 'ASLA bağlantı', 'Emin olmadığın']) {
      expect(rules, contains(part));
    }
  });

  test('övgüsüz başlangıç ve önce özet kuralları her isteğe eklenir', () {
    final q = buildCoachRequest(question: 's', context: _context).question;
    expect(
      q,
      contains(
        "- Boş övgüyle başlama ('Harika bir soru!' gibi); doğrudan konuya gir.",
      ),
    );
    expect(
      q,
      contains(
        '- Kısa ve öz yaz; uzun anlatım gerekiyorsa önce özet ver, ayrıntıyı '
        'kullanıcı isterse anlat.',
      ),
    );
    // Önceki kurallar yerinde durur.
    expect(teachingRules, hasLength(8));
    expect(teachingRules[5], startsWith('Kısa yaz; gerekirse Markdown'));
  });

  test('bilinmeyen bilgi uydurulmaz', () {
    final request = buildCoachRequest(
      question: 'Merhaba',
      context: const CoachContext(),
    );
    expect(request.area, fallbackArea);
    expect(request.level, fallbackLevel);
    expect(request.question, contains('- Seviye: belirtilmedi'));
    expect(request.question, contains('- Seçili yol haritası: belirtilmedi'));
    expect(request.question, contains('süresi: belirtilmedi'));
    expect(request.question, isNot(contains('İlerleme:')));
    expect(request.question, isNot(contains('Sıradaki konu')));
  });

  test('geçmiş: yalnız son mesajlar, eskiden yeniye, kısaltılmış', () {
    final history = [
      for (var i = 1; i <= 10; i++)
        i.isOdd ? _user('soru $i') : _coach('cevap $i'),
    ];
    var q = buildCoachRequest(
      question: 'devam',
      context: _context,
      history: history,
    ).question;
    expect(q, isNot(contains('cevap 4\n')));
    expect(q, contains('Öğrenci: soru 5\nKoç: cevap 6'));
    expect(q, contains('Koç: cevap 10\n\n[Yeni soru]'));

    q = buildCoachRequest(
      question: 'devam',
      context: _context,
      history: [_coach('x' * 5000)],
    ).question;
    expect(q, contains('Koç: ${'x' * (maxHistoryItemLength - 1)}…'));
  });

  test('uzun geçmiş ve soruda 5000 sınırı aşılmaz', () {
    final long = 'ş' * 4000;
    final request = buildCoachRequest(
      question: long,
      context: CoachContext(
        level: long,
        goal: long,
        area: long,
        nextTopic: long,
        totalTopics: 5,
      ),
      history: [for (var i = 0; i < 20; i++) _coach(long)],
    );
    expect(request.question.length, lessThanOrEqualTo(maxQuestionLength));
    expect(request.area.length, maxAreaLength);
    expect(request.level.length, maxLevelLength);
    // Soru, geçmiş uğruna kesilmez.
    expect(request.question, endsWith('${'ş' * (maxInputLength - 1)}…'));
  });

  test('kısaltma çok baytlı karakteri bölmez', () {
    expect(clip('ab😀cd', 4), 'ab…');
    expect(clip('abc', 3), 'abc');
  });

  test('çalışma planı: profil alanları ve sınırlar', () {
    final request = buildStudyPlanRequest(_context)!;
    expect(request.toJson(), {
      'alan': 'Backend Geliştirme',
      'seviye': 'Orta',
      'egitimAsamasi': 'MEZUN',
      'hedef': 'Staj',
      'haftalikDakika': 300,
      'oncekiKonular': ['Git'],
    });

    final big = buildStudyPlanRequest(
      CoachContext(
        goal: 'g' * 200,
        weeklyMinutes: 60,
        previousTopics: List.filled(150, 't' * 150),
      ),
    )!;
    expect(big.goal.length, maxGoalLength);
    expect(big.previousTopics, hasLength(maxTopicCount));
    expect(big.previousTopics.first.length, maxTopicLength);
  });

  test('hedef veya süre yoksa plan isteği kurulmaz', () {
    expect(buildStudyPlanRequest(const CoachContext(goal: 'Staj')), isNull);
    expect(
      buildStudyPlanRequest(const CoachContext(weeklyMinutes: 60)),
      isNull,
    );
  });

  test('bağlam tercihler ve panodan derlenir; kişisel kimlik yoktur', () {
    final context = CoachContext.from(
      const UserPreferences(level: 'İleri', goal: 'İş', weeklyMinutes: 90),
      activeDashboard,
    );
    expect(context.area, activeDashboard.areaName);
    expect(context.nextTopic, activeDashboard.nextTopic);
    final q = buildCoachRequest(question: 's', context: context).question;
    expect(q, isNot(contains('@')));
    expect(q, contains('- Seviye: İleri'));
  });
}
