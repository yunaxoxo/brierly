import 'package:material_ui/material_ui.dart';

import '../core/intervention.dart';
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

    return PageFrame(
      title: 'Practice',
      children: [
        SampleNote(next.missing, what: 'Chosen by a sample rule'),
        Text(
          concept.title,
          style: text.labelLarge?.copyWith(color: Palette.meta),
        ),
        const SizedBox(height: 4),
        Text(item.prompt, style: text.titleLarge),
        const SizedBox(height: 16),
        for (final (i, choice) in item.choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChoiceChip(
              label: SizedBox(width: double.infinity, child: Text(choice)),
              selected: _choice == i,
              onSelected: _last == null
                  ? (_) => setState(() => _choice = i)
                  : null,
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        const SizedBox(height: 12),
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
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '50%: a guess',
                style: text.bodySmall?.copyWith(color: Palette.meta),
              ),
              Text(
                '100%: certain',
                style: text.bodySmall?.copyWith(color: Palette.meta),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_last == null)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: _choice == null
                  ? null
                  : () {
                      store.answer(item, _choice!, _confidence);
                      setState(() => _last = store.attempts.last);
                    },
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
    final card = fallback(store.dag.concept(item.conceptId)!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          attempt.correct
              ? 'Right.'
              : 'Not quite: ${item.choices[item.answer]}',
          style: text.titleMedium?.copyWith(
            color: attempt.correct ? Palette.right : Palette.owed,
          ),
        ),
        const SizedBox(height: 12),
        if (why != null) ...[
          Text('What to repair first', style: text.titleSmall),
          SampleNote(why.missing),
          for (final a in why.value.take(3))
            Text(
              '${store.dag.concept(a.conceptId)?.title}: ${(a.share * 100).round()}% of the gap',
            ),
          const SizedBox(height: 12),
        ],
        if (passage != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'From your notes · ${passage.headings.join(' › ')}',
                    style: text.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(passage.text.split('\n').skip(1).join(' ').trim()),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (card is ConfidenceProbe)
          Text(
            card.question,
            style: text.bodyMedium?.copyWith(color: Palette.meta),
          ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onNext, child: const Text('Next question')),
      ],
    );
  }
}
