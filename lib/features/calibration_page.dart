import 'package:material_ui/material_ui.dart';

import '../core/calibration.dart' show Bin;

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
          style: text.bodyMedium?.copyWith(color: Palette.text2),
        ),
        const SizedBox(height: Space.s5),
        SampleNote(
          brier.missing ?? bins.missing,
          what: 'Your Brier score and chart appear once your answers can be scored',
        ),
        if (brier.value != null) ...[
          Text('Brier score', style: text.titleSmall),
          Text(brier.value!.toStringAsFixed(3), style: text.displaySmall),
          Text(
            '0 is perfect. Always answering "50% sure" scores 0.25.',
            style: text.bodySmall?.copyWith(color: Palette.text2),
          ),
        ],
        const SizedBox(height: Space.s6),
        Text('When you said…', style: text.titleSmall),
        if (bins.missing != null) ...[
          Text(
            'An example, not your answers: someone who is right less often than they feel. '
            'Across: how sure they said they were. Up: how often they were right. '
            'Dots below the dashed line mean overconfidence.',
            style: text.bodyMedium?.copyWith(color: Palette.text2),
          ),
          const SizedBox(height: Space.s3),
          const ReliabilityChart(bins: _example),
          const SizedBox(height: Space.s3),
        ],
        if (bins.value.any((b) => b.count > 0)) ...[
          ReliabilityChart(bins: bins.value),
          const SizedBox(height: Space.s3),
          if (calibrationCallout(bins.value) case final callout?)
            Text(callout, style: text.bodyMedium),
          const SizedBox(height: Space.s3),
        ],
        for (final b in bins.value.where((b) => b.count > 0))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.s1),
            child: Text(
              '${(b.lower * 100).round()}–${(b.upper * 100).round()}% sure: right ${(b.accuracy * 100).round()}% of ${b.count} times',
            ),
          ),
      ],
    );
  }
}

/// Illustration only: fixed numbers drawn to show the chart's shape, never computed from attempts.
const _example = [
  Bin(lower: 0.5, upper: 0.6, count: 6, meanConfidence: 0.55, accuracy: 0.5),
  Bin(lower: 0.6, upper: 0.7, count: 9, meanConfidence: 0.65, accuracy: 0.56),
  Bin(lower: 0.7, upper: 0.8, count: 12, meanConfidence: 0.75, accuracy: 0.58),
  Bin(lower: 0.8, upper: 0.9, count: 10, meanConfidence: 0.85, accuracy: 0.7),
  Bin(lower: 0.9, upper: 1.0, count: 8, meanConfidence: 0.95, accuracy: 0.75),
];
