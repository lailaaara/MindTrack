class FocusSession {
  final String id;
  final String userId;
  final String activityName;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final int targetDurationMinutes;
  final int concentrationLevel; // 1 - 5
  final String notes;
  final String status; // 'completed', 'interrupted', 'in_progress'
  final DateTime createdAt;

  FocusSession({
    required this.id,
    required this.userId,
    required this.activityName,
    required this.startTime,
    this.endTime,
    required this.durationMinutes,
    required this.targetDurationMinutes,
    required this.concentrationLevel,
    required this.notes,
    required this.status,
    required this.createdAt,
  });

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      activityName: json['activity_name'] ?? 'Sesi Fokus',
      startTime: json['start_time'] != null
          ? DateTime.parse(json['start_time']).toLocal()
          : DateTime.now(),
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time']).toLocal()
          : null,
      durationMinutes: json['duration_minutes'] ?? 0,
      targetDurationMinutes: json['target_duration_minutes'] ?? 25,
      concentrationLevel: json['concentration_level'] ?? 3,
      notes: json['notes'] ?? '',
      status: json['status'] ?? 'completed',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activity_name': activityName,
      'start_time': startTime.toUtc().toIso8601String(),
      'end_time': endTime?.toUtc().toIso8601String(),
      'duration_minutes': durationMinutes,
      'target_duration_minutes': targetDurationMinutes,
      'concentration_level': concentrationLevel,
      'notes': notes,
      'status': status,
    };
  }

  String get concentrationLabel {
    switch (concentrationLevel) {
      case 5:
        return 'Sangat Tinggi (Penuh)';
      case 4:
        return 'Tinggi';
      case 3:
        return 'Sedang';
      case 2:
        return 'Rendah';
      case 1:
        return 'Sangat Rendah (Banyak Gangguan)';
      default:
        return 'Sedang';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'interrupted':
        return 'Terinterupsi';
      case 'in_progress':
        return 'Berlangsung';
      default:
        return status;
    }
  }
}

