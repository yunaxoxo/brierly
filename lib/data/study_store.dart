/// The app's state: imported material, the concept map, attempts, and everything derived from them. Finished.
///
/// Every derived value runs the hand-written core through [attempt]: while a
/// piece is unbuilt, the store returns labelled sample data (or nothing) and
/// says which piece is missing. The UI shows that label; it never presents
/// sample values as the learner's own.
library;

import 'package:flutter/foundation.dart';

import '../core/bkt.dart' as bkt;
import '../core/calibration.dart' as calibration;
import '../core/concept_dag.dart';
import '../core/debt.dart' as debt;
import '../core/model.dart';
import '../core/passages.dart' as cutter;
import '../core/scheduler.dart' as scheduler;
import '../core/stub.dart';
import '../core/suggest.dart' as suggest;
import '../sample/sample.dart';

class StudyStore extends ChangeNotifier {
  StudyStore.sample()
    : documents = [...sampleDocuments],
      passages = [...samplePassages],
      dag = ConceptDag.trusted(sampleConcepts, sampleEdges),
      items = [...sampleItems],
      attempts = [...sampleAttempts];

  final List<Document> documents;
  final List<Passage> passages;
  final ConceptDag dag;
  final List<Item> items;
  final List<Attempt> attempts;
  final bkt.BktParams params = const bkt.BktParams();

  Passage? passage(String id) => passages.where((p) => p.id == id).firstOrNull;

  /// P(known) per concept: every attempt, in time order, through BKT.
  Outcome<Map<String, double>> get mastery => attempt(() {
    final m = {for (final c in dag.concepts) c.id: params.init};
    final ordered = [...attempts]..sort((a, b) => a.at.compareTo(b.at));
    for (final a in ordered) {
      m[a.conceptId] = bkt.update(
        m[a.conceptId] ?? params.init,
        a.correct,
        params,
      );
    }
    return m;
  }, () => sampleMastery);

  Outcome<Map<String, int>> get depths =>
      attempt(dag.depths, () => sampleDepths);

  Outcome<Map<String, double>> get knowledgeDebt {
    final m = mastery;
    return attempt(() => debt.knowledgeDebt(dag, m.value), () => sampleDebt);
  }

  /// A concept the learner picked on the map; it overrides the scheduler until they answer once.
  String? _chosen;

  Outcome<String?> get next {
    if (_chosen != null) return Outcome(_chosen);
    final m = mastery;
    final d = knowledgeDebt;
    return attempt(
      () => scheduler.nextConcept(dag, m.value, d.value),
      () => 'frames',
    );
  }

  Outcome<List<Attribution>> explain(String conceptId) {
    final m = mastery;
    return attempt(
      () => debt.explainMiss(dag, m.value, conceptId),
      () => conceptId == 'recursion' ? sampleExplanation : const [],
    );
  }

  /// No sample stands in for the learner's calibration: it is theirs or nothing.
  Outcome<double?> get brier => attempt<double?>(
    () => attempts.isEmpty ? null : calibration.brierScore(attempts),
    () => null,
  );

  Outcome<List<calibration.Bin>> get reliability =>
      attempt(() => calibration.reliability(attempts), () => const []);

  /// Suggested edges from the order of the learner's notes, minus the ones dismissed this session.
  /// No sample stands in: suggestions are about the learner's own notes or nothing.
  Outcome<List<Edge>> get suggestions => attempt(
    () => [
      for (final e in suggest.suggestFromHeadings(
        passages,
        dag.concepts.toList(),
        dag,
      ))
        if (!_dismissed.contains('${e.prerequisite}→${e.dependent}')) e,
    ],
    () => const [],
  );

  final Set<String> _dismissed = {};

  void dismiss(Edge e) {
    _dismissed.add('${e.prerequisite}→${e.dependent}');
    notifyListeners();
  }

  /// Accepting makes it the learner's edge, checked like any other.
  String? accept(Edge e) => addEdge(
    Edge(
      prerequisite: e.prerequisite,
      dependent: e.dependent,
      strength: e.strength,
    ),
  );

  // Actions ------------------------------------------------------------------

  void practise(String conceptId) {
    _chosen = conceptId;
    notifyListeners();
  }

  void answer(Item item, int choice, double confidence) {
    _chosen = null;
    attempts.add(
      Attempt(
        itemId: item.id,
        conceptId: item.conceptId,
        correct: choice == item.answer,
        confidence: confidence,
        at: DateTime.now().toUtc(),
      ),
    );
    notifyListeners();
  }

  /// Returns null on success, or a sentence for the learner.
  String? addEdge(Edge edge) {
    try {
      dag.addEdge(edge);
    } on CycleError catch (e) {
      return 'That would make a loop: ${e.path.map((id) => dag.concept(id)?.title ?? id).join(' → ')}.';
    } on UnimplementedError catch (e) {
      return 'Adding prerequisites is not built yet (${e.message}).';
    } on ArgumentError catch (e) {
      return '${e.message}';
    }
    notifyListeners();
    return null;
  }

  /// Returns the number of passages, or a sentence explaining why nothing was imported.
  (int, String?) importMarkdown(String title, String text) {
    final doc = Document(
      id: 'doc${documents.length + 1}',
      title: title,
      text: text,
    );
    try {
      final cut = cutter.splitByHeadings(doc);
      documents.add(doc);
      passages.addAll(cut);
      notifyListeners();
      return (cut.length, null);
    } on UnimplementedError catch (e) {
      return (0, 'Importing is not built yet (${e.message}).');
    }
  }
}
