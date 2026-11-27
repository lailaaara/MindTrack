const FocusSessionModel = require('../models/focusSessionModel');
const HabitModel = require('../models/habitModel');
const HabitLogModel = require('../models/habitLogModel');
const { defaultUserId } = require('../config/supabaseClient');

class StatisticController {
  // GET /api/statistics
  static async getSummary(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;

      const sessions = await FocusSessionModel.getAll(userId);
      const habits = await HabitModel.getAll(userId);
      const habitLogs = await HabitLogModel.getAll(userId);

      const todayStr = new Date().toISOString().split('T')[0];

      // 1. Perhitungan Sesi Fokus
      const totalSessions = sessions.length;
      const totalFocusMinutes = sessions.reduce((acc, curr) => acc + (Number(curr.duration_minutes) || 0), 0);
      const averageFocusMinutes = totalSessions > 0 ? Math.round(totalFocusMinutes / totalSessions) : 0;

      const todaySessions = sessions.filter((s) => {
        const sessionDate = new Date(s.start_time).toISOString().split('T')[0];
        return sessionDate === todayStr;
      });
      const todayFocusMinutes = todaySessions.reduce((acc, curr) => acc + (Number(curr.duration_minutes) || 0), 0);
      const todaySessionCount = todaySessions.length;

      const totalConcentration = sessions.reduce((acc, curr) => acc + (Number(curr.concentration_level) || 0), 0);
      const averageConcentration = totalSessions > 0 ? (totalConcentration / totalSessions).toFixed(1) : 0;

      const concentrationDistribution = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 };
      sessions.forEach((s) => {
        const level = s.concentration_level;
        if (concentrationDistribution[level] !== undefined) {
          concentrationDistribution[level] += 1;
        }
      });

      // 2. Perhitungan Habit Tracker
      const activeHabitsCount = habits.filter((h) => h.is_active).length;
      const todayCompletedHabitsCount = habits.filter((h) => h.completed_today).length;
      const habitCompletionPercentage = activeHabitsCount > 0
        ? Math.round((todayCompletedHabitsCount / activeHabitsCount) * 100)
        : 0;

      // 3. Data Harian 7 Hari Terakhir (Daily Trend)
      const last7Days = [];
      const dayNames = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

      for (let i = 6; i >= 0; i--) {
        const d = new Date();
        d.setDate(d.getDate() - i);
        const dateStr = d.toISOString().split('T')[0];
        const dayLabel = dayNames[d.getDay()];

        const daySessions = sessions.filter((s) => {
          const sDate = new Date(s.start_time).toISOString().split('T')[0];
          return sDate === dateStr;
        });
        const minutes = daySessions.reduce((acc, curr) => acc + (Number(curr.duration_minutes) || 0), 0);

        const dayLogs = habitLogs.filter((l) => l.log_date === dateStr);

        last7Days.push({
          date: dateStr,
          day: dayLabel,
          focus_minutes: minutes,
          session_count: daySessions.length,
          habits_completed: dayLogs.length
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Statistik produktivitas berhasil dihitung',
        data: {
          summary: {
            today_focus_minutes: todayFocusMinutes,
            today_session_count: todaySessionCount,
            total_focus_minutes: totalFocusMinutes,
            total_sessions: totalSessions,
            average_focus_minutes: averageFocusMinutes,
            average_concentration: Number(averageConcentration),
            active_habits_count: activeHabitsCount,
            today_completed_habits_count: todayCompletedHabitsCount,
            habit_completion_percentage: habitCompletionPercentage
          },
          concentration_distribution: concentrationDistribution,
          daily_trend: last7Days,
          recent_sessions: sessions.slice(0, 5)
        }
      });
    } catch (error) {
      console.error('Error get statistics:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil data statistik',
        error: error.message
      });
    }
  }
}

module.exports = StatisticController;
