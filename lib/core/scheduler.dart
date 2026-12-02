/// What to practise next. **Yours to write.**
///
/// Acceptance tests: `test/core/scheduler_test.dart`.
library;

import 'concept_dag.dart';

/// The concept to practise next: the one with the most debt among concepts
/// whose prerequisites are all at least [ready] mastered (so the learner is
/// never sent to something they cannot yet do); ties broken by topological order.
/// Returns null when every concept is mastered above [done].
///
/// Hint: which is the better repair for a learner stuck on recursion, more
/// recursion questions or the stack-frame question underneath? Say how your rule
/// picks the second.
String? nextConcept(
  ConceptDag dag,
  Map<String, double> mastery,
  Map<String, double> debt, {
  double ready = 0.6,
  double done = 0.95,
}) {
  throw UnimplementedError('scheduler.nextConcept');
}
