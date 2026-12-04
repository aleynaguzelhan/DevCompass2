import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../data/ai_coach_repository.dart';
import '../data/ai_context.dart';
import '../data/prompt_builder.dart';
import 'ai_answer.dart';

/// "Prompt Atölyesi": kullanıcının prompt'unu `/api/ai/prompt-review` ile
/// değerlendirir.
class PromptWorkshopScreen extends ConsumerStatefulWidget {
  const PromptWorkshopScreen({super.key});

  @override
  ConsumerState<PromptWorkshopScreen> createState() =>
      _PromptWorkshopScreenState();
}

class _PromptWorkshopScreenState extends ConsumerState<PromptWorkshopScreen> {
  final _prompt = TextEditingController();

  /// Değerlendirilen metin; her yeni değerlendirmede yanıt alanı yenilenir.
  String? _submitted;
  int _run = 0;

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  /// İlk istek değerlendirmedir; "Devamını iste" koç ucuyla sürer çünkü
  /// değerlendirme ucu yalnızca prompt alır.
  AiRequest _request(String prompt) {
    final loadContext = ref.read(coachContextLoaderProvider);
    final repository = ref.read(aiCoachRepositoryProvider);
    return (unfinished) async {
      final context = await loadContext();
      return unfinished == null
          ? repository.reviewPrompt(buildPromptReviewRequest(prompt, context))
          : repository.ask(
              buildCoachRequest(
                question: continueInstruction,
                context: context,
                focus: AiFocus(
                  heading: 'Değerlendirilen prompt',
                  subject: prompt,
                ),
                unfinished: unfinished,
              ),
            );
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final submitted = _submitted;
    return PageScaffold(
      title: 'Prompt Atölyesi',
      children: [
        Text(
          'Yapay zekâya yazacağın isteği buraya yaz; hedef, bağlam, kısıt ve '
          'beklenen çıktı açısından değerlendirilsin. Parola, anahtar veya '
          'kişisel veri yazma.',
          style: text.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('prompt-input'),
          controller: _prompt,
          minLines: 4,
          maxLines: 12,
          maxLength: maxPromptLength,
          decoration: const InputDecoration(
            hintText: 'Örn. "Java’da döngüleri anlat"',
          ),
        ),
        ValueListenableBuilder(
          valueListenable: _prompt,
          builder: (_, value, _) => FilledButton(
            onPressed: value.text.trim().isEmpty
                ? null
                : () => setState(() {
                    _submitted = value.text.trim();
                    _run++;
                  }),
            child: const Text('Değerlendir'),
          ),
        ),
        TextButton(
          onPressed: () => context.push(
            Uri(
              path: '/glossary',
              queryParameters: {'kategori': 'AI Kullanımı'},
            ).toString(),
          ),
          child: const Text('Sözlükte "AI Kullanımı" terimleri'),
        ),
        if (submitted != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Değerlendirme', style: text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          AiAnswer(
            key: ValueKey('review-$_run'),
            request: _request(submitted),
            chatQuestion: 'Prompt’umu değerlendir:\n$submitted',
          ),
        ],
      ],
    );
  }
}
