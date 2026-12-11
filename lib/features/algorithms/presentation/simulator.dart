import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/filter_chips.dart';
import '../data/simulation.dart';

const simulationSpeeds = {
  'Yavaş': Duration(milliseconds: 1400),
  'Normal': Duration(milliseconds: 800),
  'Hızlı': Duration(milliseconds: 350),
};

/// Çubuklarla adım adım arama/sıralama gösterimi.
class AlgorithmSimulator extends StatefulWidget {
  const AlgorithmSimulator({super.key, required this.kind, this.random});

  final SimulationKind kind;

  /// Testlerde sabit dizi üretmek için.
  final Random? random;

  @override
  State<AlgorithmSimulator> createState() => _AlgorithmSimulatorState();
}

class _AlgorithmSimulatorState extends State<AlgorithmSimulator> {
  late final Random _random = widget.random ?? Random();
  late ArraySimulation _simulation = randomSimulation(widget.kind, _random);
  int _index = 0;
  String _speed = 'Normal';
  Timer? _timer;

  bool get _playing => _timer != null;
  bool get _atEnd => _index == _simulation.steps.length - 1;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(simulationSpeeds[_speed]!, (_) {
      setState(() {
        if (!_atEnd) _index++;
        if (_atEnd) _stop();
      });
    });
  }

  void _togglePlay() => setState(() {
    if (_playing) {
      _stop();
      return;
    }
    // Bitmiş gösterim baştan oynatılır.
    if (_atEnd) _index = 0;
    _start();
  });

  void _move(int delta) => setState(() {
    _stop();
    _index = (_index + delta).clamp(0, _simulation.steps.length - 1);
  });

  void _newArray() => setState(() {
    _stop();
    _index = 0;
    _simulation = randomSimulation(widget.kind, _random);
  });

  void _setSpeed(String? speed) => setState(() {
    _speed = speed ?? _speed;
    if (_playing) _start();
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final step = _simulation.steps[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_simulation.target != null) ...[
          Text('Aranan: ${_simulation.target}', style: text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
        ],
        _Bars(step),
        const SizedBox(height: AppSpacing.sm),
        _Legend(widget.kind),
        const SizedBox(height: AppSpacing.md),
        Text(step.message, style: text.bodyLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Adım ${_index + 1} / ${_simulation.steps.length}',
          style: text.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Önceki adım',
              icon: const Icon(Icons.skip_previous),
              onPressed: _index == 0 ? null : () => _move(-1),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: _playing ? 'Durdur' : 'Oynat',
              icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
              onPressed: _togglePlay,
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: 'Sonraki adım',
              icon: const Icon(Icons.skip_next),
              onPressed: _atEnd ? null : () => _move(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChips(
              options: simulationSpeeds.keys.toList(),
              selected: _speed,
              onSelected: _setSpeed,
            ),
            TextButton.icon(
              onPressed: _newArray,
              icon: const Icon(Icons.shuffle),
              label: const Text('Yeni dizi'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bir elemanın o adımdaki rengi.
Color barColor(BuildContext context, SimStep step, int i) {
  if (step.swapped.contains(i)) return AppTone.purple.foreground(context);
  if (step.compared.contains(i)) return AppTone.orange.foreground(context);
  if (step.done.contains(i)) return AppTone.green.foreground(context);
  if (step.excluded.contains(i)) return context.colors.progressTrack;
  return context.colors.primary;
}

class _Bars extends StatelessWidget {
  const _Bars(this.step);

  final SimStep step;

  static const _height = 140.0;

  @override
  Widget build(BuildContext context) {
    final highest = step.values.reduce(max);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Semantics(
      label: 'Dizi: ${step.values.join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < step.values.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        key: ValueKey('bar-$i'),
                        duration: duration,
                        height: _height * step.values[i] / highest,
                        decoration: BoxDecoration(
                          color: barColor(context, step, i),
                          borderRadius: BorderRadius.circular(AppRadius.tag),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FittedBox(
                        child: Text(
                          '${step.values[i]}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.kind);

  final SimulationKind kind;

  @override
  Widget build(BuildContext context) {
    Widget item(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        item(AppTone.orange.foreground(context), 'Karşılaştırılan'),
        if (!kind.isSearch)
          item(AppTone.purple.foreground(context), 'Yer değiştiren'),
        item(
          AppTone.green.foreground(context),
          kind.isSearch ? 'Bulunan' : 'Yerine oturan',
        ),
        if (kind.isSearch) item(context.colors.progressTrack, 'Elenen'),
      ],
    );
  }
}
