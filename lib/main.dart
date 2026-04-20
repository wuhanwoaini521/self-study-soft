import 'package:flutter/material.dart';

import 'app/personal_manager_app.dart';
import 'core/content/app_content_repository_factory.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = createAppContentRepository();
  final initialContent = await repository.load();

  runApp(
    PersonalManagerApp(repository: repository, initialContent: initialContent),
  );
}
