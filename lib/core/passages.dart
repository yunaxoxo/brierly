/// Cutting a Markdown document into passages by heading. **Yours to write.**
///
/// Deliberately simple and deterministic: no embeddings, no chunk sizes. A
/// passage is the text under one heading, up to the next heading of the same
/// or a higher level.
///
/// Acceptance tests: `test/core/passages_test.dart`.
library;

import 'model.dart';

/// Contract: passages cover the document's text from its first heading to its
/// end without gaps or overlaps; each passage's `text` equals
/// `document.text.substring(start, end)`; `headings` is the path of ATX headings
/// (`#` to `######`) in scope; headings inside fenced code blocks are not headings;
/// text before the first heading is one passage with an empty heading path;
/// ids are `'<documentId>#<index>'`.
List<Passage> splitByHeadings(Document document) {
  throw UnimplementedError('passages.splitByHeadings');
}
