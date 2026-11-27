const HabitLogModel = require('../models/habitLogModel');
const HabitModel = require('../models/habitModel');
const { defaultUserId } = require('../config/supabaseClient');

class HabitLogController {
  // GET /api/habit-logs
  static async getAll(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const { habit_id, log_date } = req.query;
      const logs = await HabitLogModel.getAll(userId, { habit_id, log_date });

      return res.status(200).json({
        success: true,
        message: 'Berhasil mengambil daftar riwayat kebiasaan',
        data: logs
      });
    } catch (error) {
      console.error('Error getAll habit logs:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil data riwayat kebiasaan',
        error: error.message
      });
    }
  }

  // POST /api/habit-logs (Toggle / Record Log)
  static async create(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const { habit_id, log_date, completed_count, notes, toggle } = req.body;

      if (!habit_id) {
        return res.status(400).json({
          success: false,
          message: 'habit_id wajib diisi'
        });
      }

      const habit = await HabitModel.getById(habit_id, userId);
      if (!habit) {
        return res.status(404).json({
          success: false,
          message: `Kebiasaan dengan ID ${habit_id} tidak ditemukan`
        });
      }

      const targetDate = log_date || new Date().toISOString().split('T')[0];

      // Jika toggle=true dan kebiasaan hari ini sudah dicentang, kita batalkan (uncheck)
      if (toggle) {
        const existingLogs = await HabitLogModel.getAll(userId, { habit_id, log_date: targetDate });
        if (existingLogs.length > 0) {
          await HabitLogModel.deleteByHabitAndDate(habit_id, targetDate, userId);
          return res.status(200).json({
            success: true,
            message: 'Status kebiasaan berhasil dibatalkan',
            data: { habit_id, completed_today: false, current_count: 0 }
          });
        }
      }

      const count = completed_count !== undefined ? Number(completed_count) : (habit.target_count || 1);
      const log = await HabitLogModel.createOrUpsert(
        {
          habit_id,
          log_date: targetDate,
          completed_count: count,
          notes: notes || ''
        },
        userId
      );

      return res.status(201).json({
        success: true,
        message: 'Riwayat kebiasaan berhasil disimpan',
        data: {
          ...log,
          completed_today: true,
          current_count: count
        }
      });
    } catch (error) {
      console.error('Error create habit log:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mencatat penyelesaian kebiasaan',
        error: error.message
      });
    }
  }

  // PUT /api/habit-logs/:id
  static async update(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;
      const { completed_count, notes } = req.body;

      const updateData = {};
      if (completed_count !== undefined) updateData.completed_count = Number(completed_count);
      if (notes !== undefined) updateData.notes = notes;

      const updated = await HabitLogModel.update(id, updateData, userId);
      if (!updated) {
        return res.status(404).json({
          success: false,
          message: `Riwayat kebiasaan dengan ID ${id} tidak ditemukan`
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Riwayat kebiasaan berhasil diperbarui',
        data: updated
      });
    } catch (error) {
      console.error('Error update habit log:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal memperbarui riwayat kebiasaan',
        error: error.message
      });
    }
  }

  // DELETE /api/habit-logs/:id
  static async delete(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const deleted = await HabitLogModel.delete(id, userId);
      if (!deleted) {
        return res.status(404).json({
          success: false,
          message: `Riwayat kebiasaan dengan ID ${id} tidak ditemukan`
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Riwayat kebiasaan berhasil dihapus'
      });
    } catch (error) {
      console.error('Error delete habit log:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal menghapus riwayat kebiasaan',
        error: error.message
      });
    }
  }
}

module.exports = HabitLogController;
