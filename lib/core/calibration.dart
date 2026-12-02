/// Calibration: does the learner's confidence mean what it says? **Yours to write.**
///
/// Acceptance tests: `test/core/calibration_test.dart`.
library;

import 'model.dart';

/// Mean of `(confidence − outcome)²` with outcome 1 for correct, 0 for wrong.
/// 0 is perfect; always answering 0.5 scores 0.25. Throws [ArgumentError] on no attempts.
double brierScore(List<Attempt> attempts) {
  throw UnimplementedError('calibration.brierScore');
}

/// One bin of a reliability diagram.
class Bin {
  const Bin({
    required this.lower,
    required this.upper,
    required this.count,
    required this.meanConfidence,
    required this.accuracy,
  });

  final double lower;
  final double upper;
  final int count;
  final double meanConfidence;
  final double accuracy;
}

/// [bins] equal-width confidence bins over [0, 1]; a confidence of exactly 1
/// falls in the last bin; empty bins are included with count 0.
List<Bin> reliability(List<Attempt> attempts, {int bins = 5}) {
  throw UnimplementedError('calibration.reliability');
}
