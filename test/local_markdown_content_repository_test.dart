import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:self_study_soft/app/i18n/app_i18n.dart';
import 'package:self_study_soft/core/content/app_content_repository_io.dart';

import 'test_app_harness.dart';

void main() {
  test(
    'repository loads markdown content from local path and persists language',
    () async {
      final harness = await createTestAppHarness();
      addTearDown(harness.dispose);

      final repository = LocalMarkdownContentRepository(
        rootPath: harness.initialContent.rootPath,
      );

      final content = await repository.load();
      expect(content.notes, hasLength(3));
      expect(content.entries, hasLength(3));
      expect(content.plans, hasLength(2));
      expect(content.textCatalog.englishSections['app_title'], 'Focus Hub');

      await repository.saveLanguage(AppLanguage.chinese);

      final settings = await File(
        '${harness.initialContent.rootPath}${Platform.pathSeparator}settings.md',
      ).readAsString();
      expect(settings, contains('zh'));
    },
  );
}
