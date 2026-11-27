const { supabase, isConfigured, defaultUserId } = require('../config/supabaseClient');

let memoryUser = {
  id: defaultUserId,
  name: 'Mahasiswa PPB',
  email: 'mahasiswa@mindtrack.app',
  avatar_url: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80',
  bio: 'Pelajar fokus & pembelajar aktif yang sedang membangun kebiasaan produktif.',
  created_at: new Date().toISOString(),
  updated_at: new Date().toISOString()
};

class UserModel {
  static async getProfile(userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('users')
        .select('*')
        .eq('id', userId)
        .single();

      if (error) {
        if (error.code === 'PGRST116') {
          const { data: newUser, error: insertError } = await supabase
            .from('users')
            .insert([{ id: userId, ...memoryUser }])
            .select()
            .single();
          if (insertError) throw insertError;
          return newUser;
        }
        throw error;
      }
      return data;
    }

    return memoryUser;
  }

  static async updateProfile(updateData, userId = defaultUserId) {
    if (isConfigured && supabase) {
      const { data, error } = await supabase
        .from('users')
        .update({
          ...updateData,
          updated_at: new Date().toISOString()
        })
        .eq('id', userId)
        .select()
        .single();

      if (error) throw error;
      return data;
    }

    memoryUser = {
      ...memoryUser,
      ...updateData,
      updated_at: new Date().toISOString()
    };
    return memoryUser;
  }
}

module.exports = UserModel;
