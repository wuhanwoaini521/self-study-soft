import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/i18n/app_i18n.dart';
import '../../core/content/app_content_repository.dart';
import '../../core/models/app_models.dart';
import '../../shared/widgets/pixel_background.dart';
import '../calendar/calendar_page.dart';
import '../dashboard/dashboard_page.dart';
import '../knowledge/knowledge_page.dart';
import '../travel/travel_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
    required this.initialNotes,
    required this.initialEntries,
    required this.initialPlans,
  });

  final AppContentRepository repository;
  final List<KnowledgeNote> initialNotes;
  final List<CalendarEntry> initialEntries;
  final List<TravelPlan> initialPlans;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  late List<KnowledgeNote> _notes;
  late List<CalendarEntry> _entries;
  late List<TravelPlan> _plans;

  @override
  void initState() {
    super.initState();
    _notes = List<KnowledgeNote>.from(widget.initialNotes);
    _entries = List<CalendarEntry>.from(widget.initialEntries);
    _plans = List<TravelPlan>.from(widget.initialPlans);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final moduleOverview = _buildModuleOverview(strings);
    final todayItems = _buildTodayItems(strings);
    final focusCount = _pendingEventCount + _openTravelTodoCount;
    final destinations = <_ShellDestination>[
      _ShellDestination(
        label: strings.overviewNav,
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        page: DashboardPage(
          moduleOverview: moduleOverview,
          focusCount: focusCount,
          todayItems: todayItems,
          onOpenModule: _onSelect,
        ),
      ),
      _ShellDestination(
        label: strings.knowledgeNav,
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
        page: KnowledgePage(
          notes: _notes,
          onCreateNote: (title, category, summary) =>
              _createNote(strings, title, category, summary),
          onToggleStar: (noteId) => _toggleNoteStar(strings, noteId),
        ),
      ),
      _ShellDestination(
        label: strings.calendarNav,
        icon: Icons.calendar_month_outlined,
        selectedIcon: Icons.calendar_month,
        page: CalendarPage(
          entries: _entries,
          onCreateEvent: (title, timeRange, category, note) =>
              _createEvent(strings, title, timeRange, category, note),
          onToggleCompleted: (entryId) =>
              _toggleEventCompleted(strings, entryId),
        ),
      ),
      _ShellDestination(
        label: strings.travelNav,
        icon: Icons.luggage_outlined,
        selectedIcon: Icons.luggage,
        page: TravelPage(
          plans: _plans,
          onCreateTrip: (title, schedule, stage, firstTodo) =>
              _createTrip(strings, title, schedule, stage, firstTodo),
          onToggleTodo: (planId, todoId) =>
              _toggleTravelTodo(strings, planId, todoId),
        ),
      ),
    ];
    final current = destinations[_selectedIndex];

    if (width >= 960) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _selectedIndex,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: _onSelect,
                trailing: const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: _LanguageToggleButton(),
                ),
                destinations: destinations
                    .map(
                      (destination) => NavigationRailDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selectedIcon),
                        label: Text(destination.label),
                      ),
                    )
                    .toList(),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: PixelBackground(
                  child: ColoredBox(
                    color: Colors.transparent,
                    child: current.page,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(current.label),
        centerTitle: false,
        actions: const [_LanguageToggleButton()],
      ),
      body: PixelBackground(child: current.page),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onSelect,
        destinations: destinations
            .map(
              (destination) => NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
              ),
            )
            .toList(),
      ),
    );
  }

  int get _pendingEventCount =>
      _entries.where((entry) => !entry.completed).length;

  int get _openTravelTodoCount => _plans
      .expand((plan) => plan.todos)
      .where((todo) => !todo.completed)
      .length;

  int get _starredNoteCount => _notes.where((note) => note.starred).length;

  List<ModuleOverview> _buildModuleOverview(AppStrings strings) {
    return [
      ModuleOverview(
        id: 'knowledge',
        title: strings.knowledgeHeaderTitle,
        tagline: strings.knowledgeOverviewTagline,
        metric: strings.noteMetric(_notes.length),
        status: strings.starredStatus(_starredNoteCount),
        icon: Icons.menu_book_outlined,
      ),
      ModuleOverview(
        id: 'calendar',
        title: strings.calendarHeaderTitle,
        tagline: strings.calendarOverviewTagline,
        metric: strings.eventMetric(_entries.length),
        status: strings.pendingStatus(_pendingEventCount),
        icon: Icons.calendar_month_outlined,
      ),
      ModuleOverview(
        id: 'travel',
        title: strings.travelHeaderTitle,
        tagline: strings.travelOverviewTagline,
        metric: strings.tripMetric(_plans.length),
        status: strings.openTodoStatus(_openTravelTodoCount),
        icon: Icons.luggage_outlined,
      ),
    ];
  }

  List<String> _buildTodayItems(AppStrings strings) {
    final eventItems = _entries
        .where((entry) => !entry.completed)
        .take(2)
        .map(
          (entry) => strings.joinSecondaryText(
            entry.timeRange,
            entry.title.resolve(strings.language),
          ),
        );
    final todoItems = _plans
        .expand(
          (plan) => plan.todos
              .where((todo) => !todo.completed)
              .take(1)
              .map(
                (todo) => strings.joinSecondaryText(
                  plan.title.resolve(strings.language),
                  todo.title.resolve(strings.language),
                ),
              ),
        )
        .take(2);
    return [...eventItems, ...todoItems].take(3).toList();
  }

  void _onSelect(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _createNote(
    AppStrings strings,
    String title,
    String category,
    String summary,
  ) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    setState(() {
      _notes = [
        KnowledgeNote(
          id: 'note_${DateTime.now().microsecondsSinceEpoch}',
          title: LocalizedText.same(trimmedTitle),
          category: LocalizedText.same(
            category.trim().isEmpty
                ? strings.inboxCategoryDefault
                : category.trim(),
          ),
          updatedAt: LocalizedText(
            english: strings.justNowEnglish,
            chinese: strings.justNowChinese,
          ),
          summary: LocalizedText.same(
            summary.trim().isEmpty
                ? strings.emptyFieldPlaceholder
                : summary.trim(),
          ),
        ),
        ..._notes,
      ];
      _selectedIndex = 1;
    });

    unawaited(_persistNotes(strings));
    _showMessage(strings.knowledgeNoteAdded);
  }

  void _toggleNoteStar(AppStrings strings, String noteId) {
    bool starred = false;
    setState(() {
      _notes = _notes.map((note) {
        if (note.id != noteId) return note;
        final updated = note.copyWith(starred: !note.starred);
        starred = updated.starred;
        return updated;
      }).toList();
    });

    unawaited(_persistNotes(strings));
    _showMessage(
      starred ? strings.knowledgeFavoriteOn : strings.knowledgeFavoriteOff,
    );
  }

  void _createEvent(
    AppStrings strings,
    String title,
    String timeRange,
    String category,
    String note,
  ) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    setState(() {
      _entries = [
        CalendarEntry(
          id: 'event_${DateTime.now().microsecondsSinceEpoch}',
          title: LocalizedText.same(trimmedTitle),
          timeRange: timeRange.trim().isEmpty
              ? strings.defaultEventTimeRange
              : timeRange.trim(),
          category: LocalizedText.same(
            category.trim().isEmpty
                ? strings.generalCategoryDefault
                : category.trim(),
          ),
          note: LocalizedText.same(
            note.trim().isEmpty ? strings.emptyFieldPlaceholder : note.trim(),
          ),
        ),
        ..._entries,
      ];
      _selectedIndex = 2;
    });

    unawaited(_persistEntries(strings));
    _showMessage(strings.calendarEventAdded);
  }

  void _toggleEventCompleted(AppStrings strings, String entryId) {
    bool completed = false;
    setState(() {
      _entries = _entries.map((entry) {
        if (entry.id != entryId) return entry;
        final updated = entry.copyWith(completed: !entry.completed);
        completed = updated.completed;
        return updated;
      }).toList();
      _selectedIndex = 2;
    });

    unawaited(_persistEntries(strings));
    _showMessage(
      completed ? strings.calendarCompletedOn : strings.calendarCompletedOff,
    );
  }

  void _createTrip(
    AppStrings strings,
    String title,
    String schedule,
    String stage,
    String firstTodo,
  ) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    setState(() {
      _plans = [
        TravelPlan(
          id: 'trip_${DateTime.now().microsecondsSinceEpoch}',
          title: LocalizedText.same(trimmedTitle),
          schedule: schedule.trim().isEmpty
              ? strings.defaultTripSchedule
              : schedule.trim(),
          stage: LocalizedText.same(
            stage.trim().isEmpty ? strings.planningStageDefault : stage.trim(),
          ),
          todos: [
            TravelTodo(
              id: 'todo_${DateTime.now().microsecondsSinceEpoch}',
              title: LocalizedText.same(
                firstTodo.trim().isEmpty
                    ? strings.firstTodoDefault
                    : firstTodo.trim(),
              ),
            ),
          ],
        ),
        ..._plans,
      ];
      _selectedIndex = 3;
    });

    unawaited(_persistPlans(strings));
    _showMessage(strings.travelPlanAdded);
  }

  void _toggleTravelTodo(AppStrings strings, String planId, String todoId) {
    bool completed = false;
    setState(() {
      _plans = _plans.map((plan) {
        if (plan.id != planId) return plan;
        final updatedTodos = plan.todos.map((todo) {
          if (todo.id != todoId) return todo;
          final updated = todo.copyWith(completed: !todo.completed);
          completed = updated.completed;
          return updated;
        }).toList();
        return plan.copyWith(todos: updatedTodos);
      }).toList();
      _selectedIndex = 3;
    });

    unawaited(_persistPlans(strings));
    _showMessage(completed ? strings.travelTodoOn : strings.travelTodoOff);
  }

  Future<void> _persistNotes(AppStrings strings) async {
    try {
      await widget.repository.saveKnowledgeNotes(_notes);
    } catch (_) {
      _showMessage(strings.storageSaveFailed);
    }
  }

  Future<void> _persistEntries(AppStrings strings) async {
    try {
      await widget.repository.saveCalendarEntries(_entries);
    } catch (_) {
      _showMessage(strings.storageSaveFailed);
    }
  }

  Future<void> _persistPlans(AppStrings strings) async {
    try {
      await widget.repository.saveTravelPlans(_plans);
    } catch (_) {
      _showMessage(strings.storageSaveFailed);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ShellDestination {
  const _ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

class _LanguageToggleButton extends StatelessWidget {
  const _LanguageToggleButton();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final controller = AppLocaleScope.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Tooltip(
        message: strings.languageSwitchTooltip,
        child: TextButton(
          key: const Key('language_toggle_button'),
          onPressed: controller.toggleLanguage,
          child: Text(strings.languageSwitchLabel),
        ),
      ),
    );
  }
}
