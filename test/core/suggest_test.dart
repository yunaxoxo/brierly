import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/concept_dag.dart';
import 'package:brierly/core/model.dart';
import 'package:brierly/core/suggest.dart';
import 'package:brierly/sample/sample.dart';

import '../stub.dart';

void main() {
  final empty = ConceptDag.trusted(sampleConcepts, const []);
  final skip = waitsOn(
    () => suggestFromHeadings(samplePassages, sampleConcepts, empty),
  );

  test('the sample notes suggest the four edges their order implies', () {
    final got = suggestFromHeadings(samplePassages, sampleConcepts, empty);
    expect(got.map((e) => '${e.prerequisite}→${e.dependent}').toList(), [
      'calls→frames',
      'frames→scope',
      'base→recursion',
      'recursion→backtracking',
    ]);
    expect(
      got.every((e) => e.origin == EdgeOrigin.suggested && e.strength == 0.5),
      isTrue,
    );
  }, skip: skip);

  test('edges already on the map are not suggested again', () {
    final full = ConceptDag.trusted(sampleConcepts, sampleEdges);
    expect(suggestFromHeadings(samplePassages, sampleConcepts, full), isEmpty);
  }, skip: skip);

  test('a suggestion that would close a cycle is left out', () {
    final reversed = ConceptDag.trusted(sampleConcepts, const [
      Edge(prerequisite: 'frames', dependent: 'calls'),
    ]);
    final got = suggestFromHeadings(samplePassages, sampleConcepts, reversed);
    expect(
      got.any((e) => e.prerequisite == 'calls' && e.dependent == 'frames'),
      isFalse,
    );
  }, skip: skip);
}
