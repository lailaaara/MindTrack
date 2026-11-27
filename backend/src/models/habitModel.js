const { supabase, isConfigured, defaultUserId } = require('../config/supabaseClient');
const crypto = require('crypto');

let memoryHabits = [
  {
    id: '11111111-1111-1111-1111-111111111101',
    user_id: defaultUserId,
    title: 'Belajar Pemrograman Dart & Flutter',
    description: 'Mengerjakan modul praktikum PPB dan eksplorasi widget',
    target_count: 1,
    frequency: 'daily',
    category: 'Belajar',
    color: '#0A2540',
    is_active: true,
    created_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString()
  },
  {
    id: '11111111-1111-1111-1111-111111111102',
    user_id: defaultUserId,
    title: 'Membaca Buku 20 Halaman',
    description: 'Membaca buku non-fiksi atau pengembangan diri',
    target_count: 1,
    frequency: 'daily',
    category: 'Edukasi',
    color: '#0E7490',
    is_active: true,
    created_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString()
  },
  {
    id: '11111111-1111-1111-1111-111111111103',
    user_id: defaultUserId,
    title: 'Olahraga Pagi / Jogging',
    description: 'Latihan fisik ringan agar tubuh tetap bugar',
    target_count: 1,
    frequency: 'daily',
    category: 'Kesehatan',
    color: '#059669',
    is_active: true,
    created_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString()
  },
  {
    id: '11111111-1111-1111-1111-111111111104',
    user_id: defaultUserId,
    title: 'Mengerjakan Tugas Kuliah',
    description: 'Menyelesaikan laporan dan review materi mingguan',
    target_count: 1,
    frequency: 'daily',
    category: 'Akademik',
    color: '#7C3AED',
    is_active: true,
    created_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString()
  }
];

class HabitModel {
  static async getAll(userId = defaultUserId) {
    if (isConfigured && supabase) {
      const todayStr = new Date().toISOString().split('T')[0];
      const { data: habits, error } = await supabase
        .from('habits')
        .select(`
          *,
          habit_logs (
            id,
            log_date,
            completed_count,
            notes
          )
        `)
        .eq('user_id', userId)
        .order('created_at', { ascending: false });

      if (error) throw error;

      return habits.map((h) => {
        const todayLog = (h.habit_logs || []).find((l) => l.log_date === todayStr);
        const completedCount = todayLog ? todayLog.completed_count : 0;
        const isCompletedToday = completedCount >= h.target_count;
        return {
          ...h,
          completed_today: isCompletedToday,
          current_count: completedCount,
          total_completed_logs: (h.habit_logs || []).length
        };
      });
    }

    const HabitLogModel = require('./habitLogModel');
    const todayLogs = await HabitLogModel.getTodayLogs(userId);

    return memoryHabits
      .filter((h) => h.user_id === userId)
      .map((h) => {
        const log = todayLogs.find((l) => l.habit_id === h.id);
        const count = log ? log.completed_count : 0;
        return {
          ...h,
          completed_today: count >= h.target_count,
          current_count: count
        };
      });
  }

  static async getById(id, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habits')
        .select(`
          *,
          habit_logs (
            id,
            log_date,
            completed_count,
            notes,
            created_at
          )
        `)
        .eq('id', id)
        .eq('user_id', userId)
        .single();

      if (error) {
        if (error.code === 'PGRST116') return null;
        throw error;
      }

      const todayStr = new Date().toISOString().split('T')[0];
      const todayLog = (data.habit_logs || []).find((l) => l.log_date === todayStr);
      return {
        ...data,
        completed_today: todayLog ? todayLog.completed_count >= data.target_count : false,
        current_count: todayLog ? todayLog.completed_count : 0
      };
    }

    const habit = memoryHabits.find((h) => h.id === id && h.user_id === userId);
    if (!habit) return null;

    const HabitLogModel = require('./habitLogModel');
    const logs = await HabitLogModel.getByHabitId(id, userId);
    const todayStr = new Date().toISOString().split('T')[0];
    const todayLog = logs.find((l) => l.log_date === todayStr);

    return {
      ...habit,
      completed_today: todayLog ? todayLog.completed_count >= habit.target_count : false,
      current_count: todayLog ? todayLog.completed_count : 0,
      habit_logs: logs
    };
  }

  static async create(habitData, userId = defaultUserId) {
    const payload = {
      user_id: userId,
      title: habitData.title,
      description: habitData.description || '',
      target_count: Number(habitData.target_count) || 1,
      frequency: habitData.frequency || 'daily',
      category: habitData.category || 'General',
      color: habitData.color || '#0A2540',
      is_active: habitData.is_active !== undefined ? habitData.is_active : true
    };

    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habits')
        .insert([payload])
        .select()
        .single();

      if (error) throw error;
      return {
        ...data,
        completed_today: false,
        current_count: 0
      };
    }

    const newHabit = {
      id: crypto.randomUUID(),
      ...payload,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    };
    memoryHabits.unshift(newHabit);
    return {
      ...newHabit,
      completed_today: false,
      current_count: 0
    };
  }

  static async update(id, updateData, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habits')
        .update({
          ...updateData,
          updated_at: new Date().toISOString()
        })
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const index = memoryHabits.findIndex((h) => h.id === id && h.user_id === userId);
    if (index === -1) return null;

    memoryHabits[index] = {
      ...memoryHabits[index],
      ...updateData,
      updated_at: new Date().toISOString()
    };
    return memoryHabits[index];
  }

  static async delete(id, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('habits')
        .delete()
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const index = memoryHabits.findIndex((h) => h.id === id && h.user_id === userId);
    if (index === -1) return null;
    const deleted = memoryHabits.splice(index, 1);
    return deleted[0];
  }
}

module.exports = HabitModel;
