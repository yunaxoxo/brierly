import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// One quiet line under a heading: what is sample data, and which piece would replace it.
class SampleNote extends StatelessWidget {
  const SampleNote(this.missing, {super.key, this.what = 'Sample figures'});

  final String? missing;
  final String what;

  @override
  Widget build(BuildContext context) {
    if (missing == null) return const SizedBox.shrink();
    // The stub's name stays one hover away: the reader gets plain words, the author the exact piece.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tooltip(
        message: 'Not built yet: $missing',
        child: Text(
          what,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Palette.meta, fontStyle: FontStyle.italic),
        ),
      ),
    );
  }
}
