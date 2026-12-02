/// Bayesian Knowledge Tracing: how likely the learner knows a concept. **Yours to write.**
///
/// Acceptance tests: `test/core/bkt_test.dart`.
library;

/// The four BKT parameters, each a probability.
class BktParams {
  const BktParams({
    this.init = 0.2,
    this.learn = 0.15,
    this.slip = 0.1,
    this.guess = 0.25,
  }) : assert(
         slip + guess < 1,
         'slip + guess must be below 1, or a right answer would be evidence against knowing',
       );

  /// P(known) before any evidence.
  final double init;

  /// P(learning the concept at one practice opportunity, if not yet known).
  final double learn;

  /// P(answering wrong while knowing it).
  final double slip;

  /// P(answering right while not knowing it).
  final double guess;
}

/// P(known | this answer), from P(known) before it. Bayes' rule over the two
/// hidden states, with slip and guess as the observation model.
///
/// Hint: write P(correct) as a sum over "knows" and "does not know" first.
double posterior(double pKnown, bool correct, BktParams p) {
  throw UnimplementedError('bkt.posterior');
}

/// P(known) after the practice opportunity itself: the learner may have learned it.
double afterOpportunity(double pKnownGivenAnswer, BktParams p) {
  throw UnimplementedError('bkt.afterOpportunity');
}

/// One full update: [posterior], then [afterOpportunity]. Returns a value in [0, 1].
double update(double pKnown, bool correct, BktParams p) {
  throw UnimplementedError('bkt.update');
}
