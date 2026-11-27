import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/focus_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/concentration_badge.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_indicator.dart';
import 'focus_session_detail_page.dart';
import 'focus_timer_page.dart';

class FocusSessionsPage extends StatefulWidget {
  const FocusSessionsPage({super.key});

  @override
  State<FocusSessionsPage> createState() => _FocusSessionsPageState();
}

class _FocusSessionsPageState extends State<FocusSessionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FocusProvider>().fetchSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.accentCoral,
        foregroundColor: Colors.white,
        elevation: 6,
        icon: const Icon(Icons.play_arrow_rounded, size: 24),
        label: const Text('Mulai Fokus', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () {
          final provider = context.read<FocusProvider>();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FocusTimerPage()),
          ).then((_) => provider.fetchSessions());
        },
      ),
      body: AppGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Dark Top Header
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
                          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      )
                    else
                      const SizedBox(width: 40),
                    const Text(
                      'Riwayat Sesi Fokus',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 22),
                      tooltip: 'Segarkan',
                      onPressed: () => context.read<FocusProvider>().fetchSessions(),
                    ),
                  ],
                ),
              ),

              // Sessions Content
              Expanded(
                child: Consumer<FocusProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.sessions.isEmpty) {
                      return const LoadingIndicator(message: 'Memuat riwayat sesi fokus...');
                    }

                    if (provider.errorMessage != null && provider.sessions.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.error),
                                const SizedBox(height: 16),
                                const Text(
                                  'Gagal Memuat Sesi',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  provider.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  onPressed: () => provider.fetchSessions(),
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('Coba Lagi'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accentCoral,
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    if (provider.sessions.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.timer_off_outlined,
                        title: 'Belum Ada Sesi Fokus',
                        message: 'Mulai sesi konsentrasi pertama Anda untuk mencatat dan memantau pola produktivitas.',
                        actionLabel: 'Mulai Sesi Fokus',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const FocusTimerPage()),
                          ).then((_) => provider.fetchSessions());
                        },
                      );
                    }

                    return RefreshIndicator(
                      color: AppColors.accentCoral,
                      backgroundColor: AppColors.surface,
                      onRefresh: () => provider.fetchSessions(),
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                        itemCount: provider.sessions.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final session = provider.sessions[index];
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(22),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FocusSessionDetailPage(
                                      sessionId: session.id,
                                      initialSession: session,
                                    ),
                                  ),
                                ).then((_) => provider.fetchSessions());
                              },
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: AppColors.border, width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(45),
                                      blurRadius: 8,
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
                                        Expanded(
                                          child: Text(
                                            session.activityName,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ConcentrationBadge(level: session.concentrationLevel, showLabel: true),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
                                        const SizedBox(width: 6),
                                        Text(
                                          DateFormatter.formatDateTime(session.startTime),
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.accentCoral.withAlpha(25),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: AppColors.accentCoral.withAlpha(80)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.access_time_rounded, size: 13, color: AppColors.accentCoral),
                                              const SizedBox(width: 4),
                                              Text(
                                                DateFormatter.formatMinutes(session.durationMinutes),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.accentCoral,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (session.notes.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceLight,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          session.notes,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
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
