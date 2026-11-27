import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/loading_indicator.dart';
import 'habit_form_page.dart';

class HabitDetailPage extends StatefulWidget {
  final String habitId;

  const HabitDetailPage({super.key, required this.habitId});

  @override
  State<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends State<HabitDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().fetchHabitById(widget.habitId);
    });
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border),
        ),
        title: Text('Hapus Kebiasaan?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          'Apakah Anda yakin ingin menghapus kebiasaan ini beserta seluruh riwayatnya?',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<HabitProvider>().deleteHabit(widget.habitId);
              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text('Kebiasaan berhasil dihapus', style: TextStyle(color: AppColors.accentMint)),
                    ),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text('Gagal menghapus kebiasaan', style: TextStyle(color: AppColors.error)),
                    ),
                  );
                }
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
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
                    ),
                    Text(
                      'Detail Kebiasaan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight.withAlpha(120),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border.withAlpha(100)),
                          ),
                          child: IconButton(
                            icon: Icon(Icons.edit_outlined, color: AppColors.textPrimary, size: 19),
                            tooltip: 'Ubah Kebiasaan',
                            onPressed: () {
                              final habit = context.read<HabitProvider>().selectedHabit;
                              if (habit != null) {
                                final provider = context.read<HabitProvider>();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => HabitFormPage(habitToEdit: habit),
                                  ),
                                ).then((_) => provider.fetchHabitById(widget.habitId));
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(30),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.error.withAlpha(80)),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 19),
                            tooltip: 'Hapus',
                            onPressed: _confirmDelete,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Body
              Expanded(
                child: Consumer<HabitProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.selectedHabit == null) {
                      return const LoadingIndicator(message: 'Memuat detail kebiasaan...');
                    }

                    final habit = provider.selectedHabit;
                    if (habit == null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Kebiasaan tidak ditemukan atau telah dihapus.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCoral),
                              child: const Text('Kembali'),
                            ),
                          ],
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hero Card
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border, width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(50),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: habit.color.withAlpha(30),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: habit.color.withAlpha(90)),
                                      ),
                                      child: Text(
                                        habit.category,
                                        style: TextStyle(
                                          color: habit.color,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: habit.completedToday
                                            ? AppColors.accentEmerald.withAlpha(30)
                                            : AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: habit.completedToday ? AppColors.accentEmerald : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        habit.completedToday ? 'Selesai Hari Ini' : 'Belum Selesai',
                                        style: TextStyle(
                                          color: habit.completedToday ? AppColors.accentEmerald : AppColors.textSecondary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  habit.title,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                if (habit.description.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    habit.description,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.flag_rounded, color: AppColors.accentGolden, size: 18),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Target: ${habit.targetCount}x per ${habit.frequency == 'daily' ? 'hari' : 'minggu'}',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Quick Action Checklist Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: habit.completedToday ? AppColors.surfaceVariant : AppColors.accentCoral,
                                foregroundColor: habit.completedToday ? AppColors.textPrimary : Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              icon: Icon(
                                habit.completedToday ? Icons.undo_rounded : Icons.check_circle_rounded,
                                size: 22,
                              ),
                              label: Text(
                                habit.completedToday
                                    ? 'Batalkan Penyelesaian Hari Ini'
                                    : 'Tandai Kebiasaan Selesai Hari Ini',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              onPressed: () {
                                provider.toggleHabitCompletion(habit.id);
                              },
                            ),
                          ),
                          const SizedBox(height: 24),

                          // History Logs
                          Text(
                            'Riwayat Penyelesaian',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (habit.habitLogs.isEmpty) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.history_toggle_off_rounded, size: 40, color: AppColors.textMuted),
                                  SizedBox(height: 8),
                                  Text(
                                    'Belum ada riwayat penyelesaian untuk kebiasaan ini.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            ...habit.habitLogs.map(
                              (log) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald, size: 20),
                                    const SizedBox(width: 12),
                                    Text(
                                      log.logDate,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${log.completedCount}x selesai',
                                      style: TextStyle(
                                        color: AppColors.accentMintText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
}
