import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/focus_session.dart';
import '../../providers/focus_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/concentration_badge.dart';
import '../../widgets/loading_indicator.dart';

class FocusSessionDetailPage extends StatefulWidget {
  final String sessionId;
  final FocusSession? initialSession;

  const FocusSessionDetailPage({
    super.key,
    required this.sessionId,
    this.initialSession,
  });

  @override
  State<FocusSessionDetailPage> createState() => _FocusSessionDetailPageState();
}

class _FocusSessionDetailPageState extends State<FocusSessionDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FocusProvider>().fetchSessionById(widget.sessionId);
    });
  }

  @override
  void dispose() {
    context.read<FocusProvider>().clearSelectedSession();
    super.dispose();
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text('Hapus Sesi Fokus?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text(
          'Apakah Anda yakin ingin menghapus data sesi fokus ini? Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<FocusProvider>().deleteSession(widget.sessionId);
              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text('Sesi fokus berhasil dihapus', style: TextStyle(color: AppColors.accentMint)),
                    ),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text('Gagal menghapus sesi fokus', style: TextStyle(color: AppColors.error)),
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
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Text(
                      'Detail Sesi Fokus',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.error.withAlpha(30),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.error.withAlpha(80)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                        tooltip: 'Hapus Sesi',
                        onPressed: _confirmDelete,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Consumer<FocusProvider>(
                  builder: (context, provider, child) {
                    final session = provider.selectedSession ?? widget.initialSession;
                    if (provider.isLoading && session == null) {
                      return const LoadingIndicator(message: 'Memuat detail sesi fokus...');
                    }

                    if (session == null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Sesi fokus tidak ditemukan atau telah dihapus.',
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
                                        color: AppColors.accentMint.withAlpha(30),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppColors.accentMint.withAlpha(80)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.check_circle_outline, color: AppColors.accentMint, size: 14),
                                          const SizedBox(width: 6),
                                          Text(
                                            session.statusLabel,
                                            style: const TextStyle(
                                              color: AppColors.accentMint,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      DateFormatter.formatShortDate(session.startTime),
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  session.activityName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.timer_outlined, color: AppColors.accentCoral, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Durasi: ${DateFormatter.formatMinutes(session.durationMinutes)}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (session.targetDurationMinutes > 0) ...[
                                        const Spacer(),
                                        Text(
                                          'Target: ${session.targetDurationMinutes} mnt',
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Concentration Info
                          const Text(
                            'Informasi Konsentrasi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.border, width: 1.2),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Tingkat Konsentrasi',
                                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                    ),
                                    ConcentrationBadge(level: session.concentrationLevel),
                                  ],
                                ),
                                const Divider(height: 24, color: AppColors.border),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Waktu Mulai',
                                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                    ),
                                    Text(
                                      DateFormatter.formatDateTime(session.startTime),
                                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                                    ),
                                  ],
                                ),
                                if (session.endTime != null) ...[
                                  const Divider(height: 24, color: AppColors.border),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Waktu Selesai',
                                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                      ),
                                      Text(
                                        DateFormatter.formatDateTime(session.endTime!),
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Notes
                          const Text(
                            'Catatan Sesi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.border, width: 1.2),
                            ),
                            child: session.notes.isNotEmpty
                                ? Text(
                                    session.notes,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Tidak ada catatan tambahan untuk sesi ini.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.textMuted,
                                    ),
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
}
