import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/core/model.dart';
import 'package:brierly/core/passages.dart';
import 'package:brierly/sample/sample.dart';

import '../stub.dart';

void main() {
  final skip = waitsOn(() => splitByHeadings(sampleDocuments.first));

  test('the sample notes split into the bundled passages exactly', () {
    final got = [for (final d in sampleDocuments) ...splitByHeadings(d)];
    expect(
      got.map((p) => [p.id, p.headings, p.start, p.end]).toList(),
      samplePassages.map((p) => [p.id, p.headings, p.start, p.end]).toList(),
    );
  }, skip: skip);

  test('offsets are exact, contiguous, and code fences hide headings', () {
    const text = 'Intro line\n# A\none\n```\n# not a heading\n```\n## B\ntwo\n';
    const doc = Document(id: 'd', title: 't', text: text);
    final ps = splitByHeadings(doc);
    expect(ps.map((p) => p.headings).toList(), [
      <String>[],
      ['A'],
      ['A', 'B'],
    ]);
    expect(ps.first.start, 0);
    expect(ps.last.end, text.length);
    for (final (i, p) in ps.indexed) {
      expect(p.text, text.substring(p.start, p.end));
      if (i > 0) expect(p.start, ps[i - 1].end);
    }
  }, skip: skip);
}
