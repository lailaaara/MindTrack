import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/focus_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/statistic_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/curved_arc_timer.dart';
import '../focus/focus_timer_page.dart';
import '../focus/focus_sessions_page.dart';
import '../statistics/statistics_page.dart';

class HomePage extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const HomePage({super.key, this.onNavigateTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboardData();
    });
  }

  Future<void> _loadDashboardData() async {
    await Future.wait([
      context.read<ProfileProvider>().fetchProfile(),
      context.read<StatisticProvider>().fetchStatistics(),
      context.read<FocusProvider>().fetchSessions(limit: 4),
      context.read<HabitProvider>().fetchHabits(),
    ]);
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

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final profileProvider = context.watch<ProfileProvider>();
    final focusProvider = context.watch<FocusProvider>();
    final habitProvider = context.watch<HabitProvider>();

    final user = profileProvider.profile;
    final isRunning = focusProvider.timerState == TimerState.running;
    final isInitial = focusProvider.timerState == TimerState.initial;

    final displayTime = isInitial
        ? DateFormatter.formatSecondsToMinutesSeconds(focusProvider.targetMinutes * 60)
        : DateFormatter.formatSecondsToMinutesSeconds(focusProvider.remainingSeconds);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppGradientBackground(
        child: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accentCoral,
          backgroundColor: AppColors.surface,
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Header: User Greeting & Quick Metric
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Avatar with Luminous Double Ring
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.accentMint, AppColors.border],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentMint.withAlpha(45),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.surfaceVariant,
                            backgroundImage: _getAvatarImage(user?.avatarUrl),
                            child: _getAvatarImage(user?.avatarUrl) == null
                                ? const Icon(Icons.person, color: AppColors.accentMint, size: 24)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${user?.name ?? 'Mahasiswa'}!',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Mari mulai sesi fokus Anda',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 2. Riwayat Sesi Shortcut Card (Modern Accent Strip)
                CustomCard(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const FocusSessionsPage()),
                    ).then((_) => _loadDashboardData());
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  backgroundColor: AppColors.surface,
                  child: Row(
                    children: [
                      // Vertical Mint Accent Bar
                      Container(
                        width: 4,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.accentMint,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentMint.withAlpha(120),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Riwayat Sesi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Lihat daftar dan evaluasi sesi fokus Anda',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.isDark ? const Color(0xFF1A332A) : const Color(0xFFE0F2EC),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.accentMintText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 3. Focus Progress HERO Card (Command Center Instrument)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: AppColors.isDark
                          ? (isRunning
                              ? const [Color(0xFF1A382E), Color(0xFF12261F), Color(0xFF0D1C17)]
                              : const [Color(0xFF152C23), Color(0xFF10221B), Color(0xFF0C1814)])
                          : (isRunning
                              ? const [Color(0xFFFFFFFF), Color(0xFFECFDF5), Color(0xFFE2F7EE)]
                              : const [Color(0xFFFFFFFF), Color(0xFFF4F9F7), Color(0xFFEAF3EE)]),
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isRunning
                          ? AppColors.accentMintText.withAlpha(140)
                          : AppColors.border,
                      width: isRunning ? 1.8 : 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isRunning ? AppColors.accentMintText : Colors.black)
                            .withAlpha(isRunning ? (AppColors.isDark ? 35 : 22) : (AppColors.isDark ? 65 : 18)),
                        blurRadius: isRunning ? 26 : 14,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header Card: Title, Activity Name & Setting Gear
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'PROGRES FOKUS',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                        color: AppColors.accentMintText,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '(${focusProvider.targetMinutes} mnt)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.accentMintText.withAlpha(200),
                                      ),
                                    ),
                                    if (isRunning) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentMintText.withAlpha(25),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.accentMintText.withAlpha(90)),
                                        ),
                                        child: Text(
                                          'LIVE',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.accentMintText,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  focusProvider.currentActivityName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight.withAlpha(160),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(40),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: Icon(Icons.settings_rounded, color: AppColors.textSecondary, size: 20),
                              tooltip: 'Pengaturan Timer Fokus',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const FocusTimerPage()),
                                ).then((_) => _loadDashboardData());
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Curved Arc Speedometer Instrument Gauge (Countdown Full Arc, Animated)
                      CurvedArcTimer(
                        progress: isInitial ? 1.0 : focusProvider.countdownProgress,
                        timeString: displayTime.replaceAll(':', '.'),
                        size: 245,
                        isRunning: isRunning,
                      ),
                      const SizedBox(height: 20),

                      // Floating Tactical Control Bar (Reset, Play/Pause, Selesai)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.isDark ? const Color(0xFF0F241C) : AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: AppColors.isDark ? const Color(0xFF1E4234) : AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(AppColors.isDark ? 80 : 18),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Reset Button
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: isInitial ? null : focusProvider.resetTimer,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.refresh_rounded,
                                    color: isInitial ? AppColors.textMuted : AppColors.textSecondary,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Main Play / Pause Hero Button
                            GestureDetector(
                              onTap: () {
                                if (isRunning) {
                                  focusProvider.pauseTimer();
                                } else {
                                  focusProvider.startTimer();
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isRunning
                                        ? const [Color(0xFFFF7A45), Color(0xFFE5531D)]
                                        : (AppColors.isDark
                                            ? const [Color(0xFF23614F), Color(0xFF154437)]
                                            : const [Color(0xFFE0F2EC), Color(0xFFCDE9DF)]),
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: isRunning
                                        ? const Color(0xFFFF9A70)
                                        : AppColors.accentMintText.withAlpha(120),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isRunning ? AppColors.accentCoral : AppColors.accentMintText)
                                          .withAlpha(isRunning ? 130 : 45),
                                      blurRadius: isRunning ? 16 : 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                      color: isRunning ? Colors.white : AppColors.accentMintText,
                                      size: 26,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isRunning ? 'JEDA' : 'MULAI',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.8,
                                        color: isRunning ? Colors.white : AppColors.accentMintText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Selesai / Simpan Button
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: isInitial
                                    ? null
                                    : () {
                                        focusProvider.stopAndCompleteTimer();
                                      },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.skip_next_rounded,
                                    color: isInitial ? AppColors.textMuted : AppColors.accentCoral,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Shortcut Banner: Evaluasi Produktivitas (Modern Accent Strip)
                CustomCard(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const StatisticsPage()),
                    );
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  backgroundColor: AppColors.surface,
                  child: Row(
                    children: [
                      // Vertical Coral Accent Bar
                      Container(
                        width: 4,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.accentCoral,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentCoral.withAlpha(120),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Evaluasi Produktivitas',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${habitProvider.completedTodayCount} dari ${habitProvider.totalHabits} kebiasaan tercapai hari ini',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.isDark ? const Color(0xFF2E1C15) : const Color(0xFFFFEFE8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.accentCoral),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}
