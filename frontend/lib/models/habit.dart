import 'package:flutter/material.dart';
import 'habit_log.dart';

class Habit {
  final String id;
  final String userId;
  final String title;
  final String description;
  final int targetCount;
  final String frequency; // 'daily', 'weekly'
  final String category;
  final String colorHex;
  final bool isActive;
  final bool completedToday;
  final int currentCount;
  final List<HabitLog> habitLogs;
  final DateTime createdAt;

  Habit({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.targetCount,
    required this.frequency,
    required this.category,
    required this.colorHex,
    required this.isActive,
    required this.completedToday,
    required this.currentCount,
    required this.habitLogs,
    required this.createdAt,
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    List<HabitLog> logs = [];
    if (json['habit_logs'] != null && json['habit_logs'] is List) {
      logs = (json['habit_logs'] as List)
          .map((item) => HabitLog.fromJson(item))
          .toList();
    }

    return Habit(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      targetCount: json['target_count'] ?? 1,
      frequency: json['frequency'] ?? 'daily',
      category: json['category'] ?? 'General',
      colorHex: json['color'] ?? '#0A2540',
      isActive: json['is_active'] ?? true,
      completedToday: json['completed_today'] ?? false,
      currentCount: json['current_count'] ?? 0,
      habitLogs: logs,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'target_count': targetCount,
      'frequency': frequency,
      'category': category,
      'color': colorHex,
      'is_active': isActive,
    };
  }

  Color get color {
    try {
      final hex = colorHex.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
    } catch (_) {}
    return const Color(0xFF0A2540);
  }

  double get progressPercentage {
    if (targetCount <= 0) return 0.0;
    final progress = currentCount / targetCount;
    return progress.clamp(0.0, 1.0);
  }
}

