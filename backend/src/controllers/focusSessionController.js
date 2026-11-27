const FocusSessionModel = require('../models/focusSessionModel');
const { defaultUserId } = require('../config/supabaseClient');

class FocusSessionController {
  // GET /api/sessions
  static async getAll(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const { limit } = req.query;
      const sessions = await FocusSessionModel.getAll(userId, { limit });

      return res.status(200).json({
        success: true,
        message: 'Berhasil mengambil daftar sesi fokus',
        data: sessions
      });
    } catch (error) {
      console.error('Error getAll focus sessions:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil data sesi fokus',
        error: error.message
      });
    }
  }

  // GET /api/sessions/:id
  static async getById(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const session = await FocusSessionModel.getById(id, userId);
      if (!session) {
        return res.status(404).json({
          success: false,
          message: `Sesi fokus dengan ID ${id} tidak ditemukan`
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Detail sesi fokus berhasil ditemukan',
        data: session
      });
    } catch (error) {
      console.error('Error getById focus session:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil detail sesi fokus',
        error: error.message
      });
    }
  }

  // POST /api/sessions
  static async create(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const {
        activity_name,
        start_time,
        end_time,
        duration_minutes,
        target_duration_minutes,
        concentration_level,
        notes,
        status
      } = req.body;

      if (!activity_name || activity_name.trim() === '') {
        return res.status(400).json({
          success: false,
          message: 'Nama aktivitas wajib diisi'
        });
      }

      if (duration_minutes === undefined || duration_minutes === null || isNaN(duration_minutes) || duration_minutes < 0) {
        return res.status(400).json({
          success: false,
          message: 'Durasi fokus harus berupa angka positif'
        });
      }

      const rating = Number(concentration_level);
      if (concentration_level !== undefined && (isNaN(rating) || rating < 1 || rating > 5)) {
        return res.status(400).json({
          success: false,
          message: 'Tingkat konsentrasi harus bernilai antara 1 hingga 5'
        });
      }

      const newSession = await FocusSessionModel.create(
        {
          activity_name: activity_name.trim(),
          start_time,
          end_time,
          duration_minutes: Number(duration_minutes),
          target_duration_minutes: Number(target_duration_minutes) || 25,
          concentration_level: rating || 3,
          notes: notes ? notes.trim() : '',
          status: status || 'completed'
        },
        userId
      );

      return res.status(201).json({
        success: true,
        message: 'Sesi fokus berhasil disimpan',
        data: newSession
      });
    } catch (error) {
      console.error('Error create focus session:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal menyimpan sesi fokus',
        error: error.message
      });
    }
  }

  // PUT /api/sessions/:id
  static async update(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const existing = await FocusSessionModel.getById(id, userId);
      if (!existing) {
        return res.status(404).json({
          success: false,
          message: `Sesi fokus dengan ID ${id} tidak ditemukan`
        });
      }

      const {
        activity_name,
        duration_minutes,
        concentration_level,
        notes,
        status
      } = req.body;

      const updateData = {};
      if (activity_name !== undefined) updateData.activity_name = activity_name.trim();
      if (duration_minutes !== undefined) updateData.duration_minutes = Number(duration_minutes);
      if (concentration_level !== undefined) updateData.concentration_level = Number(concentration_level);
      if (notes !== undefined) updateData.notes = notes.trim();
      if (status !== undefined) updateData.status = status;

      const updated = await FocusSessionModel.update(id, updateData, userId);

      return res.status(200).json({
        success: true,
        message: 'Sesi fokus berhasil diperbarui',
        data: updated
      });
    } catch (error) {
      console.error('Error update focus session:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal memperbarui sesi fokus',
        error: error.message
      });
    }
  }

  // DELETE /api/sessions/:id
  static async delete(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const existing = await FocusSessionModel.getById(id, userId);
      if (!existing) {
        return res.status(404).json({
          success: false,
          message: `Sesi fokus dengan ID ${id} tidak ditemukan`
        });
      }

      await FocusSessionModel.delete(id, userId);

      return res.status(200).json({
        success: true,
        message: 'Sesi fokus berhasil dihapus'
      });
    } catch (error) {
      console.error('Error delete focus session:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal menghapus sesi fokus',
        error: error.message
      });
    }
  }
}

module.exports = FocusSessionController;
