import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../ai/data/ai_context.dart';
import '../../auth/presentation/auth_form_layout.dart';
import '../../profile/data/preferences_repository.dart';

/// Backend `seviye` alanını serbest metin olarak alır; bunlar içeriklerinde
/// kullandığı üç seviyedir.
const levelOptions = ['Başlangıç', 'Orta', 'İleri'];

/// `hedef` de serbest metindir; öneriler yalnızca yazmayı kolaylaştırır.
const goalSuggestions = ['İş bulmak', 'Staj'];

const weeklyHourOptions = [2, 5, 10, 20];

/// Alan seçmek için zorunlu tercihleri sorar. Kaydedilirse `true` döner.
Future<bool> showSelectAreaSheet(
  BuildContext context, {
  required int areaId,
  required String areaName,
  required UserPreferences current,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    backgroundColor: context.colors.surface,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) =>
        _SelectAreaForm(areaId: areaId, areaName: areaName, current: current),
  );
  return saved ?? false;
}

class _SelectAreaForm extends ConsumerStatefulWidget {
  const _SelectAreaForm({
    required this.areaId,
    required this.areaName,
    required this.current,
  });

  final int areaId;
  final String areaName;
  final UserPreferences current;

  @override
  ConsumerState<_SelectAreaForm> createState() => _SelectAreaFormState();
}

class _SelectAreaFormState extends ConsumerState<_SelectAreaForm> {
  late String? _level = levelOptions.contains(widget.current.level)
      ? widget.current.level
      : null;
  late final _goal = TextEditingController(text: widget.current.goal);
  late int? _minutes = widget.current.weeklyMinutes;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _goal.dispose();
    super.dispose();
  }

  bool get _complete =>
      _level != null && _goal.text.trim().isNotEmpty && _minutes != null;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    String? failure;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .selectArea(
            areaId: widget.areaId,
            level: _level!,
            goal: _goal.text.trim(),
            weeklyMinutes: _minutes!,
          );
      // AI koçu eski alan ve hedefle yanıt vermesin.
      container.invalidate(coachContextLoaderProvider);
    } on ApiException catch (error) {
      failure = error.message;
    } catch (_) {
      failure = 'Kaydedilemedi. Lütfen tekrar dene.';
    }
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Mevcut süre seçeneklerde yoksa o da gösterilir.
    final minuteOptions = {
      for (final hours in weeklyHourOptions) hours * 60,
      ?widget.current.weeklyMinutes,
    }.toList()..sort();

    Widget label(String value) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(value, style: text.labelLarge),
    );

    return PopScope(
      // Kaydederken yanlışlıkla kapanmasın.
      canPop: !_saving,
      child: Padding(
        // Klavye açılınca form yukarı kayar.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.areaName, style: text.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Yolunu başlatmak için birkaç bilgi gerekiyor.',
                style: text.bodySmall,
              ),
              label('Seviyen'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final level in levelOptions)
                    ChoiceChip(
                      label: Text(level),
                      selected: _level == level,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() => _level = level),
                    ),
                ],
              ),
              label('Hedefin'),
              TextField(
                controller: _goal,
                enabled: !_saving,
                maxLength: 80,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Örneğin: İş bulmak',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final goal in goalSuggestions)
                    ActionChip(
                      label: Text(goal),
                      onPressed: _saving
                          ? null
                          : () => setState(() => _goal.text = goal),
                    ),
                ],
              ),
              label('Haftalık çalışma süren'),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final minutes in minuteOptions)
                    ChoiceChip(
                      label: Text(weeklyLabel(minutes)),
                      selected: _minutes == minutes,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() => _minutes = minutes),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_error != null) AuthBanner(message: _error!),
              SizedBox(
                width: double.infinity,
                child: _complete
                    ? SubmitButton(
                        label: 'Kaydet',
                        loading: _saving,
                        onPressed: _save,
                      )
                    : const FilledButton(
                        onPressed: null,
                        child: Text('Kaydet'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String weeklyLabel(int minutes) =>
    minutes % 60 == 0 ? '${minutes ~/ 60} saat' : '$minutes dakika';
