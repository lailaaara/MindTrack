const { supabase, isConfigured, defaultUserId } = require('../config/supabaseClient');
const crypto = require('crypto');

// In-memory fallback dataset
let memorySessions = [
  {
    id: '22222222-2222-2222-2222-222222222201',
    user_id: defaultUserId,
    activity_name: 'Slicing UI Home MindTrack',
    start_time: new Date(Date.now() - 2 * 60 * 60 * 1000).toISOString(),
    end_time: new Date(Date.now() - 75 * 60 * 1000).toISOString(),
    duration_minutes: 45,
    target_duration_minutes: 45,
    concentration_level: 5,
    notes: 'Fokus sangat baik, widget selesai diimplementasikan tanpa kendala.',
    status: 'completed',
    created_at: new Date(Date.now() - 2 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - 75 * 60 * 1000).toISOString()
  },
  {
    id: '22222222-2222-2222-2222-222222222202',
    user_id: defaultUserId,
    activity_name: 'Membaca Dokumentasi Express & Supabase',
    start_time: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString(),
    end_time: new Date(Date.now() - (24 * 60 - 30) * 60 * 1000).toISOString(),
    duration_minutes: 30,
    target_duration_minutes: 30,
    concentration_level: 4,
    notes: 'Memahami konsep query Supabase JS dan pembuatan endpoint REST API.',
    status: 'completed',
    created_at: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - (24 * 60 - 30) * 60 * 1000).toISOString()
  },
  {
    id: '22222222-2222-2222-2222-222222222203',
    user_id: defaultUserId,
    activity_name: 'Studi Mandiri Algoritma & Struktur Data',
    start_time: new Date(Date.now() - 48 * 60 * 60 * 1000).toISOString(),
    end_time: new Date(Date.now() - (48 * 60 - 50) * 60 * 1000).toISOString(),
    duration_minutes: 50,
    target_duration_minutes: 60,
    concentration_level: 4,
    notes: 'Mempelajari tree traversal dan hashing.',
    status: 'completed',
    created_at: new Date(Date.now() - 48 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - (48 * 60 - 50) * 60 * 1000).toISOString()
  },
  {
    id: '22222222-2222-2222-2222-222222222204',
    user_id: defaultUserId,
    activity_name: 'Menulis Laporan Praktikum PPB',
    start_time: new Date(Date.now() - 72 * 60 * 60 * 1000).toISOString(),
    end_time: new Date(Date.now() - (72 * 60 - 25) * 60 * 1000).toISOString(),
    duration_minutes: 25,
    target_duration_minutes: 25,
    concentration_level: 3,
    notes: 'Sedikit terdistraksi notifikasi smartphone, namun sesi selesai.',
    status: 'completed',
    created_at: new Date(Date.now() - 72 * 60 * 60 * 1000).toISOString(),
    updated_at: new Date(Date.now() - (72 * 60 - 25) * 60 * 1000).toISOString()
  }
];

class FocusSessionModel {
  static async getAll(userId = defaultUserId, options = {}) {
    if (isConfigured && supabase) {
      let query = supabase
        .from('focus_sessions')
        .select('*')
        .eq('user_id', userId)
        .order('start_time', { ascending: false });

      if (options.limit) {
        query = query.limit(Number(options.limit));
      }

      const { data, error } = await query;
      if (error) throw error;
      return data;
    }

    let list = memorySessions
      .filter((s) => s.user_id === userId)
      .sort((a, b) => new Date(b.start_time) - new Date(a.start_time));
    if (options.limit) {
      list = list.slice(0, Number(options.limit));
    }
    return list;
  }

  static async getById(id, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('focus_sessions')
        .select('*')
        .eq('id', id)
        .eq('user_id', userId)
        .single();

      if (error) {
        if (error.code === 'PGRST116') return null;
        throw error;
      }
      return data;
    }

    return memorySessions.find((s) => s.id === id && s.user_id === userId) || null;
  }

  static async create(sessionData, userId = defaultUserId) {
    const payload = {
      user_id: userId,
      activity_name: sessionData.activity_name,
      start_time: sessionData.start_time || new Date().toISOString(),
      end_time: sessionData.end_time || null,
      duration_minutes: Number(sessionData.duration_minutes) || 0,
      target_duration_minutes: Number(sessionData.target_duration_minutes) || 25,
      concentration_level: Number(sessionData.concentration_level) || 3,
      notes: sessionData.notes || '',
      status: sessionData.status || 'completed'
    };

    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('focus_sessions')
        .insert([payload])
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const newSession = {
      id: crypto.randomUUID(),
      ...payload,
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString()
    };
    memorySessions.unshift(newSession);
    return newSession;
  }

  static async update(id, updateData, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('focus_sessions')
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

    const index = memorySessions.findIndex((s) => s.id === id && s.user_id === userId);
    if (index === -1) return null;

    memorySessions[index] = {
      ...memorySessions[index],
      ...updateData,
      updated_at: new Date().toISOString()
    };
    return memorySessions[index];
  }

  static async delete(id, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('focus_sessions')
        .delete()
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    const index = memorySessions.findIndex((s) => s.id === id && s.user_id === userId);
    if (index === -1) return null;
    const deleted = memorySessions.splice(index, 1);
    return deleted[0];
  }
}

module.exports = FocusSessionModel;
