import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json_fields.dart';

/// `GET /api/interview-questions` kaydı.
class InterviewItem {
  const InterviewItem({
    required this.id,
    required this.question,
    required this.area,
    required this.level,
    this.title,
    this.technology,
    this.expectation,
    this.sampleAnswer,
  });

  factory InterviewItem.fromJson(Object? json) {
    final map = jsonMap(json);
    return InterviewItem(
      id: requiredInt(map, 'id'),
      question: requiredText(map, 'soru'),
      area: requiredText(map, 'alan'),
      level: requiredText(map, 'seviye'),
      title: optionalText(map, 'baslik'),
      technology: optionalText(map, 'teknoloji'),
      expectation: optionalText(map, 'cevapBeklentisi'),
      sampleAnswer: optionalText(map, 'ornekCevap'),
    );
  }

  final int id;
  final String question;
  final String area;
  final String level;
  final String? title;
  final String? technology;
  final String? expectation;
  final String? sampleAnswer;
}

/// Kullanıcının kayıtlı bir cevabı.
class InterviewAnswer {
  const InterviewAnswer({required this.questionId, required this.text});

  factory InterviewAnswer.fromJson(Object? json) {
    final map = jsonMap(json);
    return InterviewAnswer(
      questionId: requiredInt(map, 'soruId'),
      text: requiredText(map, 'cevap'),
    );
  }

  final int questionId;
  final String text;
}

class InterviewRepository {
  const InterviewRepository(this._dio);

  final Dio _dio;

  /// Cevap alanının backend sınırı.
  static const maxAnswerLength = 6000;

  /// Örnek cevaplar da alınır; ekranda istenene kadar gizli kalır.
  Future<List<InterviewItem>> questions() async => (await unwrapList(
    _dio.get(
      '/api/interview-questions',
      queryParameters: {'cevapGoster': true},
    ),
  )).map(InterviewItem.fromJson).toList();

  /// Yeniden eskiye sıralı gelir.
  Future<List<InterviewAnswer>> answers() async => (await unwrapList(
    _dio.get('/api/me/interview-answers'),
  )).map(InterviewAnswer.fromJson).toList();

  /// Her kayıt geçmişe yeni bir cevap ekler.
  Future<void> submit(int questionId, String answer) => unwrapData(
    _dio.post(
      '/api/interview-questions/$questionId/answers',
      data: {'cevap': answer},
    ),
  );
}

final interviewRepositoryProvider = Provider<InterviewRepository>(
  (ref) => InterviewRepository(ref.watch(apiClientProvider)),
);
