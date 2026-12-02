import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/bkt.dart';

import '../stub.dart';

void main() {
  const p = BktParams(init: 0.2, learn: 0.15, slip: 0.1, guess: 0.25);
  final skip = waitsOn(() => posterior(0.2, true, p));

  test('posterior by hand', () {
    // P(K|right) = .2·.9 / (.2·.9 + .8·.25) = .18 / .38
    expect(posterior(0.2, true, p), closeTo(0.18 / 0.38, 1e-9));
    // P(K|wrong) = .2·.1 / (.2·.1 + .8·.75) = .02 / .62
    expect(posterior(0.2, false, p), closeTo(0.02 / 0.62, 1e-9));
  }, skip: skip);

  test(
    'learning at the opportunity',
    () {
      expect(afterOpportunity(0.5, p), closeTo(0.5 + 0.5 * 0.15, 1e-9));
      expect(
        update(0.2, true, p),
        closeTo(afterOpportunity(posterior(0.2, true, p), p), 1e-12),
      );
    },
    skip:
        waitsOn(() => afterOpportunity(0.5, p)) ??
        waitsOn(() => update(0.2, true, p)),
  );

  test('a right answer never lowers P(known); a wrong one never raises the posterior', () {
    for (var k = 0.0; k <= 1.0; k += 0.05) {
      expect(update(k, true, p), greaterThanOrEqualTo(k - 1e-12));
      expect(posterior(k, false, p), lessThanOrEqualTo(k + 1e-12));
      expect(update(k, false, p), inInclusiveRange(0, 1));
    }
  }, skip: skip ?? waitsOn(() => update(0.2, true, p)));
}
