import 'package:flutter/material.dart';

import '../../app/i18n/app_i18n.dart';
import '../../core/models/app_models.dart';
import '../../core/widgets/section_card.dart';
import '../../shared/widgets/module_header.dart';
import '../../shared/widgets/pixel_widgets.dart';

class KnowledgePage extends StatelessWidget {
  const KnowledgePage({
    super.key,
    required this.notes,
    required this.onCreateNote,
    required this.onToggleStar,
  });

  final List<KnowledgeNote> notes;
  final void Function(String title, String category, String summary)
  onCreateNote;
  final ValueChanged<String> onToggleStar;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ModuleHeader(
          title: strings.knowledgeHeaderTitle,
          subtitle: strings.knowledgeHeaderSubtitle,
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: strings.knowledgeRecentNotesTitle,
          trailing: FilledButton.tonal(
            key: const Key('new_note_button'),
            onPressed: () => _showCreateNoteDialog(context, strings),
            child: Text(strings.knowledgeNewNote),
          ),
          child: notes.isEmpty
              ? Text(strings.knowledgeEmpty)
              : Column(
                  children: notes
                      .map(
                        (note) => PixelPanel(
                          margin: const EdgeInsets.only(bottom: 14),
                          color: note.starred
                              ? const Color(0xFFDFF3D8)
                              : const Color(0xFFEAF7EC),
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: note.starred
                                      ? const Color(0xFF5EA975)
                                      : const Color(0xFF7DBA8D),
                                  border: Border.all(
                                    color: const Color(0xFF221B3A),
                                    width: 3,
                                  ),
                                ),
                                child: Icon(
                                  note.starred
                                      ? Icons.star_rounded
                                      : Icons.description_outlined,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            note.title.resolve(
                                              strings.language,
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ),
                                        PixelBadge(
                                          label: note.updatedAt.resolve(
                                            strings.language,
                                          ),
                                          color: const Color(0xFFD4F1CC),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    PixelBadge(
                                      label: note.category.resolve(
                                        strings.language,
                                      ),
                                      color: const Color(0xFFB9E3C6),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      note.summary.resolve(strings.language),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(height: 1.35),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                key: Key('toggle_note_star_${note.id}'),
                                tooltip: note.starred
                                    ? strings.noteUnstarLabel
                                    : strings.noteStarLabel,
                                onPressed: () => onToggleStar(note.id),
                                icon: Icon(
                                  note.starred
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: strings.v1ScopeTitle,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: strings.knowledgeScopeItems
                .map((item) => FeatureChip(label: item))
                .toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _showCreateNoteDialog(
    BuildContext context,
    AppStrings strings,
  ) async {
    final titleController = TextEditingController();
    final categoryController = TextEditingController();
    final summaryController = TextEditingController();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: PixelDialogTitle(
            title: strings.addNoteDialogTitle,
            icon: Icons.edit_note_rounded,
            color: const Color(0xFF8ED9A8),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('note_title_field'),
                  controller: titleController,
                  decoration: InputDecoration(labelText: strings.titleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('note_category_field'),
                  controller: categoryController,
                  decoration: InputDecoration(labelText: strings.categoryLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('note_summary_field'),
                  controller: summaryController,
                  decoration: InputDecoration(labelText: strings.summaryLabel),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancelAction),
            ),
            FilledButton(
              key: const Key('save_note_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.saveAction),
            ),
          ],
        );
      },
    );

    if (shouldSave == true) {
      onCreateNote(
        titleController.text,
        categoryController.text,
        summaryController.text,
      );
    }
  }
}
