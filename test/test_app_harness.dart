import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:self_study_soft/app/personal_manager_app.dart';
import 'package:self_study_soft/core/content/app_content_repository.dart';
import 'package:self_study_soft/core/content/app_content_repository_io.dart';

class TestAppHarness {
  TestAppHarness({
    required this.tempDirectory,
    required this.repository,
    required this.initialContent,
  });

  final Directory tempDirectory;
  final AppContentRepository repository;
  final AppContentBundle initialContent;

  Widget buildApp() {
    return PersonalManagerApp(
      repository: repository,
      initialContent: initialContent,
    );
  }

  Future<void> dispose() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  }
}

Future<TestAppHarness> createTestAppHarness() async {
  final tempDirectory = await Directory.systemTemp.createTemp(
    'focus_hub_test_',
  );
  final targetRoot = Directory(
    '${tempDirectory.path}${Platform.pathSeparator}content',
  );
  final sourceRoot = Directory(
    '${Directory.current.path}${Platform.pathSeparator}content',
  );

  await _copyDirectory(sourceRoot, targetRoot);

  final repository = LocalMarkdownContentRepository(rootPath: targetRoot.path);
  final initialContent = await repository.load();

  return TestAppHarness(
    tempDirectory: tempDirectory,
    repository: repository,
    initialContent: initialContent,
  );
}

Future<void> _copyDirectory(Directory source, Directory target) async {
  await target.create(recursive: true);

  await for (final entity in source.list(recursive: false)) {
    if (entity is Directory) {
      final nextTarget = Directory(
        '${target.path}${Platform.pathSeparator}${entity.uri.pathSegments.lastWhere((segment) => segment.isNotEmpty)}',
      );
      await _copyDirectory(entity, nextTarget);
      continue;
    }

    if (entity is File) {
      final fileName = entity.uri.pathSegments.lastWhere(
        (segment) => segment.isNotEmpty,
      );
      await entity.copy('${target.path}${Platform.pathSeparator}$fileName');
    }
  }
}
