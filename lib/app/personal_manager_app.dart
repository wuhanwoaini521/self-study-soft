import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/content/app_content_repository.dart';
import '../features/home/home_shell.dart';
import 'i18n/app_i18n.dart';
import 'theme/app_theme.dart';

class PersonalManagerApp extends StatefulWidget {
  const PersonalManagerApp({
    super.key,
    required this.repository,
    required this.initialContent,
  });

  final AppContentRepository repository;
  final AppContentBundle initialContent;

  @override
  State<PersonalManagerApp> createState() => _PersonalManagerAppState();
}

class _PersonalManagerAppState extends State<PersonalManagerApp> {
  late final AppLocaleController _localeController = AppLocaleController(
    initialLanguage: widget.initialContent.initialLanguage,
    onLanguageChanged: widget.repository.saveLanguage,
  );

  @override
  void dispose() {
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextCatalogScope(
      catalog: widget.initialContent.textCatalog,
      child: AppLocaleScope(
        controller: _localeController,
        child: Builder(
          builder: (context) {
            final localeController = AppLocaleScope.of(context);

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (context) => AppStrings.of(context).appTitle,
              theme: AppTheme.light(),
              locale: localeController.locale,
              supportedLocales: const [Locale('en'), Locale('zh')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: HomeShell(
                repository: widget.repository,
                initialNotes: widget.initialContent.notes,
                initialEntries: widget.initialContent.entries,
                initialPlans: widget.initialContent.plans,
              ),
            );
          },
        ),
      ),
    );
  }
}
