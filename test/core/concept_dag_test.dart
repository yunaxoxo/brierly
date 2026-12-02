import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/concept_dag.dart';
import 'package:brierly/core/model.dart';

import '../stub.dart';

ConceptDag chain() {
  final dag = ConceptDag();
  for (final id in ['a', 'b', 'c', 'd']) {
    dag.addConcept(Concept(id: id, title: id.toUpperCase()));
  }
  return dag;
}

void main() {
  final skip = waitsOn(
    () => chain().addEdge(const Edge(prerequisite: 'a', dependent: 'b')),
  );

  test('a cycle is refused, named, and changes nothing', () {
    final dag = chain()
      ..addEdge(const Edge(prerequisite: 'a', dependent: 'b'))
      ..addEdge(const Edge(prerequisite: 'b', dependent: 'c'));
    expect(
      () => dag.addEdge(const Edge(prerequisite: 'c', dependent: 'a')),
      throwsA(
        isA<CycleError>().having((e) => e.path, 'path', ['a', 'b', 'c', 'a']),
      ),
    );
    expect(dag.edges.length, 2);
  }, skip: skip);

  test('self-edges and unknown concepts are argument errors', () {
    final dag = chain();
    expect(
      () => dag.addEdge(const Edge(prerequisite: 'a', dependent: 'a')),
      throwsArgumentError,
    );
    expect(
      () => dag.addEdge(const Edge(prerequisite: 'a', dependent: 'zz')),
      throwsArgumentError,
    );
  }, skip: skip);

  test('topological order puts prerequisites first and breaks ties by id', () {
    final dag = chain()
      ..addEdge(const Edge(prerequisite: 'c', dependent: 'b'))
      ..addEdge(const Edge(prerequisite: 'd', dependent: 'b'));
    expect(dag.topologicalOrder(), ['a', 'c', 'd', 'b']);
  }, skip: skip);

  test('depth is the longest prerequisite chain', () {
    final dag = chain()
      ..addEdge(const Edge(prerequisite: 'a', dependent: 'b'))
      ..addEdge(const Edge(prerequisite: 'b', dependent: 'd'))
      ..addEdge(const Edge(prerequisite: 'a', dependent: 'd'));
    expect(dag.depths(), {'a': 0, 'b': 1, 'c': 0, 'd': 2});
  }, skip: skip);
}
