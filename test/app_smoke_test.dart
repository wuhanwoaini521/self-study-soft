import 'package:flutter_test/flutter_test.dart';
import 'package:self_study_soft/app/i18n/app_i18n.dart';

import 'test_app_harness.dart';

void main() {
  test(
    'markdown i18n content provides english and chinese shell copy',
    () async {
      final harness = await createTestAppHarness();
      addTearDown(harness.dispose);

      final englishStrings = AppStrings(
        AppLanguage.english,
        harness.initialContent.textCatalog,
      );
      final chineseStrings = AppStrings(
        AppLanguage.chinese,
        harness.initialContent.textCatalog,
      );

      expect(englishStrings.appTitle, 'Focus Hub');
      expect(englishStrings.overviewNav, 'Overview');
      expect(englishStrings.knowledgeNav, 'Knowledge');
      expect(englishStrings.calendarNav, 'Calendar');
      expect(englishStrings.travelNav, 'Travel');

      expect(chineseStrings.appTitle, '自我管理台');
      expect(chineseStrings.overviewNav, '总览');
      expect(chineseStrings.knowledgeNav, '知识库');
      expect(chineseStrings.calendarNav, '日历');
      expect(chineseStrings.travelNav, '旅行');
    },
  );
}
