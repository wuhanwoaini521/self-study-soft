import 'dart:async';

import 'package:flutter/material.dart';

enum AppLanguage {
  english,
  chinese;

  String get code => switch (this) {
    AppLanguage.english => 'en',
    AppLanguage.chinese => 'zh',
  };

  Locale get locale => switch (this) {
    AppLanguage.english => const Locale('en'),
    AppLanguage.chinese => const Locale('zh'),
  };

  static AppLanguage fromCode(String code) => switch (code.trim()) {
    'zh' || 'zh_CN' || 'chinese' => AppLanguage.chinese,
    _ => AppLanguage.english,
  };
}

class AppLocaleController extends ChangeNotifier {
  AppLocaleController({
    AppLanguage initialLanguage = AppLanguage.english,
    Future<void> Function(AppLanguage language)? onLanguageChanged,
  }) : _language = initialLanguage,
       _onLanguageChanged = onLanguageChanged;

  AppLanguage _language;
  final Future<void> Function(AppLanguage language)? _onLanguageChanged;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;

  void toggleLanguage() {
    final nextLanguage = switch (_language) {
      AppLanguage.english => AppLanguage.chinese,
      AppLanguage.chinese => AppLanguage.english,
    };
    _language = nextLanguage;
    notifyListeners();
    unawaited(_onLanguageChanged?.call(nextLanguage));
  }
}

class AppLocaleScope extends InheritedNotifier<AppLocaleController> {
  const AppLocaleScope({
    super.key,
    required AppLocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLocaleScope>();
    assert(scope != null, 'AppLocaleScope not found in widget tree.');
    return scope!.notifier!;
  }
}

class AppTextCatalog {
  const AppTextCatalog({
    required this.englishSections,
    required this.chineseSections,
  });

  final Map<String, String> englishSections;
  final Map<String, String> chineseSections;

  String string(String key, AppLanguage language, {required String fallback}) {
    final source = switch (language) {
      AppLanguage.english => englishSections,
      AppLanguage.chinese => chineseSections,
    };
    final value = source[key];
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }
    return value.trim().replaceAll('\n', ' ');
  }

  List<String> list(
    String key,
    AppLanguage language, {
    required List<String> fallback,
  }) {
    final source = switch (language) {
      AppLanguage.english => englishSections,
      AppLanguage.chinese => chineseSections,
    };
    final value = source[key];
    if (value == null || value.trim().isEmpty) {
      return fallback;
    }

    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.startsWith('- '))
        .map((line) => line.substring(2).trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }
}

class AppTextCatalogScope extends InheritedWidget {
  const AppTextCatalogScope({
    super.key,
    required this.catalog,
    required super.child,
  });

  final AppTextCatalog catalog;

  static AppTextCatalog of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppTextCatalogScope>();
    assert(scope != null, 'AppTextCatalogScope not found in widget tree.');
    return scope!.catalog;
  }

  @override
  bool updateShouldNotify(AppTextCatalogScope oldWidget) =>
      oldWidget.catalog != catalog;
}

class AppStrings {
  const AppStrings(this.language, this.catalog);

  final AppLanguage language;
  final AppTextCatalog catalog;

  bool get isChinese => language == AppLanguage.chinese;

  static AppStrings of(BuildContext context) {
    final language = AppLocaleScope.of(context).language;
    final catalog = AppTextCatalogScope.of(context);
    return AppStrings(language, catalog);
  }

  String _text(String key, String fallback) =>
      catalog.string(key, language, fallback: fallback);

  List<String> _list(String key, List<String> fallback) =>
      catalog.list(key, language, fallback: fallback);

  String get appTitle => _text(
    'app_title',
    isChinese ? '\u81ea\u6211\u7ba1\u7406\u53f0' : 'Focus Hub',
  );
  String get overviewNav =>
      _text('overview_nav', isChinese ? '\u603b\u89c8' : 'Overview');
  String get knowledgeNav =>
      _text('knowledge_nav', isChinese ? '\u77e5\u8bc6\u5e93' : 'Knowledge');
  String get calendarNav =>
      _text('calendar_nav', isChinese ? '\u65e5\u5386' : 'Calendar');
  String get travelNav =>
      _text('travel_nav', isChinese ? '\u65c5\u884c' : 'Travel');
  String get languageSwitchLabel =>
      _text('language_switch_label', isChinese ? 'EN' : '\u4e2d\u6587');
  String get languageSwitchTooltip => _text(
    'language_switch_tooltip',
    isChinese ? '\u5207\u6362\u5230\u82f1\u6587' : 'Switch to Chinese',
  );

  String get dashboardHeadline => _text('dashboard_headline', appTitle);
  String get dashboardSubtitle => _text(
    'dashboard_subtitle',
    isChinese
        ? '\u628a\u7b14\u8bb0\u3001\u65e5\u7a0b\u548c\u65c5\u884c\u8ba1\u5212\u653e\u8fdb\u540c\u4e00\u4e2a\u79bb\u7ebf\u4f18\u5148\u7684\u5de5\u4f5c\u53f0\u3002'
        : 'Bring notes, schedules, and trip plans into one offline-first workspace.',
  );
  String get dashboardFocusTag => _text(
    'dashboard_focus_tag',
    isChinese
        ? 'V1 \u805a\u7126\uff1a\u77e5\u8bc6\u5e93 / \u65e5\u5386 / \u65c5\u884c'
        : 'V1 focus: knowledge, calendar, and travel',
  );
  String get dashboardHeroTitle => _text(
    'dashboard_hero_title',
    isChinese ? '\u4eca\u65e5\u7126\u70b9' : 'Today',
  );
  String get dashboardHeroCaption => _text(
    'dashboard_hero_caption',
    isChinese
        ? '\u5f85\u5904\u7406\u7684\u91cd\u70b9\u4e8b\u9879'
        : 'high-priority items to review',
  );
  String get dashboardModulesTitle => _text(
    'dashboard_modules_title',
    isChinese ? '\u6a21\u5757\u6982\u89c8' : 'Modules',
  );
  String get dashboardOfflineFirst => _text(
    'dashboard_offline_first',
    isChinese ? '\u79bb\u7ebf\u4f18\u5148' : 'offline first',
  );
  String get dashboardTodayTitle => _text(
    'dashboard_today_title',
    isChinese ? '\u4eca\u5929\u8981\u505a\u4ec0\u4e48' : 'Today at a glance',
  );
  String get dashboardNextStepsTitle => _text(
    'dashboard_next_steps_title',
    isChinese ? '\u4e0b\u4e00\u6b65\u5f00\u53d1' : 'Next delivery steps',
  );
  List<String> get dashboardNextStepItems =>
      _list('dashboard_next_step_items', [
        if (isChinese) ...[
          '\u63a5\u5165\u771f\u5b9e Markdown \u672c\u5730\u5b58\u50a8',
          '\u62bd\u8c61\u4e8b\u4ef6\u4e0e\u65c5\u884c\u9886\u57df\u6a21\u578b',
          '\u8865\u5145\u5bfc\u5165\u5bfc\u51fa\u548c\u641c\u7d22\u80fd\u529b',
        ] else ...[
          'Wire real local Markdown storage',
          'Define event and trip domain models',
          'Add import/export and search',
        ],
      ]);

  String get knowledgeHeaderTitle => _text(
    'knowledge_header_title',
    isChinese ? '\u77e5\u8bc6\u5e93\u52a9\u624b' : 'Knowledge Base',
  );
  String get knowledgeHeaderSubtitle => _text(
    'knowledge_header_subtitle',
    isChinese
        ? '\u9762\u5411 Markdown \u7b14\u8bb0\u3001\u6807\u7b7e\u548c\u68c0\u7d22\u7684\u672c\u5730\u77e5\u8bc6\u7a7a\u95f4\u3002'
        : 'A local-first space for Markdown notes, tags, and search.',
  );
  String get knowledgeRecentNotesTitle => _text(
    'knowledge_recent_notes_title',
    isChinese ? '\u6700\u8fd1\u7b14\u8bb0' : 'Recent notes',
  );
  String get knowledgeNewNote => _text(
    'knowledge_new_note',
    isChinese ? '\u65b0\u5efa\u7b14\u8bb0' : 'New note',
  );
  String get knowledgeNoteAdded => _text(
    'knowledge_note_added',
    isChinese ? '\u7b14\u8bb0\u5df2\u65b0\u5efa' : 'Note created',
  );
  String get knowledgeFavoriteOn => _text(
    'knowledge_favorite_on',
    isChinese ? '\u5df2\u6536\u85cf\u7b14\u8bb0' : 'Note starred',
  );
  String get knowledgeFavoriteOff => _text(
    'knowledge_favorite_off',
    isChinese ? '\u5df2\u53d6\u6d88\u6536\u85cf' : 'Note unstarred',
  );
  String get knowledgeEmpty => _text(
    'knowledge_empty',
    isChinese
        ? '\u8fd8\u6ca1\u6709\u7b14\u8bb0\uff0c\u5148\u65b0\u5efa\u4e00\u6761\u3002'
        : 'No notes yet. Create your first note.',
  );
  List<String> get knowledgeScopeItems => _list('knowledge_scope_items', [
    if (isChinese) ...[
      'Markdown \u7f16\u8f91',
      '\u5206\u680f\u9884\u89c8',
      '\u6807\u7b7e\u7ba1\u7406',
      '\u5168\u6587\u641c\u7d22',
      '\u6700\u8fd1\u8bbf\u95ee',
    ] else ...[
      'Markdown editor',
      'Split preview',
      'Tag management',
      'Full-text search',
      'Recent activity',
    ],
  ]);

  String get calendarHeaderTitle => _text(
    'calendar_header_title',
    isChinese ? '\u4e2a\u4eba\u65e5\u5386' : 'Calendar',
  );
  String get calendarHeaderSubtitle => _text(
    'calendar_header_subtitle',
    isChinese
        ? '\u7edf\u4e00\u7ba1\u7406\u4e8b\u4ef6\u3001\u63d0\u9192\u548c\u5468\u671f\u4efb\u52a1\u3002'
        : 'Track events, reminders, and recurring routines in one timeline.',
  );
  String get calendarTodayScheduleTitle => _text(
    'calendar_today_schedule_title',
    isChinese ? '\u4eca\u65e5\u5b89\u6392' : 'Today schedule',
  );
  String get calendarNewEvent => _text(
    'calendar_new_event',
    isChinese ? '\u65b0\u5efa\u4e8b\u4ef6' : 'New event',
  );
  String get calendarEventAdded => _text(
    'calendar_event_added',
    isChinese ? '\u4e8b\u4ef6\u5df2\u65b0\u5efa' : 'Event created',
  );
  String get calendarCompletedOn => _text(
    'calendar_completed_on',
    isChinese ? '\u4e8b\u4ef6\u5df2\u5b8c\u6210' : 'Event completed',
  );
  String get calendarCompletedOff => _text(
    'calendar_completed_off',
    isChinese ? '\u4e8b\u4ef6\u5df2\u91cd\u65b0\u6253\u5f00' : 'Event reopened',
  );
  String get calendarEmpty => _text(
    'calendar_empty',
    isChinese
        ? '\u8fd8\u6ca1\u6709\u4e8b\u4ef6\uff0c\u53ef\u4ee5\u5148\u65b0\u5efa\u4e00\u6761\u3002'
        : 'No events yet. Add your first one.',
  );
  List<String> get calendarScopeItems => _list('calendar_scope_items', [
    if (isChinese) ...[
      '\u65e5 / \u5468 / \u6708\u89c6\u56fe',
      '\u63d0\u9192',
      '\u91cd\u590d\u89c4\u5219',
      '\u5206\u7c7b\u989c\u8272',
      '\u5173\u8054\u7b14\u8bb0',
    ] else ...[
      'Day / week / month views',
      'Reminders',
      'Recurring rules',
      'Color categories',
      'Note linking',
    ],
  ]);

  String get travelHeaderTitle => _text(
    'travel_header_title',
    isChinese ? '\u65c5\u6e38\u89c4\u5212' : 'Travel Planner',
  );
  String get travelHeaderSubtitle => _text(
    'travel_header_subtitle',
    isChinese
        ? '\u5728\u4e00\u4e2a\u7a7a\u95f4\u91cc\u7ba1\u7406\u884c\u7a0b\u3001\u6e05\u5355\u548c\u51fa\u884c\u8d44\u6599\u3002'
        : 'Keep itineraries, checklists, and travel notes in one place.',
  );
  String get travelRecentPlansTitle => _text(
    'travel_recent_plans_title',
    isChinese ? '\u6700\u8fd1\u8ba1\u5212' : 'Recent plans',
  );
  String get travelNewTrip => _text(
    'travel_new_trip',
    isChinese ? '\u65b0\u5efa\u65c5\u884c' : 'New trip',
  );
  String get travelPlanAdded => _text(
    'travel_plan_added',
    isChinese ? '\u65c5\u884c\u8ba1\u5212\u5df2\u65b0\u5efa' : 'Trip created',
  );
  String get travelTodoOn => _text(
    'travel_todo_on',
    isChinese ? '\u5f85\u529e\u5df2\u5b8c\u6210' : 'Todo completed',
  );
  String get travelTodoOff => _text(
    'travel_todo_off',
    isChinese ? '\u5f85\u529e\u5df2\u91cd\u65b0\u6253\u5f00' : 'Todo reopened',
  );
  String get travelEmpty => _text(
    'travel_empty',
    isChinese
        ? '\u8fd8\u6ca1\u6709\u65c5\u884c\u8ba1\u5212\uff0c\u5148\u65b0\u5efa\u4e00\u4e2a\u3002'
        : 'No trips yet. Plan one to get started.',
  );
  List<String> get travelScopeItems => _list('travel_scope_items', [
    if (isChinese) ...[
      '\u5206\u5929\u884c\u7a0b',
      '\u9884\u7b97\u8ffd\u8e2a',
      '\u6253\u5305\u6e05\u5355',
      '\u8d44\u6599\u5f52\u6863',
      '\u5173\u8054\u65e5\u5386',
    ] else ...[
      'Daily itinerary',
      'Budget tracking',
      'Packing checklist',
      'Document archive',
      'Calendar linking',
    ],
  ]);

  String get knowledgeOverviewTagline => _text(
    'knowledge_overview_tagline',
    isChinese
        ? 'Markdown \u7b14\u8bb0\u3001\u6807\u7b7e\u4e0e\u7d22\u5f15'
        : 'Markdown notes, tags, and quick indexing',
  );
  String get calendarOverviewTagline => _text(
    'calendar_overview_tagline',
    isChinese
        ? '\u65e5\u7a0b\u3001\u63d0\u9192\u4e0e\u5468\u671f\u4efb\u52a1'
        : 'Schedule, reminders, and recurring tasks',
  );
  String get travelOverviewTagline => _text(
    'travel_overview_tagline',
    isChinese
        ? '\u884c\u7a0b\u3001\u9884\u7b97\u548c\u51fa\u884c\u8d44\u6599'
        : 'Trips, budget, checklists, and travel docs',
  );
  String get storageSaveFailed => _text(
    'storage_save_failed',
    isChinese ? '\u672c\u5730\u4fdd\u5b58\u5931\u8d25' : 'Local save failed',
  );
  String get inboxCategoryDefault => _text(
    'inbox_category_default',
    isChinese ? '\u6536\u4ef6\u7bb1' : 'Inbox',
  );
  String get generalCategoryDefault =>
      _text('general_category_default', isChinese ? '\u901a\u7528' : 'General');
  String get planningStageDefault => _text(
    'planning_stage_default',
    isChinese ? '\u89c4\u5212\u4e2d' : 'Planning',
  );
  String get defaultEventTimeRange =>
      _text('default_event_time_range', '09:00 - 10:00');
  String get defaultTripSchedule =>
      _text('default_trip_schedule', '2026/07/01 - 2026/07/03');
  String get firstTodoDefault => _text(
    'first_todo_default',
    isChinese
        ? '\u786e\u8ba4\u7b2c\u4e00\u4e2a\u51fa\u884c\u4efb\u52a1'
        : 'Confirm first travel task',
  );
  String get emptyFieldPlaceholder => _text('empty_field_placeholder', '-');
  String get justNowEnglish => _text('just_now_english', 'Just now');
  String get justNowChinese => _text('just_now_chinese', '\u521a\u521a');

  String get v1ScopeTitle =>
      _text('v1_scope_title', isChinese ? 'V1 \u8303\u56f4' : 'V1 scope');
  String get cancelAction =>
      _text('cancel_action', isChinese ? '\u53d6\u6d88' : 'Cancel');
  String get saveAction =>
      _text('save_action', isChinese ? '\u4fdd\u5b58' : 'Save');
  String get titleLabel =>
      _text('title_label', isChinese ? '\u6807\u9898' : 'Title');
  String get categoryLabel =>
      _text('category_label', isChinese ? '\u5206\u7c7b' : 'Category');
  String get summaryLabel =>
      _text('summary_label', isChinese ? '\u6458\u8981' : 'Summary');
  String get timeRangeLabel => _text(
    'time_range_label',
    isChinese ? '\u65f6\u95f4\u6bb5' : 'Time range',
  );
  String get noteLabel =>
      _text('note_label', isChinese ? '\u5907\u6ce8' : 'Note');
  String get scheduleLabel =>
      _text('schedule_label', isChinese ? '\u65e5\u7a0b' : 'Schedule');
  String get stageLabel =>
      _text('stage_label', isChinese ? '\u9636\u6bb5' : 'Stage');
  String get firstTodoLabel => _text(
    'first_todo_label',
    isChinese ? '\u9996\u4e2a\u5f85\u529e' : 'First todo',
  );
  String get addNoteDialogTitle => _text(
    'add_note_dialog_title',
    isChinese ? '\u65b0\u5efa\u7b14\u8bb0' : 'Create note',
  );
  String get addEventDialogTitle => _text(
    'add_event_dialog_title',
    isChinese ? '\u65b0\u5efa\u4e8b\u4ef6' : 'Create event',
  );
  String get addTripDialogTitle => _text(
    'add_trip_dialog_title',
    isChinese ? '\u65b0\u5efa\u65c5\u884c' : 'Create trip',
  );
  String get quickStatusLabel =>
      _text('quick_status_label', isChinese ? '\u8fdb\u5ea6' : 'Status');
  String get noteStarLabel =>
      _text('note_star_label', isChinese ? '\u6536\u85cf' : 'Star');
  String get noteUnstarLabel => _text(
    'note_unstar_label',
    isChinese ? '\u53d6\u6d88\u6536\u85cf' : 'Unstar',
  );

  String noteMetric(int count) => _text(
    'note_metric_template',
    isChinese ? '{count} \u7bc7\u7b14\u8bb0' : '{count} notes',
  ).replaceAll('{count}', '$count');

  String eventMetric(int count) => _text(
    'event_metric_template',
    isChinese ? '{count} \u4e2a\u4e8b\u4ef6' : '{count} events',
  ).replaceAll('{count}', '$count');

  String tripMetric(int count) => _text(
    'trip_metric_template',
    isChinese ? '{count} \u4e2a\u65c5\u884c\u8ba1\u5212' : '{count} trips',
  ).replaceAll('{count}', '$count');

  String starredStatus(int count) => _text(
    'starred_status_template',
    isChinese ? '\u5df2\u6536\u85cf {count} \u7bc7' : '{count} starred',
  ).replaceAll('{count}', '$count');

  String pendingStatus(int count) => _text(
    'pending_status_template',
    isChinese ? '\u5f85\u5904\u7406 {count} \u4e2a' : '{count} pending',
  ).replaceAll('{count}', '$count');

  String openTodoStatus(int count) => _text(
    'open_todo_status_template',
    isChinese ? '\u5f85\u529e {count} \u9879' : '{count} open todos',
  ).replaceAll('{count}', '$count');

  String joinSecondaryText(String leading, String trailing) =>
      '$leading | $trailing';
}
