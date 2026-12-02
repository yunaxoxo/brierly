import 'package:material_ui/material_ui.dart';

import '../data/study_store.dart';
import 'app.dart';
import 'reliability_chart.dart';
import 'sample_note.dart';
import 'theme.dart';

/// Does "90% sure" mean right nine times in ten? Only ever the learner's own numbers.
class CalibrationPage extends StatelessWidget {
  const CalibrationPage({super.key, required this.store});

  final StudyStore store;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final brier = store.brier;
    final bins = store.reliability;
    final right = store.attempts.where((a) => a.correct).length;
    return PageFrame(
      title: 'Calibration',
      children: [
        Text(
          '${store.attempts.length} answers, $right right',
          style: text.bodyMedium?.copyWith(color: Palette.meta),
        ),
        const SizedBox(height: 20),
        Text('Brier score', style: text.titleSmall),
        SampleNote(brier.missing, what: 'Shown once it can be computed'),
        if (brier.missing != null)
          Text(
            'Once it is built, this page shows how often you were right at each level of confidence, '
            'so "90% sure" can be checked against your own answers.',
            style: text.bodyMedium,
          ),
        if (brier.value != null) ...[
          Text(brier.value!.toStringAsFixed(3), style: text.displaySmall),
          Text(
            '0 is perfect. Always answering "50% sure" scores 0.25.',
            style: text.bodySmall?.copyWith(color: Palette.meta),
          ),
        ],
        const SizedBox(height: 24),
        Text('When you said…', style: text.titleSmall),
        SampleNote(bins.missing, what: 'Shown once it can be computed'),
        if (bins.value.any((b) => b.count > 0)) ...[
          ReliabilityChart(bins: bins.value),
          const SizedBox(height: 12),
          if (calibrationCallout(bins.value) case final callout?)
            Text(callout, style: text.bodyMedium),
          const SizedBox(height: 12),
        ],
        for (final b in bins.value.where((b) => b.count > 0))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              '${(b.lower * 100).round()}–${(b.upper * 100).round()}% sure: right ${(b.accuracy * 100).round()}% of ${b.count} times',
            ),
          ),
      ],
    );
  }
}
