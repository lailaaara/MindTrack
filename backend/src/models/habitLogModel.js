const { supabase, isConfigured, defaultUserId } = require('../config/supabaseClient');
const crypto = require('crypto');

let memoryHabitLogs = [
  {
    id: '33333333-3333-3333-3333-333333333301',
    habit_id: '11111111-1111-1111-1111-111111111101',
    user_id: defaultUserId,
    log_date: new Date().toISOString().split('T')[0],
    completed_count: 1,
    notes: 'Selesai setup project awal',
    created_at: new Date().toISOString()
  },
  {
    id: '33333333-3333-3333-3333-333333333302',
    habit_id: '11111111-1111-1111-1111-111111111102',
    user_id: defaultUserId,
    log_date: new Date().toISOString().split('T')[0],
    completed_count: 1,
    notes: 'Bab 3 selesai dibaca',
    created_at: new Date().toISOString()
  },
  {
    id: '33333333-3333-3333-3333-333333333303',
    habit_id: '11111111-1111-1111-1111-111111111101',
    user_id: defaultUserId,
    log_date: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString().split('T')[0],
    completed_count: 1,
    notes: 'Belajar state management',
    created_at: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString()
  },
  {
    id: '33333333-3333-3333-3333-333333333304',
    habit_id: '11111111-1111-1111-1111-111111111103',
    user_id: defaultUserId,
    log_date: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString().split('T')[0],
    completed_count: 1,
    notes: 'Lari 3 km di lapangan',
    created_at: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString()
  }
];

class HabitLogModel {
  static async getAll(userId = defaultUserId, filters = {}) {
    if (isConfigured && supabase) {
      let query = supabase
        .from('habit_logs')
        .select(`
          *,
          habits (
            title,
            category,
            color,
            target_count
          )
        `)
        .eq('user_id', userId)
        .order('log_date', { ascending: false });

      if (filters.habit_id) {
        query = query.eq('habit_id', filters.habit_id);
      }
      if (filters.log_date) {
        query = query.eq('log_date', filters.log_date);
      }

      const { data, error } = await query;
      if (error) throw error;
      return data;
    }

    let list = memoryHabitLogs.filter((l) => l.user_id === userId);
    if (filters.habit_id) {
      list = list.filter((l) => l.habit_id === filters.habit_id);
    }
    if (filters.log_date) {
      list = list.filter((l) => l.log_date === filters.log_date);
    }
    return list.sort((a, b) => new Date(b.log_date) - new Date(a.log_date));
  }

  static async getTodayLogs(userId = defaultUserId) {
    const todayStr = new Date().toISOString().split('T')[0];
    return this.getAll(userId, { log_date: todayStr });
  }

  static async getByHabitId(habitId, userId = defaultUserId) {
    return this.getAll(userId, { habit_id: habitId });
  }

  static async createOrUpsert(logData, userId = defaultUserId) {
    const todayStr = new Date().toISOString().split('T')[0];
    const logDate = logData.log_date || todayStr;
    const completedCount = Number(logData.completed_count) || 1;

    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habit_logs')
        .upsert(
          {
            habit_id: logData.habit_id,
            user_id: userId,
            log_date: logDate,
            completed_count: completedCount,
            notes: logData.notes || ''
          },
          { onConflict: 'habit_id,log_date' }
        )
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const existingIdx = memoryHabitLogs.findIndex(
      (l) => l.habit_id === logData.habit_id && l.log_date === logDate && l.user_id === userId
    );

    if (existingIdx !== -1) {
      memoryHabitLogs[existingIdx].completed_count = completedCount;
      if (logData.notes !== undefined) {
        memoryHabitLogs[existingIdx].notes = logData.notes;
      }
      return memoryHabitLogs[existingIdx];
    }

    const newLog = {
      id: crypto.randomUUID(),
      habit_id: logData.habit_id,
      user_id: userId,
      log_date: logDate,
      completed_count: completedCount,
      notes: logData.notes || '',
      created_at: new Date().toISOString()
    };
    memoryHabitLogs.unshift(newLog);
    return newLog;
  }

  static async update(id, updateData, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habit_logs')
        .update(updateData)
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const idx = memoryHabitLogs.findIndex((l) => l.id === id && l.user_id === userId);
    if (idx === -1) return null;
    memoryHabitLogs[idx] = { ...memoryHabitLogs[idx], ...updateData };
    return memoryHabitLogs[idx];
  }

  static async delete(id, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habit_logs')
        .delete()
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const idx = memoryHabitLogs.findIndex((l) => l.id === id && l.user_id === userId);
    if (idx === -1) return null;
    const deleted = memoryHabitLogs.splice(idx, 1);
    return deleted[0];
  }

  static async deleteByHabitAndDate(habitId, logDate, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habit_logs')
        .delete()
        .eq('habit_id', habitId)
        .eq('log_date', logDate)
        .eq('user_id', userId)
        .select();

      if (error) throw error;
      return data;
    }

    const idx = memoryHabitLogs.findIndex(
      (l) => l.habit_id === habitId && l.log_date === logDate && l.user_id === userId
    );
    if (idx !== -1) {
      return memoryHabitLogs.splice(idx, 1);
    }
    return null;
  }
}

module.exports = HabitLogModel;
