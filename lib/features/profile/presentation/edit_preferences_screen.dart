import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_section.dart';
import '../../../core/widgets/detail_section.dart';
import '../../../core/widgets/filter_chips.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/skeleton.dart';
import '../../ai/data/ai_context.dart';
import '../../explore/presentation/select_area_sheet.dart';
import '../../home/presentation/home_providers.dart';
import '../../roadmap/presentation/roadmap_providers.dart';
import '../data/preferences_repository.dart';
import 'preferences_provider.dart';

class EditPreferencesScreen extends ConsumerWidget {
  const EditPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => PageScaffold(
    title: 'Tercihleri Düzenle',
    children: [
      AsyncSection<UserPreferences>(
        value: ref.watch(preferencesProvider),
        onRetry: () => ref.invalidate(preferencesProvider),
        loading: const Skeleton(height: 320),
        builder: (preferences) => preferences.activeAreaId == null
            ? const Text(
                'Tercihleri düzenlemek için önce Keşfet\'ten bir yol haritası '
                'seç.',
              )
            : _PreferencesForm(preferences),
      ),
    ],
  );
}

class _PreferencesForm extends ConsumerStatefulWidget {
  const _PreferencesForm(this.current);

  final UserPreferences current;

  @override
  ConsumerState<_PreferencesForm> createState() => _PreferencesFormState();
}

class _PreferencesFormState extends ConsumerState<_PreferencesForm> {
  final _form = GlobalKey<FormState>();
  late String? _level = widget.current.level;
  late int? _minutes = widget.current.weeklyMinutes;
  late String _stage = widget.current.educationStage ?? '';
  late final _goal = TextEditingController(text: widget.current.goal);
  late final _languages = TextEditingController(
    text: widget.current.knownLanguages.join(', '),
  );
  late final _topics = TextEditingController(
    text: widget.current.previousTopics.join('\n'),
  );
  bool _saving = false;

  @override
  void dispose() {
    _goal.dispose();
    _languages.dispose();
    _topics.dispose();
    super.dispose();
  }

  static List<String> _items(String text, String separator) => [
    for (final item in text.split(separator))
      if (item.trim().isNotEmpty) item.trim(),
  ];

  /// Backend'in liste sınırları.
  static String? _checkList(
    List<String> items, {
    required int maxItems,
    required int maxLength,
  }) {
    if (items.length > maxItems) return 'En fazla $maxItems öğe yazabilirsin.';
    if (items.any((item) => item.length > maxLength)) {
      return 'Her öğe en fazla $maxLength karakter olabilir.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    if (_level == null || _minutes == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Seviye ve haftalık süreyi seç.')),
      );
      return;
    }
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _saving = true);
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .update(
            level: _level!,
            goal: _goal.text.trim(),
            weeklyMinutes: _minutes!,
            educationStage: _stage.isEmpty ? null : _stage,
            knownLanguages: _items(_languages.text, ','),
            previousTopics: _items(_topics.text, '\n'),
          );
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Kaydedilemedi. ${error.message}')),
      );
      if (mounted) setState(() => _saving = false);
      return;
    }
    container.invalidate(preferencesProvider);
    container.invalidate(dashboardProvider);
    container.invalidate(myRoadmapsProvider);
    container.invalidate(coachContextLoaderProvider);
    if (!mounted) return;
    router.canPop() ? router.pop() : router.go('/more/profile');
    messenger.showSnackBar(
      const SnackBar(content: Text('Tercihlerin kaydedildi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.current;
    final levels = [
      ...levelOptions,
      if (current.level != null && !levelOptions.contains(current.level))
        current.level!,
    ];
    final minuteOptions = {
      for (final hours in weeklyHourOptions) hours * 60,
      ?current.weeklyMinutes,
    }.toList()..sort();
    final stages = {
      '': 'Belirtilmedi',
      ...educationStages,
      if (_stage.isNotEmpty) _stage: educationStageLabel(_stage)!,
    };

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailSection(
            title: 'Seviyen',
            child: FilterChips(
              options: levels,
              selected: _level,
              onSelected: (value) => setState(() => _level = value ?? _level),
            ),
          ),
          DetailSection(
            title: 'Hedefin',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const ValueKey('preference-goal'),
                  controller: _goal,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    hintText: 'Örneğin: İş bulmak',
                  ),
                  validator: (value) =>
                      (value?.trim() ?? '').isEmpty ? 'Bu alan gerekli.' : null,
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final goal in goalSuggestions)
                      ActionChip(
                        label: Text(goal),
                        onPressed: () => _goal.text = goal,
                      ),
                  ],
                ),
              ],
            ),
          ),
          DetailSection(
            title: 'Haftalık çalışma süren',
            child: FilterChips(
              options: [for (final m in minuteOptions) weeklyLabel(m)],
              selected: _minutes == null ? null : weeklyLabel(_minutes!),
              onSelected: (label) => setState(() {
                _minutes =
                    minuteOptions
                        .where((m) => weeklyLabel(m) == label)
                        .firstOrNull ??
                    _minutes;
              }),
            ),
          ),
          DetailSection(
            title: 'Eğitim aşaman',
            child: DropdownButtonFormField<String>(
              key: const ValueKey('preference-stage'),
              initialValue: _stage,
              isExpanded: true,
              items: [
                for (final entry in stages.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (value) => _stage = value ?? '',
            ),
          ),
          DetailSection(
            title: 'Bildiğin diller',
            child: TextFormField(
              key: const ValueKey('preference-languages'),
              controller: _languages,
              decoration: const InputDecoration(
                hintText: 'Virgülle ayır: Java, Python',
              ),
              validator: (value) => _checkList(
                _items(value ?? '', ','),
                maxItems: 20,
                maxLength: 40,
              ),
            ),
          ),
          DetailSection(
            title: 'Önceden çalıştığın konular',
            child: TextFormField(
              key: const ValueKey('preference-topics'),
              controller: _topics,
              minLines: 3,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Her satıra bir konu',
              ),
              validator: (value) => _checkList(
                _items(value ?? '', '\n'),
                maxItems: 100,
                maxLength: 100,
              ),
            ),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}
