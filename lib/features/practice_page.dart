import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

import '../core/model.dart';
import '../data/study_store.dart';
import 'app.dart';
import 'sample_note.dart';
import 'theme.dart';

/// One question at a time, chosen where the debt is. Say how sure you are before you see the answer.
class PracticePage extends StatefulWidget {
  const PracticePage({super.key, required this.store});

  final StudyStore store;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  int? _choice;
  double _confidence = 0.7;
  Attempt? _last;
  final _keys = FocusNode(debugLabel: 'practice keys');

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final text = Theme.of(context).textTheme;
    final next = store.next;
    final conceptId = next.value;
    if (conceptId == null) {
      return const PageFrame(
        title: 'Practice',
        children: [Text('Everything here is mastered. Import more notes.')],
      );
    }
    final concept = store.dag.concept(conceptId)!;
    final item = store.items.firstWhere(
      (i) => i.conceptId == conceptId,
      orElse: () => store.items.first,
    );

    void submit() {
      if (_last == null && _choice != null) {
        store.answer(item, _choice!, _confidence);
        setState(() => _last = store.attempts.last);
      } else if (_last != null) {
        setState(() {
          _last = null;
          _choice = null;
        });
      }
    }

    const digits = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
    ];
    // While this tab is the visible one and nothing in it has focus, take focus so the keys work.
    if (TickerMode.valuesOf(context).enabled && !_keys.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_keys.hasFocus) _keys.requestFocus();
      });
    }
    // Keys: 1 to 4 pick an answer, Enter answers or moves to the next question.
    return CallbackShortcuts(
      bindings: {
        for (final (i, key) in digits.indexed)
          if (i < item.choices.length)
            SingleActivator(key): () {
              if (_last == null) setState(() => _choice = i);
            },
        const SingleActivator(LogicalKeyboardKey.enter): submit,
      },
      child: Focus(
        focusNode: _keys,
        child: PageFrame(
          title: 'Practice',
          children: [
            SampleNote(next.missing, what: 'Question picked by a sample rule'),
            Text(
              concept.title,
              style: text.labelLarge?.copyWith(color: Palette.text2),
            ),
            const SizedBox(height: Space.s1),
            Text(item.prompt, style: text.titleLarge),
            // Keys are for keyboards: the hint shows only where the layout is wide.
            if (MediaQuery.sizeOf(context).width >= 720) ...[
              const SizedBox(height: Space.s1),
              Text(
                'Keys: 1 to 4 choose, Enter answers.',
                style: text.bodySmall?.copyWith(color: Palette.text2),
              ),
            ],
            const SizedBox(height: Space.s4),
            for (final (i, choice) in item.choices.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.s2),
                child: _Option(
                  label: choice,
                  chosen: _choice == i,
                  verdict: _last == null
                      ? null
                      : i == item.answer
                      ? true
                      : _choice == i
                      ? false
                      : null,
                  onTap: _last == null
                      ? () => setState(() => _choice = i)
                      : null,
                ),
              ),
            const SizedBox(height: Space.s3),
            Text(
              'How sure are you? ${(_confidence * 100).round()}%',
              style: text.bodyMedium,
            ),
            Slider(
              value: _confidence,
              min: 0.5,
              max: 1,
              divisions: 10,
              label: '${(_confidence * 100).round()}%',
              onChanged: _last == null
                  ? (v) => setState(() => _confidence = v)
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '50%: a guess',
                    style: text.bodySmall?.copyWith(color: Palette.text2),
                  ),
                  Text(
                    '100%: certain',
                    style: text.bodySmall?.copyWith(color: Palette.text2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.s2),
            if (_last == null)
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: _choice == null ? null : submit,
                  child: const Text('Answer'),
                ),
              )
            else
              _Feedback(
                store: store,
                item: item,
                attempt: _last!,
                onNext: () => setState(() {
                  _last = null;
                  _choice = null;
                }),
              ),
          ],
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({
    required this.store,
    required this.item,
    required this.attempt,
    required this.onNext,
  });

  final StudyStore store;
  final Item item;
  final Attempt attempt;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final passage = store.passage(item.passageId);
    final why = attempt.correct ? null : store.explain(item.conceptId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          attempt.correct
              ? 'Right.'
              : 'Not quite. The answer is “${item.choices[item.answer]}”.',
          style: text.titleMedium?.copyWith(
            color: attempt.correct ? Palette.right : Palette.owed,
          ),
        ),
        const SizedBox(height: Space.s3),
        if (why != null) ...[
          Text('What to repair first', style: text.titleSmall),
          SampleNote(why.missing),
          for (final a in why.value.take(3))
            Text(
              '${store.dag.concept(a.conceptId)?.title}: ${(a.share * 100).round()}% of the gap',
            ),
          const SizedBox(height: Space.s3),
        ],
        if (passage != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Space.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'From your notes · ${passage.headings.join(' › ')}',
                    style: text.labelLarge,
                  ),
                  const SizedBox(height: Space.s2),
                  Text(passage.text.split('\n').skip(1).join(' ').trim()),
                ],
              ),
            ),
          ),
        const SizedBox(height: Space.s3),
        OutlinedButton(onPressed: onNext, child: const Text('Next question')),
      ],
    );
  }
}

/// One answer, as a card. Chosen: an ink frame and a filled dot. After answering, the right answer is marked
/// green with a check and a wrong pick amber with a cross; every option stays readable.
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.chosen,
    required this.verdict,
    required this.onTap,
  });

  final String label;
  final bool chosen;
  final bool? verdict; // true: the right answer; false: the reader's wrong pick; null: neither, or not answered
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colour = switch (verdict) {
      true => Palette.right,
      false => Palette.owed,
      null => chosen ? Palette.accent : Palette.line2,
    };
    final icon = switch (verdict) {
      true => LucideIcons300.check,
      false => LucideIcons300.x,
      null => chosen ? LucideIcons300.circleDot : LucideIcons300.circle,
    };
    return Semantics(
      selected: chosen,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: Palette.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: colour,
            width: chosen || verdict != null ? 2 : 1,
          ),
          borderRadius: Radii.control,
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s4,
                vertical: Space.s3,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: IconSize.regular,
                    color: verdict == null && !chosen ? Palette.text2 : colour,
                  ),
                  const SizedBox(width: Space.s3),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: chosen || verdict == true
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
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
