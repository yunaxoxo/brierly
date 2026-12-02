import 'package:material_ui/material_ui.dart';

import '../data/study_store.dart';
import 'app.dart';
import 'theme.dart';

/// The learner's notes, cut into passages by heading. Every practice card cites one of these.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key, required this.store});

  final StudyStore store;

  Future<void> _import(BuildContext context) async {
    final title = TextEditingController();
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import notes'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: text,
                minLines: 8,
                maxLines: 14,
                decoration: const InputDecoration(
                  labelText: 'Markdown',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final (count, problem) = store.importMarkdown(
      title.text.trim().isEmpty ? 'Untitled' : title.text.trim(),
      text.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(problem ?? 'Imported $count passages.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PageFrame(
      title: 'Notes',
      action: OutlinedButton.icon(
        onPressed: () => _import(context),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Import'),
      ),
      children: [
        Text(
          '${store.documents.length} documents, ${store.passages.length} passages',
          style: text.bodyMedium?.copyWith(color: Palette.meta),
        ),
        const SizedBox(height: 16),
        for (final doc in store.documents) ...[
          Text(doc.title, style: text.titleMedium),
          const SizedBox(height: 8),
          // A title with no text under it is not worth a card.
          for (final p in store.passages.where(
            (p) =>
                p.documentId == doc.id &&
                p.text.split('\n').skip(1).join().trim().isNotEmpty,
          ))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The document's own title heading would repeat the title just above.
                      Text(
                        (p.headings.isNotEmpty && p.headings.first == doc.title
                                ? p.headings.skip(1)
                                : p.headings)
                            .join(' › ')
                            .ifEmpty('Introduction'),
                        style: text.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.text.split('\n').skip(1).join(' ').trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cards cite this passage by position: characters ${p.start}–${p.end}',
                        style: text.bodySmall?.copyWith(color: Palette.meta),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
