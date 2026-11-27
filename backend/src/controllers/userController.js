const UserModel = require('../models/userModel');
const { defaultUserId } = require('../config/supabaseClient');

class UserController {
  // GET /api/profile
  static async getProfile(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const user = await UserModel.getProfile(userId);

      return res.status(200).json({
        success: true,
        message: 'Profil pengguna berhasil ditemukan',
        data: user
      });
    } catch (error) {
      console.error('Error getProfile:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal mengambil profil pengguna',
        error: error.message
      });
    }
  }

  // PUT /api/profile
  static async updateProfile(req, res) {
    try {
      const userId = req.headers['x-user-id'] || defaultUserId;
      const { name, bio, avatar_url } = req.body;

      const updateData = {};
      if (name !== undefined) updateData.name = name.trim();
      if (bio !== undefined) updateData.bio = bio.trim();
      if (avatar_url !== undefined) updateData.avatar_url = avatar_url.trim();

      const updated = await UserModel.updateProfile(updateData, userId);

      return res.status(200).json({
        success: true,
        message: 'Profil berhasil diperbarui',
        data: updated
      });
    } catch (error) {
      console.error('Error updateProfile:', error);
      return res.status(500).json({
        success: false,
        message: 'Gagal memperbarui profil pengguna',
        error: error.message
      });
    }
  }
}

module.exports = UserController;

