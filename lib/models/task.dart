import 'package:flutter/material.dart';

enum TaskType { reminder, habit, checklist }

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final TaskType type;
  final List<ChecklistItem>? checklistItems;

  final TimeOfDay? reminderTime;
  final Duration? repeatInterval;

  bool isImportant;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
    this.checklistItems,
    this.reminderTime,
    this.repeatInterval,
    this.isImportant = false,
    this.isDone = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    TaskType? type,
    List<ChecklistItem>? checklistItems,
    TimeOfDay? reminderTime,
    Duration? repeatInterval,
    bool? isImportant,
    bool? isDone,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      type: type ?? this.type,
      checklistItems: checklistItems ?? this.checklistItems,
      reminderTime: reminderTime ?? this.reminderTime,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      isImportant: isImportant ?? this.isImportant,
      isDone: isDone ?? this.isDone,
    );
  }
}

class ChecklistItem {
  final String id;
  String text;
  List<ChecklistItem> subItems;
  DateTime? deadline;
  bool isChecked;

  ChecklistItem({
    required this.id,
    required this.text,
    this.subItems = const [],
    this.deadline,
    this.isChecked = false,
  });

  ChecklistItem copyWith({
    String? id,
    String? text,
    List<ChecklistItem>? subItems,
    DateTime? deadline,
    bool? isChecked,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      subItems: subItems ?? this.subItems,
      deadline: deadline ?? this.deadline,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}