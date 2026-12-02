/// The data brierly is made of. Finished: plain immutable values, no Flutter.
library;

/// A slice of an imported Markdown document, with exact character offsets.
class Passage {
  const Passage({
    required this.id,
    required this.documentId,
    required this.headings,
    required this.start,
    required this.end,
    required this.text,
  });

  final String id;
  final String documentId;

  /// The heading path in scope, outermost first: `['Recursion', 'Base cases']`.
  final List<String> headings;

  /// `text == document.substring(start, end)`.
  final int start;
  final int end;
  final String text;
}

class Document {
  const Document({required this.id, required this.title, required this.text});

  final String id;
  final String title;
  final String text;
}

class Concept {
  const Concept({
    required this.id,
    required this.title,
    this.passageIds = const [],
  });

  final String id;
  final String title;

  /// Where the learner's own material explains this concept.
  final List<String> passageIds;
}

/// Who proposed an edge. Only the learner's edges are part of the map until accepted.
enum EdgeOrigin { learner, suggested }

/// `prerequisite` must be understood before `dependent`.
class Edge {
  const Edge({
    required this.prerequisite,
    required this.dependent,
    this.strength = 1.0,
    this.origin = EdgeOrigin.learner,
  });

  final String prerequisite;
  final String dependent;

  /// How much the dependent relies on the prerequisite, in (0, 1].
  final double strength;
  final EdgeOrigin origin;
}

/// One practice question, tied to a concept and to the passage that answers it.
class Item {
  const Item({
    required this.id,
    required this.conceptId,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.passageId,
  });

  final String id;
  final String conceptId;
  final String prompt;
  final List<String> choices;
  final int answer;
  final String passageId;
}

/// One answer, with how sure the learner said they were.
class Attempt {
  const Attempt({
    required this.itemId,
    required this.conceptId,
    required this.correct,
    required this.confidence,
    required this.at,
  });

  final String itemId;
  final String conceptId;
  final bool correct;

  /// The learner's stated probability of being right, in [0, 1].
  final double confidence;
  final DateTime at;
}

/// How much of a concept's weakness a miss is attributed to one prerequisite.
class Attribution {
  const Attribution({required this.conceptId, required this.share});

  final String conceptId;

  /// In [0, 1]; the shares of one explanation sum to 1.
  final double share;
}
