import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pill_badge.dart';
import '../../ai/data/prompt_builder.dart';
import '../../ai/presentation/ai_answer.dart';
import '../data/algorithm_repository.dart';
import 'algorithm_providers.dart';

/// Alıştırma metni, ipucu, çözüm ve kullanıcının cevabı.
class ExerciseCard extends ConsumerStatefulWidget {
  const ExerciseCard({
    super.key,
    required this.topicId,
    required this.exercise,
    this.result,
  });

  final int topicId;
  final AlgorithmExercise exercise;
  final ExerciseResult? result;

  @override
  ConsumerState<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<ExerciseCard> {
  late final _answer = TextEditingController(text: widget.result?.answer);
  late ExerciseResult? _result = widget.result;
  late bool _completed = widget.result?.completed ?? false;
  bool _showHint = false;
  bool _saving = false;
  bool _loadingSolution = false;
  String? _solution;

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
      final saved = await ref
          .read(algorithmRepositoryProvider)
          .submit(widget.exercise.id, answer: answer, completed: _completed);
      if (!mounted) return;
      setState(() => _result = saved);
      ref.invalidate(exerciseResultsProvider);
      _notify('Cevabın kaydedildi.');
    } on ApiException catch (error) {
      if (mounted) _notify('Kaydedilemedi. ${error.message}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showSolution() async {
    setState(() => _loadingSolution = true);
    try {
      final list = await ref
          .read(algorithmRepositoryProvider)
          .exercises(widget.topicId, withSolution: true);
      if (!mounted) return;
      final solution = list
          .where((e) => e.id == widget.exercise.id)
          .firstOrNull
          ?.solution;
      setState(() => _solution = solution ?? 'Bu alıştırmada çözüm metni yok.');
    } on ApiException catch (error) {
      if (mounted) _notify(error.message);
    } finally {
      if (mounted) setState(() => _loadingSolution = false);
    }
  }

  /// Çözüm metni hiç gönderilmez; yalnızca soru ve varsa yazılan taslak.
  void _askHint() => showAiTask(
    context,
    ref,
    task: AiTask.exerciseHint,
    focus: AiFocus(
      heading: 'Alıştırma',
      subject: widget.exercise.title,
      fields: [
        ('Problem', widget.exercise.problem),
        ('Girdi / çıktı', widget.exercise.sample),
        ('Kısıtlar', widget.exercise.constraints),
        ('Zorluk', widget.exercise.difficulty),
        ('Şu anki denemem', _answer.text),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final exercise = widget.exercise;

    Widget labeled(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: text.bodyLarge),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (exercise.difficulty != null) ...[
          PillBadge(label: exercise.difficulty!, tone: AppTone.green),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(exercise.problem, style: text.bodyLarge),
        if (exercise.sample != null) labeled('Girdi / çıktı', exercise.sample!),
        if (exercise.constraints != null)
          labeled('Kısıtlar', exercise.constraints!),
        if (exercise.testScenarios != null)
          labeled('Test senaryoları', exercise.testScenarios!),
        if (_showHint && exercise.hint != null)
          labeled('İpucu', exercise.hint!),
        if (_solution != null) labeled('Çözüm mantığı', _solution!),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            if (exercise.hint != null && !_showHint)
              TextButton(
                onPressed: () => setState(() => _showHint = true),
                child: const Text('İpucunu göster'),
              ),
            TextButton.icon(
              onPressed: _askHint,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(AiTask.exerciseHint.label),
            ),
            if (_solution == null)
              TextButton(
                onPressed: _loadingSolution ? null : _showSolution,
                child: const Text('Çözümü göster'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _answer,
          minLines: 3,
          maxLines: 10,
          maxLength: AlgorithmRepository.maxAnswerLength,
          decoration: const InputDecoration(
            hintText: 'Çözümünü veya yaklaşımını yaz...',
            helperText: 'Kod çalıştırılmaz; cevabın yalnızca kaydedilir.',
          ),
        ),
        CheckboxListTile(
          value: _completed,
          onChanged: (value) => setState(() => _completed = value ?? false),
          title: const Text('Bu alıştırmayı çözdüm'),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Kaydediliyor...' : 'Cevabı Kaydet'),
        ),
        if (_result != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Deneme sayısı: ${_result!.attempts}'
            '${_result!.completed ? ' • Çözdüm olarak işaretli' : ''}',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}
