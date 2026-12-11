import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tek seçimli filtre çipleri. [allLabel] verilirse başta "hepsi" çipi çıkar
/// ve seçiliyken [selected] `null` olur.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.allLabel,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;
  final String? allLabel;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, String? value) => ChoiceChip(
      label: Text(label),
      selected: selected == value,
      onSelected: (_) => onSelected(value),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      side: BorderSide(color: context.colors.border),
      backgroundColor: context.colors.surface,
      selectedColor: AppTone.blue.background(context),
    );

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (allLabel != null) chip(allLabel!, null),
        for (final option in options) chip(option, option),
      ],
    );
  }
}

/// Backend'in seviye adları, kolaydan zora.
const levelOrder = ['Başlangıç', 'Orta', 'İleri'];

/// Verilen seviyelerden bulunanları sırayla döndürür.
List<String> presentLevels(Iterable<String?> levels) {
  final found = levels.toSet();
  return levelOrder.where(found.contains).toList();
}
