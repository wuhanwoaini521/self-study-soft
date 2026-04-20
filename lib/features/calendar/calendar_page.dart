import 'package:flutter/material.dart';

import '../../app/i18n/app_i18n.dart';
import '../../core/models/app_models.dart';
import '../../core/widgets/section_card.dart';
import '../../shared/widgets/module_header.dart';
import '../../shared/widgets/pixel_widgets.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({
    super.key,
    required this.entries,
    required this.onCreateEvent,
    required this.onToggleCompleted,
  });

  final List<CalendarEntry> entries;
  final void Function(
    String title,
    String timeRange,
    String category,
    String note,
  )
  onCreateEvent;
  final ValueChanged<String> onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ModuleHeader(
          title: strings.calendarHeaderTitle,
          subtitle: strings.calendarHeaderSubtitle,
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: strings.calendarTodayScheduleTitle,
          trailing: FilledButton.tonal(
            key: const Key('new_event_button'),
            onPressed: () => _showCreateEventDialog(context, strings),
            child: Text(strings.calendarNewEvent),
          ),
          child: entries.isEmpty
              ? Text(strings.calendarEmpty)
              : Column(
                  children: entries
                      .map(
                        (entry) => PixelPanel(
                          margin: const EdgeInsets.only(bottom: 14),
                          color: entry.completed
                              ? const Color(0xFFF4FBEF)
                              : const Color(0xFFE3F6E8),
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  PixelBadge(
                                    label: entry.timeRange,
                                    color: const Color(0xFFB9E3C6),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4F1CC),
                                      border: Border.all(
                                        color: const Color(0xFF221B3A),
                                        width: 3,
                                      ),
                                    ),
                                    child: const Icon(Icons.schedule_rounded),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Checkbox(
                                key: Key('toggle_event_${entry.id}'),
                                value: entry.completed,
                                onChanged: (_) => onToggleCompleted(entry.id),
                              ),
                              Expanded(
                                child: Opacity(
                                  opacity: entry.completed ? 0.55 : 1,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.title.resolve(strings.language),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              decoration: entry.completed
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      PixelBadge(
                                        label: entry.category.resolve(
                                          strings.language,
                                        ),
                                        color: const Color(0xFFB9E3C6),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        entry.note.resolve(strings.language),
                                        style: const TextStyle(height: 1.35),
                                      ),
                                    ],
                                  ),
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
            children: strings.calendarScopeItems
                .map((item) => FeatureChip(label: item))
                .toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _showCreateEventDialog(
    BuildContext context,
    AppStrings strings,
  ) async {
    final titleController = TextEditingController();
    final timeController = TextEditingController();
    final categoryController = TextEditingController();
    final noteController = TextEditingController();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: PixelDialogTitle(
            title: strings.addEventDialogTitle,
            icon: Icons.calendar_month_rounded,
            color: const Color(0xFF8ED9A8),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('event_title_field'),
                  controller: titleController,
                  decoration: InputDecoration(labelText: strings.titleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('event_time_field'),
                  controller: timeController,
                  decoration: InputDecoration(
                    labelText: strings.timeRangeLabel,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('event_category_field'),
                  controller: categoryController,
                  decoration: InputDecoration(labelText: strings.categoryLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('event_note_field'),
                  controller: noteController,
                  decoration: InputDecoration(labelText: strings.noteLabel),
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
              key: const Key('save_event_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.saveAction),
            ),
          ],
        );
      },
    );

    if (shouldSave == true) {
      onCreateEvent(
        titleController.text,
        timeController.text,
        categoryController.text,
        noteController.text,
      );
    }
  }
}
