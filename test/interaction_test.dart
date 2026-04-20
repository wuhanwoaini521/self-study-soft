import 'package:flutter_test/flutter_test.dart';
import 'package:self_study_soft/core/models/app_models.dart';

import 'test_app_harness.dart';

void main() {
  test('saving a new note persists markdown data to local path', () async {
    final harness = await createTestAppHarness();
    addTearDown(harness.dispose);

    final updatedNotes = [
      KnowledgeNote(
        id: 'note_inbox_zero',
        title: const LocalizedText.same('Inbox Zero'),
        category: const LocalizedText.same('Ops'),
        updatedAt: const LocalizedText(english: 'Just now', chinese: '刚刚'),
        summary: const LocalizedText.same('Tidy today plan'),
      ),
      ...harness.initialContent.notes,
    ];

    await harness.repository.saveKnowledgeNotes(updatedNotes);
    final reloaded = await harness.repository.load();

    expect(reloaded.notes, hasLength(4));
    expect(reloaded.notes.first.title.english, 'Inbox Zero');
    expect(reloaded.notes.first.summary.english, 'Tidy today plan');
  });

  test(
    'toggling a travel todo persists completion state to local path',
    () async {
      final harness = await createTestAppHarness();
      addTearDown(harness.dispose);

      final updatedPlans = harness.initialContent.plans.map((plan) {
        if (plan.id != 'trip_tokyo') {
          return plan;
        }

        final updatedTodos = plan.todos.map((todo) {
          if (todo.id != 'trip_tokyo_hotel') {
            return todo;
          }

          return todo.copyWith(completed: true);
        }).toList();

        return plan.copyWith(todos: updatedTodos);
      }).toList();

      await harness.repository.saveTravelPlans(updatedPlans);
      final reloaded = await harness.repository.load();
      final tokyoPlan = reloaded.plans.firstWhere(
        (plan) => plan.id == 'trip_tokyo',
      );
      final hotelTodo = tokyoPlan.todos.firstWhere(
        (todo) => todo.id == 'trip_tokyo_hotel',
      );

      expect(hotelTodo.completed, isTrue);
    },
  );
}
