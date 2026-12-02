import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/concept_dag.dart';
import 'package:brierly/core/scheduler.dart';
import 'package:brierly/sample/sample.dart';

import '../stub.dart';

void main() {
  final dag = ConceptDag.trusted(sampleConcepts, sampleEdges);
  final skip = waitsOn(() => nextConcept(dag, sampleMastery, sampleDebt));

  test('repairs stack frames before recursion', () {
    // recursion has the most debt but its prerequisite (frames, 41%) is not ready; frames is.
    expect(nextConcept(dag, sampleMastery, sampleDebt), 'frames');
  }, skip: skip);

  test('nothing left when everything is mastered', () {
    final all = {for (final c in sampleConcepts) c.id: 0.99};
    expect(
      nextConcept(dag, all, {for (final c in sampleConcepts) c.id: 0.0}),
      isNull,
    );
  }, skip: skip);
}
