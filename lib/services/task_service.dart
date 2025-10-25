import 'package:flutter/foundation.dart';
import '../models/task.dart';

class TaskService extends ChangeNotifier {
  final List<Task> _tasks = [];
  final List<Task> _archive = [];

  List<Task> get tasks => _tasks;
  List<Task> get archivedTasks => _archive;

  void addTask(Task task) {
    _tasks.add(task);
    notifyListeners();
  }

  void updateTask(Task updatedTask) {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      // Якщо виконано - тепер не архівуємо одразу, а очікуємо вибору користувача (наприклад, діалог у UI)
      notifyListeners();
    }
  }

  void toggleImportant(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isImportant: !_tasks[index].isImportant);
      notifyListeners();
    }
  }

  void toggleDone(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updatedTask = _tasks[index].copyWith(isDone: !_tasks[index].isDone);
      updateTask(updatedTask);
    }
  }

  void toggleChecklistItem(String taskId, String itemId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1 && _tasks[index].checklistItems != null) {
      final items = _tasks[index].checklistItems!;
      final itemIdx = items.indexWhere((i) => i.id == itemId);
      if (itemIdx != -1) {
        items[itemIdx] = items[itemIdx].copyWith(isChecked: !items[itemIdx].isChecked);
        // Якщо всі позначені — завдання виконане
        final allChecked = _allItemsChecked(items);
        final updatedTask = _tasks[index].copyWith(
          checklistItems: List<ChecklistItem>.from(items),
          isDone: allChecked,
        );
        updateTask(updatedTask);
      }
    }
  }

  // рекурсивно перевіряє, чи всі пункти і підпункти позначені
  bool _allItemsChecked(List<ChecklistItem> items) {
    for (final item in items) {
      if (!item.isChecked) return false;
      if (item.subItems.isNotEmpty && !_allItemsChecked(item.subItems)) {
        return false;
      }
    }
    return true;
  }

  /// Архівувати завдання
  void archiveTask(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index].copyWith(isDone: true);
      _archive.add(task);
      _tasks.removeAt(index);
      notifyListeners();
    }
  }

  /// Розархівація
  void unarchiveTask(String id) {
    final index = _archive.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _archive[index].copyWith(isDone: false);
      _tasks.add(task);
      _archive.removeAt(index);
      notifyListeners();
    }
  }

  /// Видалити завдання (з активних)
  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  /// Видалити завдання з архіву
  void deleteArchivedTask(String id) {
    _archive.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  List<Task> getTasksForDay(DateTime day) {
    final check = DateTime(day.year, day.month, day.day);

    List<Task> result = [];
    for (var task in _tasks) {
      final start = DateTime(task.date.year, task.date.month, task.date.day);

      if (task.type == TaskType.habit && task.repeatInterval != null) {
        if (task.repeatInterval == const Duration(hours: 1)) {
          // Додаємо завдання на кожну годину доби
          if (check.isAfter(start) || check.isAtSameMomentAs(start)) {
            for (int h = 0; h < 24; h++) {
              final taskForHour = task.copyWith(
                date: DateTime(check.year, check.month, check.day, h),
              );
              result.add(taskForHour);
            }
            continue;
          }
        }
        if (task.repeatInterval == const Duration(days: 1)) {
          if (check.isAfter(start) || check.isAtSameMomentAs(start)) {
            result.add(task);
            continue;
          }
        }
        if (task.repeatInterval == const Duration(days: 7)) {
          if (check.weekday == start.weekday &&
              (check.isAfter(start) || check.isAtSameMomentAs(start))) {
            result.add(task);
            continue;
          }
        }
        if (task.repeatInterval == const Duration(days: 30)) {
          if (check.day == start.day &&
              (check.isAfter(start) || check.isAtSameMomentAs(start))) {
            result.add(task);
            continue;
          }
        }
      }

      if (task.date.year == day.year &&
          task.date.month == day.month &&
          task.date.day == day.day) {
        result.add(task);
      }
    }

    result.sort((a, b) {
      if (a.isImportant != b.isImportant) {
        return b.isImportant ? 1 : -1;
      }
      if (a.isDone != b.isDone) {
        return a.isDone ? 1 : -1;
      }
      return 0;
    });

    return result;
  }

  Map<DateTime, List<Task>> getTasksGroupedByDate() {
    Map<DateTime, List<Task>> grouped = {};
    for (var task in _tasks) {
      final date = DateTime(task.date.year, task.date.month, task.date.day);
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(task);
    }
    return grouped;
  }

  List<Task> getTasksByType(TaskType type) {
    return _tasks.where((task) => task.type == type).toList();
  }
}