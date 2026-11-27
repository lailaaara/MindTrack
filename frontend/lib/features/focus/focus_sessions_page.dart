import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/focus_session.dart';
import '../../providers/focus_provider.dart';
import '../../providers/habit_provider.dart';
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
      context.read<HabitProvider>().fetchHabits();
    });
  }

  String _toDateKey(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  // Mengelompokkan sesi fokus berdasarkan tanggal (YYYY-MM-DD)
  Map<String, List<FocusSession>> _groupSessionsByDate(List<FocusSession> sessions) {
    final Map<String, List<FocusSession>> grouped = {};
    for (final session in sessions) {
      final dateKey = _toDateKey(session.startTime);
      grouped.putIfAbsent(dateKey, () => []).add(session);
    }
    return grouped;
  }

  String _formatDateHeader(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
      final isYesterday =
          dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day;

      final fullDate = DateFormatter.formatFullDate(dt);
      if (isToday) return 'Hari Ini • ${DateFormatter.formatShortDate(dt)}';
      if (isYesterday) return 'Kemarin • ${DateFormatter.formatShortDate(dt)}';
      return fullDate;
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final habitProvider = context.watch<HabitProvider>();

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
              // Top Header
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
                      'Riwayat Sesi Fokus',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh_rounded, color: AppColors.textSecondary, size: 22),
                      tooltip: 'Segarkan',
                      onPressed: () {
                        context.read<FocusProvider>().fetchSessions();
                        context.read<HabitProvider>().fetchHabits();
                      },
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
                                Text(
                                  'Gagal Memuat Sesi',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  provider.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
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

                    final groupedSessions = _groupSessionsByDate(provider.sessions);
                    final sortedDates = groupedSessions.keys.toList()
                      ..sort((a, b) => b.compareTo(a)); // Urutkan tanggal terbaru paling atas

                    return RefreshIndicator(
                      color: AppColors.accentCoral,
                      backgroundColor: AppColors.surface,
                      onRefresh: () async {
                        await Future.wait([
                          provider.fetchSessions(),
                          context.read<HabitProvider>().fetchHabits(),
                        ]);
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        itemCount: sortedDates.length,
                        itemBuilder: (context, dateIndex) {
                          final dateKey = sortedDates[dateIndex];
                          final daySessions = groupedSessions[dateKey]!;

                          // Hitung habit selesai pada tanggal ini (Poin b)
                          final habits = habitProvider.habits;
                          final totalHabits = habits.length;
                          final isTodayGroup = dateKey == _toDateKey(DateTime.now());
                          final completedOnDate = habits.where((h) {
                            final matchedLog = h.habitLogs.any((log) => log.logDate.startsWith(dateKey));
                            return matchedLog || (isTodayGroup && h.completedToday);
                          }).length;

                          final dayHeaderTitle = _formatDateHeader(dateKey);
                          final taskKeterangan = totalHabits > 0
                              ? '$completedOnDate/$totalHabits task selesai'
                              : '${daySessions.length} sesi fokus';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Grouping per Tanggal (Poin b)
                              Container(
                                margin: EdgeInsets.only(top: dateIndex == 0 ? 4 : 16, bottom: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.accentMint),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              dayHeaderTitle,
                                              style: TextStyle(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentEmerald.withAlpha(35),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        taskKeterangan,
                                        style: const TextStyle(
                                          color: AppColors.accentEmerald,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Sesi-sesi pada hari tersebut
                              ...daySessions.map((session) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Material(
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
                                              color: Colors.black.withAlpha(AppColors.isDark ? 45 : 15),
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
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.textPrimary,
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
                                                Icon(Icons.access_time_rounded, size: 14, color: AppColors.textSecondary),
                                                const SizedBox(width: 6),
                                                Text(
                                                  DateFormatter.formatTime(session.startTime),
                                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                                                      const Icon(Icons.timer_outlined, size: 13, color: AppColors.accentCoral),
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
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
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
