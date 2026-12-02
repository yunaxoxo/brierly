/// Knowledge Debt: how much unlearned prerequisite sits under each concept. **Yours to write.**
///
/// Acceptance tests: `test/core/debt_test.dart`.
library;

import 'concept_dag.dart';
import 'model.dart';

/// Each concept's debt: its own gap `1 − P(known)`, plus each ancestor's gap,
/// each ancestor counted **once**, weighted by its strongest path to the concept.
///
/// A path's weight is the product, over its edges, of `decay × strength`; an
/// ancestor's weight is the largest weight among its paths (so a shared
/// ancestor reached by two routes is not counted twice). The concept itself
/// has weight 1.
///
/// Contract: every concept in the DAG has an entry; a concept with mastery 1
/// and no prerequisites has debt 0; increasing any concept's mastery never
/// increases any debt; the result is finite on any DAG. Concepts missing from
/// [mastery] count as P(known) = 0.
///
/// Hint: for one concept, the strongest-path weights of its ancestors satisfy a
/// recurrence over the reverse topological order. Why would a plain recursive
/// sum over prerequisites' debts count a diamond's top twice?
Map<String, double> knowledgeDebt(
  ConceptDag dag,
  Map<String, double> mastery, {
  double decay = 0.5,
}) {
  throw UnimplementedError('debt.knowledgeDebt');
}

/// Why the learner probably missed a question on [conceptId]: each term of the
/// concept's debt (its own gap, and each ancestor's weighted gap) as a share of
/// the total, largest first, shares summing to 1. Terms of 0 are left out; an
/// empty list if the debt is 0.
List<Attribution> explainMiss(
  ConceptDag dag,
  Map<String, double> mastery,
  String conceptId, {
  double decay = 0.5,
}) {
  throw UnimplementedError('debt.explainMiss');
}
