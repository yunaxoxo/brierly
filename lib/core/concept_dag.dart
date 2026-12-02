/// The prerequisite map. **The marked methods are yours to write.**
///
/// Acceptance tests: `test/core/concept_dag_test.dart`.
library;

import 'model.dart';

class CycleError extends Error {
  CycleError(this.path);

  /// The cycle the rejected edge would close, first concept repeated last.
  final List<String> path;

  @override
  String toString() => 'CycleError: ${path.join(' → ')}';
}

class ConceptDag {
  ConceptDag();

  /// Rebuild a map from data [addEdge] already accepted (saved or bundled), without re-checking it.
  ConceptDag.trusted(Iterable<Concept> concepts, Iterable<Edge> edges) {
    for (final c in concepts) {
      _concepts[c.id] = c;
    }
    _edges.addAll(edges);
  }

  final Map<String, Concept> _concepts = {};
  final List<Edge> _edges = [];

  Iterable<Concept> get concepts => _concepts.values;
  Iterable<Edge> get edges => _edges;
  Concept? concept(String id) => _concepts[id];

  void addConcept(Concept c) => _concepts[c.id] = c;

  /// Add `edge` unless it would close a cycle.
  ///
  /// Contract: throws [ArgumentError] for an unknown concept or a self-edge;
  /// throws [CycleError] naming the cycle if `edge.dependent` already reaches
  /// `edge.prerequisite`; a duplicate edge replaces the old one's strength.
  /// The graph is unchanged when it throws.
  ///
  /// Hint: the new edge closes a cycle exactly when the prerequisite is already
  /// reachable *from* the dependent. Which search finds that, and how do you
  /// recover the path to put in the error?
  void addEdge(Edge edge) {
    throw UnimplementedError('concept_dag.addEdge');
  }

  /// Every concept, prerequisites before dependents; ties broken by id, so the
  /// order is deterministic.
  ///
  /// Hint: Kahn's algorithm, with a priority queue or a sorted frontier for the ties.
  List<String> topologicalOrder() {
    throw UnimplementedError('concept_dag.topologicalOrder');
  }

  /// The length of the longest prerequisite chain ending at each concept (0 for
  /// concepts with no prerequisites). The map draws one column per depth.
  Map<String, int> depths() {
    throw UnimplementedError('concept_dag.depths');
  }

  /// Direct prerequisites of `id`, with their edge strengths.
  List<Edge> prerequisitesOf(String id) => [
    for (final e in _edges)
      if (e.dependent == id) e,
  ];
}
