/// Suggesting prerequisite edges from the shape of the learner's notes. **Yours to write.**
///
/// Notes are usually written in teaching order: within one section, what comes
/// first is what the next part builds on. So a concept whose passage directly
/// follows another concept's passage, under the same parent heading, is a
/// likely dependent of it. No model, no network; the learner accepts or
/// dismisses each suggestion, and only an accepted one enters the map.
///
/// Acceptance tests: `test/core/suggest_test.dart`.
library;

import 'concept_dag.dart';
import 'model.dart';

/// Suggested edges, each with `origin: EdgeOrigin.suggested` and `strength: 0.5`.
///
/// Contract:
/// * For concepts A and B, suggest `A → B` when one of A's passages and one of
///   B's passages are in the same document, have the same parent heading path
///   (every heading but the last), and A's passage is the nearest earlier
///   sibling of B's that belongs to any concept.
/// * Never suggest an edge the map already has (in either direction), a
///   self-edge, or one that `dag.addEdge` would refuse as a cycle.
/// * Ordered by document, then by position; no duplicates.
///
/// Hints: group passages by `(documentId, parent path)` first. What is a
/// passage's "nearest earlier sibling" when the section between them has no
/// concept? And how do you test "would close a cycle" without changing the map?
List<Edge> suggestFromHeadings(
  List<Passage> passages,
  List<Concept> concepts,
  ConceptDag dag,
) {
  throw UnimplementedError('suggest.suggestFromHeadings');
}
