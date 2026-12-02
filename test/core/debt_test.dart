import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/concept_dag.dart';
import 'package:brierly/core/debt.dart';
import 'package:brierly/sample/sample.dart';

import '../stub.dart';

void main() {
  final dag = ConceptDag.trusted(sampleConcepts, sampleEdges);

  // The bundled sample's debt and attribution were computed from the definition by hand; they are the oracle.
  test('the sample map reproduces its documented debts', () {
    final d = knowledgeDebt(dag, sampleMastery);
    for (final MapEntry(:key, :value) in sampleDebt.entries) {
      expect(d[key], closeTo(value, 1e-3), reason: key);
    }
  }, skip: waitsOn(() => knowledgeDebt(dag, sampleMastery)));

  test('mastering a prerequisite never raises a dependent\'s debt', () {
    final before = knowledgeDebt(dag, sampleMastery);
    final after = knowledgeDebt(dag, {...sampleMastery, 'frames': 1.0});
    for (final id in before.keys) {
      expect(after[id]!, lessThanOrEqualTo(before[id]! + 1e-12), reason: id);
    }
  }, skip: waitsOn(() => knowledgeDebt(dag, sampleMastery)));

  test('a miss on recursion is mostly recursion itself, then stack frames', () {
    final why = explainMiss(dag, sampleMastery, 'recursion');
    expect(
      why.map((a) => a.conceptId),
      sampleExplanation.map((a) => a.conceptId),
    );
    for (final (i, a) in why.indexed) {
      expect(a.share, closeTo(sampleExplanation[i].share, 1e-3));
    }
    expect(why.fold<double>(0, (s, a) => s + a.share), closeTo(1, 1e-9));
  }, skip: waitsOn(() => explainMiss(dag, sampleMastery, 'recursion')));
}
