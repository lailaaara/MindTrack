class HabitLog {
  final String id;
  final String habitId;
  final String userId;
  final String logDate;
  final int completedCount;
  final String notes;
  final DateTime createdAt;

  HabitLog({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.logDate,
    required this.completedCount,
    required this.notes,
    required this.createdAt,
  });

  factory HabitLog.fromJson(Map<String, dynamic> json) {
    return HabitLog(
      id: json['id'] ?? '',
      habitId: json['habit_id'] ?? '',
      userId: json['user_id'] ?? '',
      logDate: json['log_date'] ?? '',
      completedCount: json['completed_count'] ?? 1,
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'habit_id': habitId,
      'log_date': logDate,
      'completed_count': completedCount,
      'notes': notes,
    };
  }
}

