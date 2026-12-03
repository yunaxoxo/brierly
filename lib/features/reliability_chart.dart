import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/calibration.dart';
import 'theme.dart';

/// Stated confidence (across) against how often the learner was right (up). The diagonal is perfect
/// calibration; a point below it means "surer than right". Dot area follows the number of answers.
class ReliabilityChart extends StatelessWidget {
  const ReliabilityChart({super.key, required this.bins});

  final List<Bin> bins;

  @override
  Widget build(BuildContext context) {
    final used = bins.where((b) => b.count > 0).toList();
    return Semantics(
      label:
          'Reliability chart: ${[for (final b in used) '${(b.meanConfidence * 100).round()}% sure, right ${(b.accuracy * 100).round()}%'].join('; ')}',
      child: AspectRatio(
        aspectRatio: 1.6,
        child: CustomPaint(painter: _Painter(used)),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter(this.bins);

  final List<Bin> bins;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 32.0;
    final w = size.width - pad - 8;
    final h = size.height - pad - 8;
    // Confidence is asked from 50% (a guess) to 100%, so the x axis starts at 50%.
    Offset at(double x, double y) =>
        Offset(pad + (x - 0.5) / 0.5 * w, 8 + (1 - y) * h);

    final rule = Paint()..color = Palette.line;
    for (final v in [0.0, 0.5, 1.0]) {
      canvas.drawLine(at(0.5, v), at(1, v), rule);
      _label(canvas, '${(v * 100).round()}%', at(0.5, v) - const Offset(30, 7));
    }
    for (final v in [0.5, 0.75, 1.0]) {
      _label(canvas, '${(v * 100).round()}%', at(v, 0) + const Offset(-10, 6));
    }
    final diagonal = Paint()
      ..color = Palette.text2
      ..strokeWidth = 1;
    for (var t = 0.5; t < 1; t += 0.02) {
      canvas.drawLine(at(t, t), at(t + 0.01, t + 0.01), diagonal);
    }
    final most = bins.fold<int>(1, (m, b) => math.max(m, b.count));
    for (final b in bins) {
      final p = at(b.meanConfidence, b.accuracy);
      final over = b.accuracy < b.meanConfidence;
      canvas.drawLine(
        at(b.meanConfidence, b.meanConfidence),
        p,
        Paint()
          ..color = (over ? Palette.owed : Palette.known).withValues(alpha: 0.5)
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        p,
        4 + 6 * math.sqrt(b.count / most),
        Paint()..color = over ? Palette.owed : Palette.known,
      );
    }
  }

  void _label(Canvas canvas, String text, Offset at) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 12, color: Palette.text2),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(_Painter old) => old.bins != bins;
}

/// The one sentence worth saying about calibration: the bin furthest from the diagonal, if far enough to matter.
String? calibrationCallout(List<Bin> bins) {
  final telling = bins.where((b) => b.count >= 5).toList()
    ..sort(
      (a, b) => (b.meanConfidence - b.accuracy).abs().compareTo(
        (a.meanConfidence - a.accuracy).abs(),
      ),
    );
  if (telling.isEmpty) return null;
  final b = telling.first;
  final gap = b.meanConfidence - b.accuracy;
  if (gap.abs() < 0.1) return 'Your confidence matches your results.';
  final sure = '${(b.lower * 100).round()}–${(b.upper * 100).round()}% sure';
  final right = '${(b.accuracy * 100).round()}%';
  return gap > 0
      ? 'When you said $sure you were right $right of the time: surer than right.'
      : 'When you said $sure you were right $right of the time: righter than you thought.';
}
