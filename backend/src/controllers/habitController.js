const HabitModel = require('../models/habitModel');
const { defaultUserId } = require('../config/supabaseClient');

class HabitController {
  // GET /api/habits
  static async getAll(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const habits = await HabitModel.getAll(userId);

      return res.status(200).json({
        success: true,
        message: 'Berhasil mengambil daftar kebiasaan',
        data: habits
      });
    } catch (error) {
      console.error('Error getAll habits:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil data kebiasaan',
        error: error.message
      });
    }
  }

  // GET /api/habits/:id
  static async getById(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const habit = await HabitModel.getById(id, userId);
      if (!habit) {
        return res.status(404).json({
          success: false,
          message: `Kebiasaan dengan ID ${id} tidak ditemukan`
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Detail kebiasaan berhasil ditemukan',
        data: habit
      });
    } catch (error) {
      console.error('Error getById habit:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil detail kebiasaan',
        error: error.message
      });
    }
  }

  // POST /api/habits
  static async create(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const { title, description, target_count, frequency, category, color } = req.body;

      if (!title || title.trim() === '') {
        return res.status(400).json({
          success: false,
          message: 'Judul kebiasaan wajib diisi'
        });
      }

      const newHabit = await HabitModel.create(
        {
          title: title.trim(),
          description: description ? description.trim() : '',
          target_count: Number(target_count) || 1,
          frequency: frequency || 'daily',
          category: category || 'General',
          color: color || '#0A2540'
        },
        userId
      );

      return res.status(201).json({
        success: true,
        message: 'Kebiasaan berhasil ditambahkan',
        data: newHabit
      });
    } catch (error) {
      console.error('Error create habit:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal menambahkan kebiasaan',
        error: error.message
      });
    }
  }

  // PUT /api/habits/:id
  static async update(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const existing = await HabitModel.getById(id, userId);
      if (!existing) {
        return res.status(404).json({
          success: false,
          message: `Kebiasaan dengan ID ${id} tidak ditemukan`
        });
      }

      const { title, description, target_count, frequency, category, color, is_active } = req.body;
      const updateData = {};

      if (title !== undefined) updateData.title = title.trim();
      if (description !== undefined) updateData.description = description.trim();
      if (target_count !== undefined) updateData.target_count = Number(target_count);
      if (frequency !== undefined) updateData.frequency = frequency;
      if (category !== undefined) updateData.category = category;
      if (color !== undefined) updateData.color = color;
      if (is_active !== undefined) updateData.is_active = Boolean(is_active);

      const updated = await HabitModel.update(id, updateData, userId);

      return res.status(200).json({
        success: true,
        message: 'Kebiasaan berhasil diperbarui',
        data: updated
      });
    } catch (error) {
      console.error('Error update habit:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal memperbarui kebiasaan',
        error: error.message
      });
    }
  }

  // DELETE /api/habits/:id
  static async delete(req, res) {
    try {
      const { id } = req.params;
      const userId = req.headers['x-user-id'] || defaultUserId;

      const existing = await HabitModel.getById(id, userId);
      if (!existing) {
        return res.status(404).json({
          success: false,
          message: `Kebiasaan dengan ID ${id} tidak ditemukan`
        });
      }

      await HabitModel.delete(id, userId);

      return res.status(200).json({
        success: true,
        message: 'Kebiasaan berhasil dihapus'
      });
    } catch (error) {
      console.error('Error delete habit:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal menghapus kebiasaan',
        error: error.message
      });
    }
  }
}

module.exports = HabitController;

