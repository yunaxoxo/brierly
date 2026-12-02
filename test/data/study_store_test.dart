import 'package:flutter_test/flutter_test.dart';
import 'package:brierly/data/study_store.dart';

void main() {
  test('a concept picked on the map is practised next, once', () {
    final store = StudyStore.sample();
    store.practise('base');
    expect(store.next.value, 'base');
    expect(store.next.isSample, isFalse);
    store.answer(store.items.first, 0, 0.5);
    expect(store.next.value, isNot('base'));
  });
}
