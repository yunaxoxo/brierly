/// Where the store's data lives between launches. **The Drift ORM implementation is yours (Phase 5).**
///
/// The store keeps everything in memory today. Persistence uses the Drift ORM
/// (the `drift` Dart package, unrelated to any other project of that name) over
/// SQLite: tables for documents, passages, concepts, edges, items and attempts,
/// attempts written before the UI reports them saved.
library;

import '../core/model.dart';

abstract interface class Persistence {
  Future<void> saveAttempt(Attempt attempt);
  Future<void> saveEdge(Edge edge);
  Future<void> saveDocument(Document document, List<Passage> passages);
}

/// TODO(you): add `drift`, `drift_flutter` and (dev) `drift_dev`, `build_runner`
/// to pubspec.yaml, define the tables, run `dart run build_runner build`, and
/// implement this class. Then give StudyStore a Persistence.
class DriftPersistence implements Persistence {
  @override
  Future<void> saveAttempt(Attempt attempt) =>
      throw UnimplementedError('persistence.saveAttempt');

  @override
  Future<void> saveEdge(Edge edge) =>
      throw UnimplementedError('persistence.saveEdge');

  @override
  Future<void> saveDocument(Document document, List<Passage> passages) =>
      throw UnimplementedError('persistence.saveDocument');
}
