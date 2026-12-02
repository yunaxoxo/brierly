/// The closed catalog of practice cards an AI tutor may ask for. **`parse` is yours; the catalog is finished.**
///
/// A model never sends free text or arbitrary UI: it sends a small JSON object
/// naming one card from this catalog, with fields the card defines, and every
/// card must cite a passage the learner imported. Anything else is refused and
/// the app falls back to a card it builds itself.
///
/// Acceptance tests: `test/core/intervention_test.dart`.
library;

import 'model.dart';

sealed class Intervention {
  const Intervention(this.conceptId, this.passageId);

  final String conceptId;

  /// Every card cites the learner's own material.
  final String passageId;
}

/// "Before this, check you can do that": compare a concept with its prerequisite.
class PrerequisiteCompare extends Intervention {
  const PrerequisiteCompare(
    super.conceptId,
    super.passageId, {
    required this.prerequisiteId,
    required this.question,
  });

  final String prerequisiteId;
  final String question;
}

/// Step through a worked example one line at a time.
class TraceStepper extends Intervention {
  const TraceStepper(super.conceptId, super.passageId, {required this.steps});

  final List<String> steps;
}

/// Ask how sure the learner is before showing the answer.
class ConfidenceProbe extends Intervention {
  const ConfidenceProbe(
    super.conceptId,
    super.passageId, {
    required this.question,
  });

  final String question;
}

/// Show the cited passage and ask the learner to confirm it supports a claim.
class CitationCheck extends Intervention {
  const CitationCheck(super.conceptId, super.passageId, {required this.claim});

  final String claim;
}

class InterventionError implements Exception {
  InterventionError(this.reason);
  final String reason;
  @override
  String toString() => 'InterventionError: $reason';
}

/// Turn a model's JSON into a card, or refuse it.
///
/// Contract: `json['card']` names one of the four cards (`prerequisite_compare`,
/// `trace_stepper`, `confidence_probe`, `citation_check`); every field the card
/// needs is present with the right type and no unknown field is present; the
/// concept, any prerequisite and the passage all exist in [concepts] and
/// [passages]; strings are non-empty and at most 500 characters; a trace has 1
/// to 12 steps. Otherwise throws [InterventionError] with the first reason.
Intervention parse(
  Map<String, Object?> json,
  Map<String, Concept> concepts,
  Map<String, Passage> passages,
) {
  throw UnimplementedError('intervention.parse');
}

/// The card the app shows when there is no model, or the model's card was refused. Finished.
Intervention fallback(Concept concept) => ConfidenceProbe(
  concept.id,
  concept.passageIds.isEmpty ? '' : concept.passageIds.first,
  question:
      'How sure are you that you could explain ${concept.title} to someone else?',
);
