import 'focus_session.dart';

class DailyTrendItem {
  final String date;
  final String day;
  final int focusMinutes;
  final int sessionCount;
  final int habitsCompleted;

  DailyTrendItem({
    required this.date,
    required this.day,
    required this.focusMinutes,
    required this.sessionCount,
    required this.habitsCompleted,
  });

  factory DailyTrendItem.fromJson(Map<String, dynamic> json) {
    return DailyTrendItem(
      date: json['date'] ?? '',
      day: json['day'] ?? '',
      focusMinutes: json['focus_minutes'] ?? 0,
      sessionCount: json['session_count'] ?? 0,
      habitsCompleted: json['habits_completed'] ?? 0,
    );
  }
}

class StatisticSummary {
  final int todayFocusMinutes;
  final int todaySessionCount;
  final int totalFocusMinutes;
  final int totalSessions;
  final int averageFocusMinutes;
  final double averageConcentration;
  final int activeHabitsCount;
  final int todayCompletedHabitsCount;
  final int habitCompletionPercentage;
  final Map<int, int> concentrationDistribution;
  final List<DailyTrendItem> dailyTrend;
  final List<FocusSession> recentSessions;

  StatisticSummary({
    required this.todayFocusMinutes,
    required this.todaySessionCount,
    required this.totalFocusMinutes,
    required this.totalSessions,
    required this.averageFocusMinutes,
    required this.averageConcentration,
    required this.activeHabitsCount,
    required this.todayCompletedHabitsCount,
    required this.habitCompletionPercentage,
    required this.concentrationDistribution,
    required this.dailyTrend,
    required this.recentSessions,
  });

  factory StatisticSummary.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] ?? {};

    final distMap = <int, int>{};
    if (json['concentration_distribution'] != null) {
      final rawDist = json['concentration_distribution'] as Map<String, dynamic>;
      rawDist.forEach((k, v) {
        distMap[int.tryParse(k) ?? 1] = v is int ? v : int.tryParse(v.toString()) ?? 0;
      });
    }

    final trendList = <DailyTrendItem>[];
    if (json['daily_trend'] != null && json['daily_trend'] is List) {
      trendList.addAll(
        (json['daily_trend'] as List).map((i) => DailyTrendItem.fromJson(i)),
      );
    }

    final recentList = <FocusSession>[];
    if (json['recent_sessions'] != null && json['recent_sessions'] is List) {
      recentList.addAll(
        (json['recent_sessions'] as List).map((i) => FocusSession.fromJson(i)),
      );
    }

    return StatisticSummary(
      todayFocusMinutes: summary['today_focus_minutes'] ?? 0,
      todaySessionCount: summary['today_session_count'] ?? 0,
      totalFocusMinutes: summary['total_focus_minutes'] ?? 0,
      totalSessions: summary['total_sessions'] ?? 0,
      averageFocusMinutes: summary['average_focus_minutes'] ?? 0,
      averageConcentration: (summary['average_concentration'] is num)
          ? (summary['average_concentration'] as num).toDouble()
          : 0.0,
      activeHabitsCount: summary['active_habits_count'] ?? 0,
      todayCompletedHabitsCount: summary['today_completed_habits_count'] ?? 0,
      habitCompletionPercentage: summary['habit_completion_percentage'] ?? 0,
      concentrationDistribution: distMap,
      dailyTrend: trendList,
      recentSessions: recentList,
    );
  }
}

