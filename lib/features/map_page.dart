import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/model.dart';
import '../data/study_store.dart';
import 'app.dart';
import 'sample_note.dart';
import 'theme.dart';

const _nodeW = 150.0;
const _nodeH = 64.0;
const _colGap = 24.0;
const _rowGap = 44.0;

/// The prerequisite map, read top to bottom: foundations first, each row one step deeper. Fill is mastery,
/// the amber bar is knowledge debt. Tap a concept to see why it is weak, practise it, or add prerequisites.
class MapPage extends StatelessWidget {
  const MapPage({super.key, required this.store, required this.onPractise});

  final StudyStore store;

  /// Switch to Practice; the store already holds the chosen concept.
  final VoidCallback onPractise;

  @override
  Widget build(BuildContext context) {
    final depths = store.depths;
    final mastery = store.mastery;
    final debt = store.knowledgeDebt;
    final maxDebt = debt.value.values.fold<double>(0, (a, b) => a > b ? a : b);

    final missing = depths.missing ?? mastery.missing ?? debt.missing;

    return PageFrame(
      title: 'Map',
      children: [
        SampleNote(missing, what: 'Sample layout and scores'),
        if (store.next.value case final id?)
          if (store.dag.concept(id) case final c?)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.s4),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Start here: '),
                        TextSpan(
                          text: c.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(
                          text:
                              ', ${((mastery.value[id] ?? 0) * 100).round()}% known. ${_buildsOn(store, id)}',
                        ),
                      ],
                    ),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  FilledButton(
                    onPressed: () {
                      store.practise(id);
                      onPractise();
                    },
                    child: const Text('Practise it'),
                  ),
                ],
              ),
            ),
        LayoutBuilder(
          builder: (context, box) {
            final rows = <int, List<Concept>>{};
            for (final c in store.dag.concepts) {
              rows.putIfAbsent(depths.value[c.id] ?? 0, () => []).add(c);
            }
            final widest = rows.values.fold(
              1,
              (a, b) => a > b.length ? a : b.length,
            );
            final width = [
              box.maxWidth,
              widest * (_nodeW + _colGap) - _colGap,
            ].reduce((a, b) => a > b ? a : b);
            final positions = <String, Offset>{};
            for (final MapEntry(key: depth, value: concepts) in rows.entries) {
              concepts.sort((a, b) => a.title.compareTo(b.title));
              final rowWidth = concepts.length * (_nodeW + _colGap) - _colGap;
              for (final (i, c) in concepts.indexed) {
                positions[c.id] = Offset(
                  (width - rowWidth) / 2 + i * (_nodeW + _colGap),
                  depth * (_nodeH + _rowGap),
                );
              }
            }
            final deepest = rows.keys.fold(0, (a, b) => a > b ? a : b);
            final height = (deepest + 1) * (_nodeH + _rowGap) - _rowGap;
            return SingleChildScrollView(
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
                          width,
                        ),
                      ),
                    ),
                    for (final c in store.dag.concepts)
                      Positioned(
                        left: positions[c.id]!.dx,
                        top: positions[c.id]!.dy,
                        child: _Node(
                          concept: c,
                          isNext: c.id == store.next.value,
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
            );
          },
        ),
        const SizedBox(height: Space.s4),
        Text(
          'Tap any concept to see where its weakness comes from. Foundations at the top; arrows point from a prerequisite to what builds on it. Fill: how well you know it. Amber bar: how much unlearned material sits underneath it.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Palette.text2),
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
      builder: (sheet) => _ConceptSheet(
        store: store,
        concept: c,
        onPractise: () {
          store.practise(c.id);
          Navigator.pop(sheet);
          onPractise();
        },
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.concept,
    required this.isNext,
    required this.mastery,
    required this.debtShare,
    required this.onTap,
  });

  final Concept concept;
  final bool isNext;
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
        shape: RoundedRectangleBorder(
          borderRadius: Radii.control,
          side: isNext
              ? const BorderSide(color: Palette.text, width: 3)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: Radii.control,
          onTap: onTap,
          child: SizedBox(
            width: _nodeW,
            height: _nodeH,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.s3,
                Space.s2,
                Space.s3,
                Space.s2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    concept.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: onMastery(mastery),
                      fontWeight: FontWeight.w700,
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
  _Edges(this.edges, this.positions, this.width);

  final List<Edge> edges;
  final Map<String, Offset> positions;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Palette.text2.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke;
    final lanes = <int, int>{
      -1: 0,
      1: 0,
    }; // edges already routed down each side
    for (final e in edges) {
      final a = positions[e.prerequisite];
      final b = positions[e.dependent];
      if (a == null || b == null) continue;
      line.strokeWidth = 1 + 2 * e.strength;
      final span = ((b.dy - a.dy) / (_nodeH + _rowGap)).round();
      if (span <= 1) {
        final from = a + const Offset(_nodeW / 2, _nodeH);
        final to = b + const Offset(_nodeW / 2, -2);
        final third = (to.dy - from.dy) / 3;
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..cubicTo(
              from.dx,
              from.dy + third,
              to.dx,
              to.dy - third,
              to.dx,
              to.dy,
            ),
          line,
        );
        _arrow(canvas, to, const Offset(0, 1), line);
        continue;
      }
      // An edge that skips rows leaves by a side, runs down a lane outside every node it passes and enters the
      // dependent from the same side, so it never crosses a node.
      final sign = a.dx < b.dx
          ? -1
          : a.dx > b.dx
          ? 1
          : (lanes[-1]! <= lanes[1]! ? -1 : 1);
      final between = positions.values.where(
        (q) => q.dy >= a.dy && q.dy <= b.dy,
      );
      final edge = sign < 0
          ? between.map((q) => q.dx).reduce(min)
          : between.map((q) => q.dx + _nodeW).reduce(max);
      // Near the canvas edge, lanes pack tighter so they stay on screen.
      final tight = sign < 0 && edge < 60;
      final laneX =
          edge +
          sign * (tight ? 9.0 + 7 * lanes[sign]! : 18.0 + 14 * lanes[sign]!);
      lanes[sign] = lanes[sign]! + 1;
      final from = Offset(sign < 0 ? a.dx : a.dx + _nodeW, a.dy + _nodeH / 2);
      final to = Offset(
        sign < 0 ? b.dx - 2 : b.dx + _nodeW + 2,
        b.dy + _nodeH / 2,
      );
      const r = 10.0;
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..lineTo(laneX - sign * r, from.dy)
          ..quadraticBezierTo(laneX, from.dy, laneX, from.dy + r)
          ..lineTo(laneX, to.dy - r)
          ..quadraticBezierTo(laneX, to.dy, laneX - sign * r, to.dy)
          ..lineTo(to.dx, to.dy),
        line,
      );
      _arrow(canvas, to, Offset(-sign.toDouble(), 0), line);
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
      old.edges != edges || old.positions != positions || old.width != width;
}

class _ConceptSheet extends StatefulWidget {
  const _ConceptSheet({
    required this.store,
    required this.concept,
    required this.onPractise,
  });

  final StudyStore store;
  final Concept concept;
  final VoidCallback onPractise;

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
      padding: const EdgeInsets.fromLTRB(Space.s6, 0, Space.s6, Space.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(c.title, style: text.titleLarge)),
              FilledButton(
                onPressed: widget.onPractise,
                child: const Text('Practise this'),
              ),
            ],
          ),
          const SizedBox(height: Space.s3),
          Text('Where the weakness comes from', style: text.titleSmall),
          const SizedBox(height: Space.s1),
          SampleNote(why.missing),
          if (why.value.isEmpty)
            Text('Nothing owed here yet.', style: text.bodyMedium),
          for (final a in why.value)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.s1),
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
                      backgroundColor: Palette.line,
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
          const SizedBox(height: Space.s4),
          Text('Prerequisites', style: text.titleSmall),
          for (final e in prereqs)
            Text(
              '${store.dag.concept(e.prerequisite)?.title} (strength ${e.strength})',
            ),
          if (prereqs.isEmpty) const Text('None.'),
          const SizedBox(height: Space.s2),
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
              padding: EdgeInsets.symmetric(vertical: Space.s3),
              child: Text(
                'Add a prerequisite…',
                style: TextStyle(
                  color: Palette.known,
                  fontWeight: FontWeight.w700,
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
        const SizedBox(height: Space.s6),
        Text('Suggested from the order of your notes', style: text.titleSmall),
        const SizedBox(height: Space.s1),
        SampleNote(s.missing, what: 'No suggestions yet'),
        if (s.missing == null && s.value.isEmpty)
          Text('Nothing new to suggest.', style: text.bodyMedium),
        for (final e in s.value)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.s1),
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

/// Why a concept comes first: what rests on it. Prerequisites are repaired before what builds on them.
String _buildsOn(StudyStore store, String id) {
  final names = [
    for (final e in store.dag.edges)
      if (e.prerequisite == id)
        store.dag.concept(e.dependent)?.title ?? e.dependent,
  ];
  return names.isEmpty
      ? 'Ringed below.'
      : '${names.length == 1 ? names.first : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}'} build${names.length == 1 ? 's' : ''} on it, so it comes first. Ringed below.';
}
