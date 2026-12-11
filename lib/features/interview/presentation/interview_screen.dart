import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/level_badge.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../../core/widgets/skeleton.dart';
import '../../ai/data/prompt_builder.dart';
import '../../ai/presentation/ai_answer.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../roadmap/data/resource_filter.dart';
import '../data/interview_repository.dart';

final interviewQuestionsProvider =
    FutureProvider.autoDispose<List<InterviewItem>>(
      (ref) => ref.watch(interviewRepositoryProvider).questions(),
    );

/// Soru numarasına göre kullanıcının son cevabı.
final interviewAnswersProvider = FutureProvider.autoDispose<Map<int, String>>((
  ref,
) async {
  // Kullanıcı değişince yeniden çekilsin.
  ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.user.id : null),
  );
  final answers = await ref.watch(interviewRepositoryProvider).answers();
  final latest = <int, String>{};
  for (final answer in answers) {
    latest.putIfAbsent(answer.questionId, () => answer.text);
  }
  return latest;
});

class InterviewScreen extends ConsumerStatefulWidget {
  const InterviewScreen({super.key, this.roadmapName});

  /// Konu ekranından gelindiyse yol haritasının adı.
  final String? roadmapName;

  @override
  ConsumerState<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends ConsumerState<InterviewScreen> {
  String? _area;
  String? _level;

  /// Kullanıcı alan çipine dokunana kadar yol haritasının alanı seçilidir.
  bool _areaChosen = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final questions = ref.watch(interviewQuestionsProvider);
    final answers = ref.watch(interviewAnswersProvider);
    final all = questions.value ?? const <InterviewItem>[];
    final areas = {for (final q in all) q.area}.toList()..sort();

    final roadmap = widget.roadmapName;
    final area = _areaChosen || roadmap == null
        ? _area
        : areas.where((a) => areaFits(a, roadmap)).firstOrNull;

    // Cevaplar kutuya yazılacağı için onlar da beklenir.
    final waitingAnswers =
        answers.isLoading && !answers.hasValue && !answers.hasError;

    return PageScaffold(
      title: 'Mülakat Soruları',
      children: [
        if (all.isNotEmpty) ...[
          Text('Alan', style: text.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm alanlar',
            options: areas,
            selected: area,
            onSelected: (value) => setState(() {
              _area = value;
              _areaChosen = true;
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Seviye', style: text.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          FilterChips(
            allLabel: 'Tüm seviyeler',
            options: presentLevels(all.map((q) => q.level)),
            selected: _level,
            onSelected: (value) => setState(() => _level = value),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        if (answers.hasError)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: Text('Önceki cevapların yüklenemedi.'),
          ),
        if (waitingAnswers)
          const Skeleton(height: 280)
        else
          AsyncSection<List<InterviewItem>>(
            value: questions.whenData(
              (list) => [
                for (final q in list)
                  if ((area == null || q.area == area) &&
                      (_level == null || q.level == _level))
                    q,
              ],
            ),
            onRetry: () => ref.invalidate(interviewQuestionsProvider),
            loading: const Skeleton(height: 280),
            isEmpty: (list) => list.isEmpty,
            emptyMessage: all.isEmpty
                ? 'Henüz mülakat sorusu eklenmemiş.'
                : 'Bu filtrelere uyan soru yok.',
            builder: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${list.length} soru', style: text.bodySmall),
                const SizedBox(height: AppSpacing.md),
                for (final question in list)
                  Padding(
                    key: ValueKey('question-${question.id}'),
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _QuestionCard(
                      question: question,
                      answer: answers.value?[question.id],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _QuestionCard extends ConsumerStatefulWidget {
  const _QuestionCard({required this.question, this.answer});

  final InterviewItem question;

  /// Daha önce kaydedilen son cevap.
  final String? answer;

  @override
  ConsumerState<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends ConsumerState<_QuestionCard> {
  late final _answer = TextEditingController(text: widget.answer);

  /// Kaydedilmiş son cevap; AI yalnızca bunu değerlendirir.
  late String? _saved = widget.answer;
  bool get _answered => _saved != null;
  bool _open = false;
  bool _showSample = false;
  bool _saving = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _notify(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    final answer = _answer.text.trim();
    if (answer.isEmpty) {
      _notify('Önce cevabını yaz.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(interviewRepositoryProvider)
          .submit(widget.question.id, answer);
      if (!mounted) return;
      setState(() => _saved = answer);
      ref.invalidate(interviewAnswersProvider);
      _notify('Cevabın kaydedildi.');
    } on ApiException catch (error) {
      if (mounted) _notify('Kaydedilemedi. ${error.message}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Örnek cevap bilerek gönderilmez.
  void _review() {
    final question = widget.question;
    showAiTask(
      context,
      ref,
      task: AiTask.reviewAnswer,
      focus: AiFocus(
        heading: 'Mülakat sorusu',
        subject: question.question,
        fields: [
          ('Soru alanı', question.area),
          ('Soru seviyesi', question.level),
          ('Cevapta beklenen', question.expectation),
          ('Cevabım', _saved),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final question = widget.question;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(AppRadius.tile),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (question.title != null)
                        Text(question.title!, style: text.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(question.question, style: text.bodyLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          LevelBadge(question.level),
                          if (question.technology != null)
                            Text(question.technology!, style: text.bodySmall),
                          if (_answered)
                            const PillBadge(
                              label: 'Cevaplandı',
                              tone: AppTone.green,
                              icon: Icons.check_circle,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  _open ? Icons.expand_less : Icons.expand_more,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
          ),
          if (_open) ...[
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _answer,
              minLines: 3,
              maxLines: 10,
              maxLength: InterviewRepository.maxAnswerLength,
              decoration: const InputDecoration(hintText: 'Cevabını yaz...'),
            ),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Kaydediliyor...' : 'Cevabı Kaydet'),
            ),
            if (_answered)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _review,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(AiTask.reviewAnswer.label),
                ),
              ),
            if (question.sampleAnswer != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _showSample = !_showSample),
                  child: Text(
                    _showSample ? 'Örnek cevabı gizle' : 'Örnek cevabı göster',
                  ),
                ),
              ),
              if (_showSample) ...[
                if (question.expectation != null) ...[
                  Text('Cevapta beklenen', style: text.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(question.expectation!),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text('Örnek cevap', style: text.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(question.sampleAnswer!),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
