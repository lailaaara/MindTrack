import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/focus_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/statistic_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/loading_indicator.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchProfile();
    });
  }

  ImageProvider? _getAvatarImage(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return null;
    try {
      if (avatarUrl.startsWith('data:image')) {
        final base64Part = avatarUrl.split(',').last;
        return MemoryImage(base64Decode(base64Part));
      } else if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) {
        return NetworkImage(avatarUrl);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _pickAndUploadProfilePhoto(ProfileProvider provider) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surface,
          content: Text('Memproses foto profil...', style: TextStyle(color: AppColors.accentMint)),
          duration: Duration(seconds: 1),
        ),
      );

      final bytes = await pickedFile.readAsBytes();
      final base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      final success = await provider.updateProfile(avatarUrl: base64String);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surface,
          content: Text(
            success ? 'Foto profil berhasil diperbarui! 🎉' : 'Gagal memperbarui foto profil',
            style: TextStyle(color: success ? AppColors.accentMint : AppColors.error),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surface,
          content: Text('Terjadi kesalahan: $e', style: const TextStyle(color: AppColors.error)),
        ),
      );
    }
  }

  void _showEditProfileDialog(BuildContext context, ProfileProvider provider) {
    final profile = provider.profile;
    final nameController = TextEditingController(text: profile?.name ?? '');
    final bioController = TextEditingController(text: profile?.bio ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border),
        ),
        title: Text('Ubah Profil Pengguna', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.accentCoral)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioController,
              maxLines: 2,
              style: TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Bio',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.accentCoral)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCoral),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(ctx);
              final success = await provider.updateProfile(
                name: nameController.text.trim(),
                bio: bioController.text.trim(),
              );
              messenger.showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.surface,
                  content: Text(
                    success ? 'Profil berhasil diperbarui' : 'Gagal memperbarui profil',
                    style: TextStyle(color: success ? AppColors.accentMint : AppColors.error),
                  ),
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showApiConfigDialog() {
    final urlController = TextEditingController(text: ApiConstants.baseUrl);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border),
        ),
        title: Text('Konfigurasi Server API', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gunakan alamat berikut sesuai mode koneksi:',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text('• Server Cloud (Rekomendasi): https://backend-plum-psi-36.vercel.app', style: TextStyle(fontSize: 11, color: AppColors.accentMintText)),
            const Text('• Lokal via USB (ADB Reverse): http://127.0.0.1:5000', style: TextStyle(fontSize: 11, color: AppColors.accentGolden)),
            Text('• Android Studio Emulator: http://10.0.2.2:5000', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            TextField(
              controller: urlController,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                labelText: 'Base URL API Backend',
                labelStyle: TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.accentCoral)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCoral),
            onPressed: () async {
              final newUrl = urlController.text.trim();
              if (newUrl.isNotEmpty) {
                ApiConstants.setCustomBaseUrl(newUrl);
                setState(() {});
                Navigator.pop(ctx);
                final profileProv = context.read<ProfileProvider>();
                final statProv = context.read<StatisticProvider>();
                final habitProv = context.read<HabitProvider>();
                final focusProv = context.read<FocusProvider>();
                try {
                  final res = await http.get(Uri.parse('${ApiConstants.baseUrl}/api/health')).timeout(const Duration(seconds: 5));
                  if (!mounted) return;
                  if (res.statusCode >= 200 && res.statusCode < 300) {
                    profileProv.fetchProfile();
                    statProv.fetchStatistics();
                    habitProv.fetchHabits();
                    focusProv.fetchSessions(limit: 4);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.surface,
                        content: Text('Terhubung ke: ${ApiConstants.baseUrl} (${res.statusCode})', style: const TextStyle(color: AppColors.accentMint)),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.surface,
                        content: Text('Server merespons HTTP ${res.statusCode} di ${ApiConstants.baseUrl}', style: const TextStyle(color: AppColors.error)),
                      ),
                    );
                  }
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text('Gagal terhubung ke ${ApiConstants.baseUrl}: $e', style: const TextStyle(color: AppColors.error)),
                    ),
                  );
                }
              }
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (Navigator.canPop(context))
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight.withAlpha(120),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border.withAlpha(100)),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      )
                    else
                      const SizedBox(width: 40),
                    Text(
                      'Profil Pengguna',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.settings_ethernet_rounded, color: AppColors.accentMintText, size: 22),
                      tooltip: 'Kelola Alamat IP Server',
                      onPressed: _showApiConfigDialog,
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Consumer<ProfileProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.profile == null) {
                      return const LoadingIndicator(message: 'Memuat profil...');
                    }

                    final profile = provider.profile;

                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // User Avatar Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border, width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(AppColors.isDark ? 50 : 16),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Avatar with Camera Badge
                                Stack(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: AppColors.accentCoral, width: 2.5),
                                      ),
                                      child: CircleAvatar(
                                        radius: 44,
                                        backgroundColor: AppColors.surfaceLight,
                                        backgroundImage: _getAvatarImage(profile?.avatarUrl),
                                        child: (profile?.avatarUrl == null || profile!.avatarUrl.isEmpty)
                                            ? Icon(Icons.person_rounded, size: 48, color: AppColors.textSecondary)
                                            : null,
                                      ),
                                    ),
                                    // Camera Icon Button
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(20),
                                          onTap: () => _pickAndUploadProfilePhoto(provider),
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppColors.accentCoral,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: AppColors.surface, width: 2.5),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withAlpha(90),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_rounded,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  profile?.name ?? 'Mahasiswa PPB',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              
                                if (profile?.bio != null && profile!.bio.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      profile.bio,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  icon: Icon(Icons.edit_outlined, size: 16, color: AppColors.textPrimary),
                                  label: Text('Ubah Profil', style: TextStyle(color: AppColors.textPrimary)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: AppColors.border),
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                  ),
                                  onPressed: () => _showEditProfileDialog(context, provider),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Theme Settings Card (Poin a)
                          Consumer<ThemeProvider>(
                            builder: (context, themeProvider, _) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: AppColors.border, width: 1.2),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: (themeProvider.isDarkMode ? AppColors.accentGolden : AppColors.accentCoral).withAlpha(30),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                            color: themeProvider.isDarkMode ? AppColors.accentGolden : AppColors.accentCoral,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Tema Tampilan',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              themeProvider.isDarkMode ? 'Mode Gelap (Dark Mode)' : 'Mode Terang (Light Mode)',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Switch(
                                      value: themeProvider.isDarkMode,
                                      activeThumbColor: Colors.white,
                                      activeTrackColor: AppColors.accentCoral,
                                      inactiveThumbColor: AppColors.accentCoral,
                                      inactiveTrackColor: AppColors.surfaceLight,
                                      onChanged: (val) {
                                        themeProvider.toggleTheme();
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),

                          // App Info Card (Card Koneksi Server telah dihapus sesuai arahan user)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.border, width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentCoral.withAlpha(30),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.psychology_alt_rounded, color: AppColors.accentCoral, size: 26),
                                    ),
                                    const SizedBox(width: 14),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'MindTrack',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'Versi 1.0.0',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Aplikasi pelacak konsentrasi dan pembangun kebiasaan produktif berbasis riset pola fokus Pomodoro.',
                                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                                ),
                                Divider(height: 24, color: AppColors.border),
                                Text(
                                  'Teknologi',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 8),
                                _buildTechRow('Frontend', 'Flutter, MD3, Provider, FLChart'),
                                _buildTechRow('Backend', 'Node.js, Express.js REST API'),
                                _buildTechRow('Database', 'Supabase PostgreSQL (UUID & RLS)'),
                                _buildTechRow('Pengembang', 'Saya'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTechRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
