import 'package:flutter/material.dart';

import '../../app/i18n/app_i18n.dart';
import '../../core/models/app_models.dart';
import '../../core/widgets/section_card.dart';
import '../../shared/widgets/module_header.dart';
import '../../shared/widgets/pixel_widgets.dart';

class TravelPage extends StatelessWidget {
  const TravelPage({
    super.key,
    required this.plans,
    required this.onCreateTrip,
    required this.onToggleTodo,
  });

  final List<TravelPlan> plans;
  final void Function(
    String title,
    String schedule,
    String stage,
    String firstTodo,
  )
  onCreateTrip;
  final void Function(String planId, String todoId) onToggleTodo;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ModuleHeader(
          title: strings.travelHeaderTitle,
          subtitle: strings.travelHeaderSubtitle,
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: strings.travelRecentPlansTitle,
          trailing: FilledButton.tonal(
            key: const Key('new_trip_button'),
            onPressed: () => _showCreateTripDialog(context, strings),
            child: Text(strings.travelNewTrip),
          ),
          child: plans.isEmpty
              ? Text(strings.travelEmpty)
              : Column(
                  children: plans
                      .map(
                        (plan) => PixelPanel(
                          margin: const EdgeInsets.only(bottom: 14),
                          color: const Color(0xFFEAF7EC),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      plan.title.resolve(strings.language),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      plan.stage.resolve(strings.language),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              PixelBadge(
                                label: plan.schedule,
                                color: const Color(0xFFB9E3C6),
                              ),
                              const SizedBox(height: 12),
                              ...plan.todos.map(
                                (todo) => Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: todo.completed
                                        ? const Color(0xFFDFF3D8)
                                        : Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFF221B3A),
                                      width: 3,
                                    ),
                                  ),
                                  child: CheckboxListTile(
                                    key: Key(
                                      'toggle_trip_todo_${plan.id}_${todo.id}',
                                    ),
                                    value: todo.completed,
                                    onChanged: (_) =>
                                        onToggleTodo(plan.id, todo.id),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    title: Text(
                                      todo.title.resolve(strings.language),
                                      style: TextStyle(
                                        decoration: todo.completed
                                            ? TextDecoration.lineThrough
                                            : null,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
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
            children: strings.travelScopeItems
                .map((item) => FeatureChip(label: item))
                .toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _showCreateTripDialog(
    BuildContext context,
    AppStrings strings,
  ) async {
    final titleController = TextEditingController();
    final scheduleController = TextEditingController();
    final stageController = TextEditingController();
    final todoController = TextEditingController();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: PixelDialogTitle(
            title: strings.addTripDialogTitle,
            icon: Icons.flight_takeoff_rounded,
            color: const Color(0xFF8ED9A8),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const Key('trip_title_field'),
                  controller: titleController,
                  decoration: InputDecoration(labelText: strings.titleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('trip_schedule_field'),
                  controller: scheduleController,
                  decoration: InputDecoration(labelText: strings.scheduleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('trip_stage_field'),
                  controller: stageController,
                  decoration: InputDecoration(labelText: strings.stageLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('trip_todo_field'),
                  controller: todoController,
                  decoration: InputDecoration(
                    labelText: strings.firstTodoLabel,
                  ),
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
              key: const Key('save_trip_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.saveAction),
            ),
          ],
        );
      },
    );

    if (shouldSave == true) {
      onCreateTrip(
        titleController.text,
        scheduleController.text,
        stageController.text,
        todoController.text,
      );
    }
  }
}
