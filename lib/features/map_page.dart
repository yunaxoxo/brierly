import 'package:material_ui/material_ui.dart';

import '../core/model.dart';
import '../data/study_store.dart';
import 'app.dart';
import 'sample_note.dart';
import 'theme.dart';

const _nodeW = 136.0;
const _nodeH = 64.0;
const _colGap = 40.0;
const _arcRoom = 72.0; // below the last row, for edges that skip columns
const _rowGap = 18.0;

/// The prerequisite map: one column per depth, prerequisites on the left, fill by mastery,
/// an amber bar for knowledge debt. Tap a concept to see why it is weak and add prerequisites.
class MapPage extends StatelessWidget {
  const MapPage({super.key, required this.store});

  final StudyStore store;

  @override
  Widget build(BuildContext context) {
    final depths = store.depths;
    final mastery = store.mastery;
    final debt = store.knowledgeDebt;
    final maxDebt = debt.value.values.fold<double>(0, (a, b) => a > b ? a : b);

    final columns = <int, List<Concept>>{};
    for (final c in store.dag.concepts) {
      columns.putIfAbsent(depths.value[c.id] ?? 0, () => []).add(c);
    }
    final positions = <String, Offset>{};
    for (final MapEntry(key: depth, value: concepts) in columns.entries) {
      concepts.sort((a, b) => a.title.compareTo(b.title));
      for (final (row, c) in concepts.indexed) {
        positions[c.id] = Offset(
          depth * (_nodeW + _colGap),
          row * (_nodeH + _rowGap),
        );
      }
    }
    final width =
        (columns.keys.fold(0, (a, b) => a > b ? a : b) + 1) *
        (_nodeW + _colGap);
    final height =
        columns.values.fold(0, (a, b) => a > b.length ? a : b.length) *
            (_nodeH + _rowGap) +
        _arcRoom;
    final missing = depths.missing ?? mastery.missing ?? debt.missing;

    return PageFrame(
      title: 'Map',
      children: [
        SampleNote(missing, what: 'Sample layout and scores'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _Edges(
                      store.dag.edges.toList(),
                      positions,
                      height - _arcRoom,
                    ),
                  ),
                ),
                for (final c in store.dag.concepts)
                  Positioned(
                    left: positions[c.id]!.dx,
                    top: positions[c.id]!.dy,
                    child: _Node(
                      concept: c,
                      mastery: mastery.value[c.id] ?? 0,
                      debtShare: maxDebt == 0
                          ? 0
                          : (debt.value[c.id] ?? 0) / maxDebt,
                      onTap: () => _details(context, c),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Fill: how well you know it. Amber bar: how much unlearned material sits underneath it.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Palette.meta),
        ),
        _Suggestions(store: store),
      ],
    );
  }

  void _details(BuildContext context, Concept c) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ConceptSheet(store: store, concept: c),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.concept,
    required this.mastery,
    required this.debtShare,
    required this.onTap,
  });

  final Concept concept;
  final double mastery;
  final double debtShare;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = masteryColor(mastery);
    return Semantics(
      button: true,
      label: '${concept.title}, ${(mastery * 100).round()} percent known',
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: SizedBox(
            width: _nodeW,
            height: _nodeH,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    concept.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: onMastery(mastery),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${(mastery * 100).round()}% known',
                    style: TextStyle(color: onMastery(mastery), fontSize: 12),
                  ),
                  const Spacer(),
                  FractionallySizedBox(
                    widthFactor: debtShare.clamp(0.02, 1),
                    child: Container(height: 4, color: Palette.owed),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Edges extends CustomPainter {
  _Edges(this.edges, this.positions, this.floor);

  final List<Edge> edges;
  final Map<String, Offset> positions;

  /// The bottom of the lowest row: arcs run below it.
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Palette.meta.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke;
    for (final e in edges) {
      final a = positions[e.prerequisite];
      final b = positions[e.dependent];
      if (a == null || b == null) continue;
      line.strokeWidth = 1 + 2 * e.strength;
      final span = ((b.dx - a.dx) / (_nodeW + _colGap)).round();
      if (span <= 1) {
        // Adjacent columns: right edge to left edge.
        final from = a + const Offset(_nodeW, _nodeH / 2);
        final to = b + const Offset(0, _nodeH / 2);
        final mid = (from.dx + to.dx) / 2;
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..cubicTo(mid, from.dy, mid, to.dy, to.dx, to.dy),
          line,
        );
        _arrow(canvas, to, const Offset(1, 0), line);
      } else {
        // Skipping columns: from the right edge's lower corner, arcing below every row, up into the target's
        // bottom, so it never passes behind a node (including others in the source's own column).
        final from = a + const Offset(_nodeW, _nodeH - 12);
        final to = b + const Offset(_nodeW / 2, _nodeH);
        final below = floor + 8.0 * span;
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..cubicTo(from.dx + 24, below, to.dx, below, to.dx, to.dy),
          line,
        );
        _arrow(canvas, to, const Offset(0, -1), line);
      }
    }
  }

  /// A small filled arrowhead at [tip], pointing along [dir] (a unit vector): prerequisite → dependent.
  void _arrow(Canvas canvas, Offset tip, Offset dir, Paint line) {
    final back = tip - dir * 9;
    final side = Offset(-dir.dy, dir.dx) * 5;
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(back.dx + side.dx, back.dy + side.dy)
        ..lineTo(back.dx - side.dx, back.dy - side.dy)
        ..close(),
      Paint()..color = line.color,
    );
  }

  @override
  bool shouldRepaint(_Edges old) =>
      old.edges != edges || old.positions != positions || old.floor != floor;
}

class _ConceptSheet extends StatefulWidget {
  const _ConceptSheet({required this.store, required this.concept});

  final StudyStore store;
  final Concept concept;

  @override
  State<_ConceptSheet> createState() => _ConceptSheetState();
}

class _ConceptSheetState extends State<_ConceptSheet> {
  String? _problem;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = widget.concept;
    final text = Theme.of(context).textTheme;
    final why = store.explain(c.id);
    final prereqs = store.dag.prerequisitesOf(c.id);
    final candidates = store.dag.concepts.where(
      (o) => o.id != c.id && prereqs.every((e) => e.prerequisite != o.id),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.title, style: text.titleLarge),
          const SizedBox(height: 12),
          Text('Where the weakness comes from', style: text.titleSmall),
          const SizedBox(height: 4),
          SampleNote(why.missing),
          if (why.value.isEmpty)
            Text('Nothing owed here yet.', style: text.bodyMedium),
          for (final a in why.value)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: Text(
                      store.dag.concept(a.conceptId)?.title ?? a.conceptId,
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: a.share,
                      color: Palette.owed,
                      backgroundColor: Palette.rule,
                      minHeight: 6,
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '${(a.share * 100).round()}%',
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text('Prerequisites', style: text.titleSmall),
          for (final e in prereqs)
            Text(
              '${store.dag.concept(e.prerequisite)?.title} (strength ${e.strength})',
            ),
          if (prereqs.isEmpty) const Text('None.'),
          const SizedBox(height: 8),
          PopupMenuButton<String>(
            tooltip: 'Add a prerequisite',
            onSelected: (id) {
              final problem = store.addEdge(
                Edge(prerequisite: id, dependent: c.id),
              );
              setState(() => _problem = problem);
            },
            itemBuilder: (_) => [
              for (final o in candidates)
                PopupMenuItem(value: o.id, child: Text(o.title)),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Add a prerequisite…',
                style: TextStyle(
                  color: Palette.known,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (_problem != null)
            Text(
              _problem!,
              style: text.bodyMedium?.copyWith(color: Palette.owed),
            ),
        ],
      ),
    );
  }
}

/// Edges the order of the learner's notes suggests. Nothing changes until one is accepted.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.store});

  final StudyStore store;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = store.suggestions;
    String title(String id) => store.dag.concept(id)?.title ?? id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text('Suggested from the order of your notes', style: text.titleSmall),
        const SizedBox(height: 4),
        SampleNote(s.missing, what: 'Suggestions appear'),
        if (s.missing == null && s.value.isEmpty)
          Text('Nothing new to suggest.', style: text.bodyMedium),
        for (final e in s.value)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${title(e.prerequisite)} before ${title(e.dependent)}',
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final problem = store.accept(e);
                    if (problem != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(problem)));
                    }
                  },
                  child: const Text('Accept'),
                ),
                TextButton(
                  onPressed: () => store.dismiss(e),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
