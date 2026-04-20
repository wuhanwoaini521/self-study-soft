import '../../app/i18n/app_i18n.dart';
import '../models/app_models.dart';

class AppContentBundle {
  const AppContentBundle({
    required this.rootPath,
    required this.initialLanguage,
    required this.textCatalog,
    required this.notes,
    required this.entries,
    required this.plans,
  });

  final String rootPath;
  final AppLanguage initialLanguage;
  final AppTextCatalog textCatalog;
  final List<KnowledgeNote> notes;
  final List<CalendarEntry> entries;
  final List<TravelPlan> plans;
}

abstract class AppContentRepository {
  Future<AppContentBundle> load();

  Future<void> saveLanguage(AppLanguage language);

  Future<void> saveKnowledgeNotes(List<KnowledgeNote> notes);

  Future<void> saveCalendarEntries(List<CalendarEntry> entries);

  Future<void> saveTravelPlans(List<TravelPlan> plans);
}
