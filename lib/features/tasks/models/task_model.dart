import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';

enum TaskPriority { high, medium, low }

extension TaskPriorityExtension on TaskPriority {
  Color get color {
    switch (this) {
      case TaskPriority.high:
        return AppColors.highPriority;
      case TaskPriority.medium:
        return AppColors.mediumPriority;
      case TaskPriority.low:
        return AppColors.lowPriority;
    }
  }
}

class TaskModel {
  final int? id;
  final String title;
  final String time;
  final String category;
  final TaskPriority priority;
  final bool isCompleted;

  const TaskModel({
    this.id,
    required this.title,
    required this.time,
    required this.category,
    required this.priority,
    this.isCompleted = false,
  });

  TaskModel copyWith({
    int? id,
    String? title,
    String? time,
    String? category,
    TaskPriority? priority,
    bool? isCompleted,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'time': time,
      'category': category,
      'priority': priority.index,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      time: map['time'] as String,
      category: map['category'] as String,
      priority: TaskPriority.values[map['priority'] as int],
      isCompleted: (map['isCompleted'] as int) == 1,
    );
  }

  IconData get categoryIcon {
    switch (category) {
      case 'Work':
        return Icons.work_outline_rounded;
      case 'Study':
        return Icons.menu_book_rounded;
      default:
        return Icons.person_outline_rounded;
    }
  }
}