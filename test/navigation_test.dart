import 'package:flutter_test/flutter_test.dart';
import 'package:self_study_soft/app/i18n/app_i18n.dart';

import 'test_app_harness.dart';

void main() {
  test(
    'markdown i18n content provides module headers and scope items',
    () async {
      final harness = await createTestAppHarness();
      addTearDown(harness.dispose);

      final strings = AppStrings(
        AppLanguage.english,
        harness.initialContent.textCatalog,
      );

      expect(strings.knowledgeHeaderTitle, 'Knowledge Base');
      expect(strings.calendarHeaderTitle, 'Calendar');
      expect(strings.travelHeaderTitle, 'Travel Planner');
      expect(strings.knowledgeScopeItems, contains('Markdown editor'));
      expect(strings.calendarScopeItems, contains('Reminders'));
      expect(strings.travelScopeItems, contains('Packing checklist'));
    },
  );
}
