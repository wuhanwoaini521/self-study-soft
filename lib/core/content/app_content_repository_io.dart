import 'dart:io';

import '../../app/i18n/app_i18n.dart';
import '../models/app_models.dart';
import 'app_content_repository.dart';

AppContentRepository createAppContentRepository({String? rootPath}) {
  return LocalMarkdownContentRepository(
    rootPath: rootPath ?? LocalMarkdownContentRepository.defaultRootPath(),
  );
}

class LocalMarkdownContentRepository implements AppContentRepository {
  LocalMarkdownContentRepository({required this.rootPath});

  final String rootPath;

  static String defaultRootPath() {
    final override = Platform.environment['SELF_STUDY_SOFT_CONTENT_ROOT'];
    if (override != null && override.trim().isNotEmpty) {
      return override.trim();
    }

    return _join(Directory.current.path, 'content');
  }

  @override
  Future<AppContentBundle> load() async {
    final englishSections = await _readSimpleSections(
      _join(_join(rootPath, 'i18n'), 'en.md'),
    );
    final chineseSections = await _readSimpleSections(
      _join(_join(rootPath, 'i18n'), 'zh.md'),
    );
    final settingsSections = await _readSimpleSections(
      _join(rootPath, 'settings.md'),
    );
    final knowledgeRecords = await _readRecords(
      _join(_join(rootPath, 'data'), 'knowledge.md'),
    );
    final calendarRecords = await _readRecords(
      _join(_join(rootPath, 'data'), 'calendar.md'),
    );
    final travelRecords = await _readRecords(
      _join(_join(rootPath, 'data'), 'travel.md'),
    );

    return AppContentBundle(
      rootPath: rootPath,
      initialLanguage: AppLanguage.fromCode(
        settingsSections['language'] ?? AppLanguage.english.code,
      ),
      textCatalog: AppTextCatalog(
        englishSections: englishSections,
        chineseSections: chineseSections,
      ),
      notes: knowledgeRecords.map(_recordToNote).toList(),
      entries: calendarRecords.map(_recordToCalendarEntry).toList(),
      plans: travelRecords.map(_recordToTravelPlan).toList(),
    );
  }

  @override
  Future<void> saveLanguage(AppLanguage language) async {
    await _writeText(
      _join(rootPath, 'settings.md'),
      '# language\n${language.code}\n',
    );
  }

  @override
  Future<void> saveKnowledgeNotes(List<KnowledgeNote> notes) async {
    final buffer = StringBuffer();
    for (final note in notes) {
      buffer
        ..writeln('# ${note.id}')
        ..writeln('starred: ${note.starred}')
        ..writeln('category_en: ${_singleLine(note.category.english)}')
        ..writeln('category_zh: ${_singleLine(note.category.chinese)}')
        ..writeln('updated_at_en: ${_singleLine(note.updatedAt.english)}')
        ..writeln('updated_at_zh: ${_singleLine(note.updatedAt.chinese)}')
        ..writeln()
        ..writeln('## title_en')
        ..writeln(note.title.english.trim())
        ..writeln()
        ..writeln('## title_zh')
        ..writeln(note.title.chinese.trim())
        ..writeln()
        ..writeln('## summary_en')
        ..writeln(note.summary.english.trim())
        ..writeln()
        ..writeln('## summary_zh')
        ..writeln(note.summary.chinese.trim())
        ..writeln();
    }

    await _writeText(
      _join(_join(rootPath, 'data'), 'knowledge.md'),
      buffer.toString(),
    );
  }

  @override
  Future<void> saveCalendarEntries(List<CalendarEntry> entries) async {
    final buffer = StringBuffer();
    for (final entry in entries) {
      buffer
        ..writeln('# ${entry.id}')
        ..writeln('time_range: ${_singleLine(entry.timeRange)}')
        ..writeln('completed: ${entry.completed}')
        ..writeln('category_en: ${_singleLine(entry.category.english)}')
        ..writeln('category_zh: ${_singleLine(entry.category.chinese)}')
        ..writeln()
        ..writeln('## title_en')
        ..writeln(entry.title.english.trim())
        ..writeln()
        ..writeln('## title_zh')
        ..writeln(entry.title.chinese.trim())
        ..writeln()
        ..writeln('## note_en')
        ..writeln(entry.note.english.trim())
        ..writeln()
        ..writeln('## note_zh')
        ..writeln(entry.note.chinese.trim())
        ..writeln();
    }

    await _writeText(
      _join(_join(rootPath, 'data'), 'calendar.md'),
      buffer.toString(),
    );
  }

  @override
  Future<void> saveTravelPlans(List<TravelPlan> plans) async {
    final buffer = StringBuffer();
    for (final plan in plans) {
      buffer
        ..writeln('# ${plan.id}')
        ..writeln('schedule: ${_singleLine(plan.schedule)}')
        ..writeln('stage_en: ${_singleLine(plan.stage.english)}')
        ..writeln('stage_zh: ${_singleLine(plan.stage.chinese)}')
        ..writeln()
        ..writeln('## title_en')
        ..writeln(plan.title.english.trim())
        ..writeln()
        ..writeln('## title_zh')
        ..writeln(plan.title.chinese.trim())
        ..writeln()
        ..writeln('## todos');

      for (final todo in plan.todos) {
        final marker = todo.completed ? 'x' : ' ';
        buffer.writeln(
          '- [$marker] ${todo.id} | ${_singleLine(todo.title.english)} | ${_singleLine(todo.title.chinese)}',
        );
      }

      buffer.writeln();
    }

    await _writeText(
      _join(_join(rootPath, 'data'), 'travel.md'),
      buffer.toString(),
    );
  }

  Future<Map<String, String>> _readSimpleSections(String path) async {
    final file = File(path);
    final content = await file.readAsString();
    return _parseSimpleSections(content);
  }

  Future<List<_MarkdownRecord>> _readRecords(String path) async {
    final file = File(path);
    final content = await file.readAsString();
    return _parseStructuredRecords(content);
  }

  Future<void> _writeText(String path, String content) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  KnowledgeNote _recordToNote(_MarkdownRecord record) {
    return KnowledgeNote(
      id: record.id,
      title: _localizedText(record, 'title'),
      category: LocalizedText(
        english: record.metadata['category_en'] ?? '',
        chinese: record.metadata['category_zh'] ?? '',
      ),
      updatedAt: LocalizedText(
        english: record.metadata['updated_at_en'] ?? '',
        chinese: record.metadata['updated_at_zh'] ?? '',
      ),
      summary: _localizedText(record, 'summary'),
      starred: _parseBool(record.metadata['starred']),
    );
  }

  CalendarEntry _recordToCalendarEntry(_MarkdownRecord record) {
    return CalendarEntry(
      id: record.id,
      title: _localizedText(record, 'title'),
      timeRange: record.metadata['time_range'] ?? '',
      category: LocalizedText(
        english: record.metadata['category_en'] ?? '',
        chinese: record.metadata['category_zh'] ?? '',
      ),
      note: _localizedText(record, 'note'),
      completed: _parseBool(record.metadata['completed']),
    );
  }

  TravelPlan _recordToTravelPlan(_MarkdownRecord record) {
    return TravelPlan(
      id: record.id,
      title: _localizedText(record, 'title'),
      schedule: record.metadata['schedule'] ?? '',
      stage: LocalizedText(
        english: record.metadata['stage_en'] ?? '',
        chinese: record.metadata['stage_zh'] ?? '',
      ),
      todos: _parseTodos(record.sections['todos'] ?? ''),
    );
  }

  LocalizedText _localizedText(_MarkdownRecord record, String sectionPrefix) {
    return LocalizedText(
      english: record.sections['${sectionPrefix}_en'] ?? '',
      chinese: record.sections['${sectionPrefix}_zh'] ?? '',
    );
  }

  List<TravelTodo> _parseTodos(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.startsWith('- ['))
        .map((line) {
          final isCompleted =
              line.startsWith('- [x]') || line.startsWith('- [X]');
          final payload = line.substring(6).trim();
          final parts = payload.split('|').map((part) => part.trim()).toList();
          if (parts.length < 3) {
            throw FormatException('Invalid todo line: $line');
          }

          return TravelTodo(
            id: parts[0],
            title: LocalizedText(english: parts[1], chinese: parts[2]),
            completed: isCompleted,
          );
        })
        .toList();
  }
}

class _MarkdownRecord {
  const _MarkdownRecord({
    required this.id,
    required this.metadata,
    required this.sections,
  });

  final String id;
  final Map<String, String> metadata;
  final Map<String, String> sections;
}

class _MarkdownRecordBuilder {
  _MarkdownRecordBuilder(this.id);

  final String id;
  final Map<String, String> metadata = <String, String>{};
  final Map<String, String> sections = <String, String>{};

  _MarkdownRecord build() {
    return _MarkdownRecord(
      id: id,
      metadata: Map<String, String>.unmodifiable(metadata),
      sections: Map<String, String>.unmodifiable(sections),
    );
  }
}

Map<String, String> _parseSimpleSections(String content) {
  final normalized = content.replaceAll('\r\n', '\n');
  final sections = <String, String>{};
  String? currentKey;
  final buffer = StringBuffer();

  void commit() {
    final key = currentKey;
    if (key == null) {
      buffer.clear();
      return;
    }
    sections[key] = buffer.toString().trim();
    buffer.clear();
  }

  for (final rawLine in normalized.split('\n')) {
    final line = rawLine.trimRight();
    if (line.startsWith('# ')) {
      commit();
      currentKey = line.substring(2).trim();
      continue;
    }
    if (currentKey != null) {
      buffer.writeln(line);
    }
  }

  commit();
  return sections;
}

List<_MarkdownRecord> _parseStructuredRecords(String content) {
  final normalized = content.replaceAll('\r\n', '\n');
  final records = <_MarkdownRecord>[];
  _MarkdownRecordBuilder? current;
  String? currentSection;
  final sectionBuffer = StringBuffer();

  void commitSection() {
    final builder = current;
    final section = currentSection;
    if (builder == null || section == null) {
      sectionBuffer.clear();
      return;
    }
    builder.sections[section] = sectionBuffer.toString().trim();
    sectionBuffer.clear();
  }

  void commitRecord() {
    commitSection();
    final builder = current;
    if (builder != null) {
      records.add(builder.build());
      current = null;
      currentSection = null;
    }
  }

  for (final rawLine in normalized.split('\n')) {
    final line = rawLine.trimRight();
    if (line.startsWith('# ')) {
      commitRecord();
      current = _MarkdownRecordBuilder(line.substring(2).trim());
      continue;
    }
    if (line.startsWith('## ')) {
      commitSection();
      currentSection = line.substring(3).trim();
      continue;
    }
    if (current == null) {
      continue;
    }
    final builder = current;
    if (builder == null) {
      continue;
    }
    if (currentSection == null) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      final separatorIndex = trimmed.indexOf(':');
      if (separatorIndex <= 0) {
        continue;
      }
      final key = trimmed.substring(0, separatorIndex).trim();
      final value = trimmed.substring(separatorIndex + 1).trim();
      builder.metadata[key] = value;
      continue;
    }
    sectionBuffer.writeln(line);
  }

  commitRecord();
  return records;
}

bool _parseBool(String? value) => value?.trim().toLowerCase() == 'true';

String _singleLine(String value) => value.replaceAll('\n', ' ').trim();

String _join(String left, String right) =>
    '$left${Platform.pathSeparator}$right';
