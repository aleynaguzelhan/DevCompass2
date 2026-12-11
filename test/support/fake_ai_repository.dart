import 'dart:async';

import 'package:codeatlas_mobile/features/ai/data/ai_coach_repository.dart';
import 'package:codeatlas_mobile/features/ai/data/prompt_builder.dart';

/// Sahte AI deposu: gerçek modele istek gitmez.
class FakeAiCoachRepository implements AiCoachRepository {
  final requests = <CoachRequest>[];
  final plans = <StudyPlanRequest>[];
  final reviews = <PromptReviewRequest>[];

  /// `null` değilse istek bu hatayı verir.
  Object? failure;

  /// `null` değilse yanıt bu tamamlanana kadar bekler.
  Completer<String>? pending;
  String answer = 'Önce **mantığı** düşünelim.';

  Future<String> _reply() async {
    if (failure != null) throw failure!;
    return pending?.future ?? answer;
  }

  @override
  Future<String> ask(CoachRequest request) {
    requests.add(request);
    return _reply();
  }

  @override
  Future<String> reviewPrompt(PromptReviewRequest request) {
    reviews.add(request);
    return _reply();
  }

  @override
  Future<String> studyPlan(StudyPlanRequest request) {
    plans.add(request);
    return _reply();
  }
}
