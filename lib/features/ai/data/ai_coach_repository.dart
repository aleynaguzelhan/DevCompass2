import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'prompt_builder.dart';

/// Backend'in AI uçları. Yanıt: `{yanit, model}`.
class AiCoachRepository {
  const AiCoachRepository(this._dio);

  final Dio _dio;

  Future<String> ask(CoachRequest request) =>
      _answer('/api/ai/coach', request.toJson());

  Future<String> studyPlan(StudyPlanRequest request) =>
      _answer('/api/ai/study-plan', request.toJson());

  Future<String> reviewPrompt(PromptReviewRequest request) =>
      _answer('/api/ai/prompt-review', request.toJson());

  Future<String> _answer(String path, Object body) async {
    final data = await unwrapData(_dio.post(path, data: body));
    final answer = data['yanit'];
    if (answer is String && answer.trim().isNotEmpty) return answer.trim();
    throw const ApiException.unexpected();
  }
}

/// Backend, anahtar yokken de sağlayıcı hata verince de 503 döndürür; ikisi
/// yalnızca mesajdan ayrılabilir.
bool isNotConfigured(ApiException error) =>
    error.statusCode == 503 && error.message.contains('yapılandırılmadı');

final aiCoachRepositoryProvider = Provider<AiCoachRepository>(
  (ref) => AiCoachRepository(ref.watch(apiClientProvider)),
);
