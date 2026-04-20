import 'package:flutter/material.dart';

import '../../app/i18n/app_i18n.dart';

class LocalizedText {
  const LocalizedText({required this.english, required this.chinese});

  const LocalizedText.same(String value) : english = value, chinese = value;

  final String english;
  final String chinese;

  String resolve(AppLanguage language) => switch (language) {
    AppLanguage.english => english,
    AppLanguage.chinese => chinese,
  };
}

class ModuleOverview {
  const ModuleOverview({
    required this.id,
    required this.title,
    required this.tagline,
    required this.metric,
    required this.status,
    required this.icon,
  });

  final String id;
  final String title;
  final String tagline;
  final String metric;
  final String status;
  final IconData icon;
}

class KnowledgeNote {
  const KnowledgeNote({
    required this.id,
    required this.title,
    required this.category,
    required this.updatedAt,
    required this.summary,
    this.starred = false,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText category;
  final LocalizedText updatedAt;
  final LocalizedText summary;
  final bool starred;

  KnowledgeNote copyWith({
    String? id,
    LocalizedText? title,
    LocalizedText? category,
    LocalizedText? updatedAt,
    LocalizedText? summary,
    bool? starred,
  }) {
    return KnowledgeNote(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      updatedAt: updatedAt ?? this.updatedAt,
      summary: summary ?? this.summary,
      starred: starred ?? this.starred,
    );
  }
}

class CalendarEntry {
  const CalendarEntry({
    required this.id,
    required this.title,
    required this.timeRange,
    required this.category,
    required this.note,
    this.completed = false,
  });

  final String id;
  final LocalizedText title;
  final String timeRange;
  final LocalizedText category;
  final LocalizedText note;
  final bool completed;

  CalendarEntry copyWith({
    String? id,
    LocalizedText? title,
    String? timeRange,
    LocalizedText? category,
    LocalizedText? note,
    bool? completed,
  }) {
    return CalendarEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      timeRange: timeRange ?? this.timeRange,
      category: category ?? this.category,
      note: note ?? this.note,
      completed: completed ?? this.completed,
    );
  }
}

class TravelTodo {
  const TravelTodo({
    required this.id,
    required this.title,
    this.completed = false,
  });

  final String id;
  final LocalizedText title;
  final bool completed;

  TravelTodo copyWith({String? id, LocalizedText? title, bool? completed}) {
    return TravelTodo(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }
}

class TravelPlan {
  const TravelPlan({
    required this.id,
    required this.title,
    required this.schedule,
    required this.stage,
    required this.todos,
  });

  final String id;
  final LocalizedText title;
  final String schedule;
  final LocalizedText stage;
  final List<TravelTodo> todos;

  TravelPlan copyWith({
    String? id,
    LocalizedText? title,
    String? schedule,
    LocalizedText? stage,
    List<TravelTodo>? todos,
  }) {
    return TravelPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      schedule: schedule ?? this.schedule,
      stage: stage ?? this.stage,
      todos: todos ?? this.todos,
    );
  }
}
