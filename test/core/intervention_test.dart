import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/intervention.dart';
import 'package:brierly/sample/sample.dart';

import '../stub.dart';

void main() {
  final concepts = {for (final c in sampleConcepts) c.id: c};
  final passages = {for (final p in samplePassages) p.id: p};
  final ok = <String, Object?>{
    'card': 'prerequisite_compare',
    'concept': 'recursion',
    'prerequisite': 'frames',
    'passage': samplePassages.first.id,
    'question':
        'What does each recursive call get that keeps its variables apart?',
  };
  final skip = waitsOn(() => parse(ok, concepts, passages));

  test('a valid card parses into its type', () {
    final card = parse(ok, concepts, passages);
    expect(
      card,
      isA<PrerequisiteCompare>().having(
        (c) => c.prerequisiteId,
        'prerequisite',
        'frames',
      ),
    );
  }, skip: skip);

  for (final (name, bad) in [
    ('an unknown card', {...ok, 'card': 'free_text'}),
    ('an unknown field', {...ok, 'html': '<b>hi</b>'}),
    ('a missing field', {...ok}..remove('question')),
    ('a passage the learner never imported', {...ok, 'passage': 'elsewhere#0'}),
    ('an unknown concept', {...ok, 'concept': 'quantum'}),
    ('an empty string', {...ok, 'question': ''}),
  ]) {
    test('refuses $name', () {
      expect(
        () => parse(bad, concepts, passages),
        throwsA(isA<InterventionError>()),
      );
    }, skip: skip);
  }
}
