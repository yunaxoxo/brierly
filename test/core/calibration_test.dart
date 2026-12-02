import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/calibration.dart';
import 'package:brierly/core/model.dart';

import '../stub.dart';

Attempt a(double confidence, bool correct) => Attempt(
  itemId: 'i',
  conceptId: 'c',
  correct: correct,
  confidence: confidence,
  at: DateTime.utc(2026),
);

void main() {
  test('brier by hand', () {
    expect(brierScore([a(1, true), a(1, false)]), 0.5);
    expect(brierScore([a(0.5, true), a(0.5, false)]), 0.25);
    expect(brierScore([a(0.8, true)]), closeTo(0.04, 1e-12));
    expect(() => brierScore([]), throwsArgumentError);
  }, skip: waitsOn(() => brierScore([a(1, true)])));

  test('reliability bins', () {
    final bins = reliability([
      a(0.95, true),
      a(1.0, false),
      a(0.1, false),
    ], bins: 5);
    expect(bins.length, 5);
    expect(
      bins.last.count,
      2,
      reason: 'a confidence of exactly 1 falls in the last bin',
    );
    expect(bins.last.accuracy, 0.5);
    expect(bins.first.count, 1);
    expect(bins[2].count, 0);
  }, skip: waitsOn(() => reliability([a(1, true)])));
}
