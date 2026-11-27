import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'features/home/home_page.dart';
import 'features/habits/habits_page.dart';
import 'features/habits/habit_form_page.dart';
import 'features/profile/profile_page.dart';
import 'features/statistics/statistics_page.dart';
import 'providers/focus_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/statistic_provider.dart';
import 'core/utils/date_formatter.dart';

class MainNavScaffold extends StatefulWidget {
  const MainNavScaffold({super.key});

  @override
  State<MainNavScaffold> createState() => _MainNavScaffoldState();
}

class _MainNavScaffoldState extends State<MainNavScaffold> with WidgetsBindingObserver {
  int _currentIndex = 0;
  bool _isDialogShowing = false;
  bool _hasRecordedBackgroundDistraction = false;
  FocusProvider? _focusProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusProvider = context.read<FocusProvider>();
        _focusProvider?.addListener(_onFocusProviderChanged);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusProvider?.removeListener(_onFocusProviderChanged);
    super.dispose();
  }

  void _onFocusProviderChanged() {
    final focusProvider = context.read<FocusProvider>();
    if (focusProvider.shouldShowFinishDialog && !_isDialogShowing && mounted) {
      focusProvider.markFinishDialogShown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isDialogShowing) {
          _showFinishSessionDialog(context, focusProvider);
        }
      });
    }
  }

  void _showFinishSessionDialog(BuildContext context, FocusProvider provider) {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    int rating = 4;
    final notesController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: AppColors.border, width: 1.2),
          ),
          title: Text(
            'Sesi Selesai! 🎉',
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktivitas: ${provider.currentActivityName}',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Durasi tercatat: ${DateFormatter.formatMinutes((provider.elapsedSeconds / 60).ceil())}',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                if (provider.distractionCount > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGolden.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accentGolden.withAlpha(80)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.phonelink_erase_rounded, size: 14, color: AppColors.accentGolden),
                        const SizedBox(width: 6),
                        Text(
                          '${provider.distractionCount}x keluar aplikasi selama sesi',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accentGolden),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Tingkat konsentrasi Anda:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starValue = index + 1;
                    return IconButton(
                      icon: Icon(
                        starValue <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                        color: starValue <= rating ? AppColors.accentGolden : AppColors.textMuted,
                        size: 32,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          rating = starValue;
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Text(
                  'Catatan sesi:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Sangat fokus menyelesaikan tugas praktikum...',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                provider.resetTimer();
                Navigator.pop(ctx);
                _isDialogShowing = false;
              },
              child: Text('Abaikan', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCoral),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final statProvider = context.read<StatisticProvider>();
                Navigator.pop(ctx);
                _isDialogShowing = false;

                final saved = await provider.saveCurrentSession(
                  concentrationLevel: rating,
                  notes: notesController.text,
                );
                if (saved != null) {
                  messenger.showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text(
                        'Sesi fokus berhasil disimpan ke database! 🎉',
                        style: TextStyle(color: AppColors.accentMint),
                      ),
                    ),
                  );
                  statProvider.fetchStatistics();
                }
              },
              child: const Text('Simpan Sesi'),
            ),
          ],
        ),
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final focusProvider = context.read<FocusProvider>();

    if (state == AppLifecycleState.paused) {
      // Catat tepat 1x per sesi keluar ke background (abaikan 'inactive' yang terpicu saat keluar maupun masuk).
      if (focusProvider.isRunning && !_hasRecordedBackgroundDistraction) {
        _hasRecordedBackgroundDistraction = true;
        focusProvider.recordDistraction();
      }
    } else if (state == AppLifecycleState.resumed) {
      _hasRecordedBackgroundDistraction = false;
      // User kembali ke aplikasi MindTrack
      if (focusProvider.hasPendingDistractionAlert && !_isDialogShowing) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_isDialogShowing) {
            _showDistractionWarningDialog(context, focusProvider);
          }
        });
      }
    }
  }

  void _onTabSelected(int index) {
    // Navbar tidak dikunci, user bebas berpindah halaman kapan saja
    setState(() {
      _currentIndex = index;
    });
    if (index == 2) {
      context.read<StatisticProvider>().fetchStatistics();
    } else if (index == 1) {
      context.read<HabitProvider>().fetchHabits();
    }
  }

  void _showExitWarningDialog(BuildContext context, FocusProvider focusProvider) {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.border, width: 1.2),
        ),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accentCoral.withAlpha(30),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accentCoral.withAlpha(80)),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.accentCoral,
                size: 38,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Sesi Fokus Masih Berjalan! ⏱️',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Aplikasi sedang mengunci sesi produktivitas Anda. Keluar sekarang akan membatalkan timer konsentrasi yang sedang berjalan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer_outlined, color: AppColors.accentMint, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Waktu tersisa: ${(focusProvider.remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(focusProvider.remainingSeconds % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: AppColors.accentMint,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    focusProvider.resetTimer();
                    Navigator.pop(ctx);
                    _isDialogShowing = false;
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Batalkan Sesi', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _isDialogShowing = false;
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentCoral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Tetap Fokus', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  void _showDistractionWarningDialog(BuildContext context, FocusProvider focusProvider) {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.border, width: 1.2),
        ),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accentGolden.withAlpha(30),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accentGolden.withAlpha(80)),
              ),
              child: const Icon(
                Icons.phonelink_erase_rounded,
                color: AppColors.accentGolden,
                size: 38,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Fokus Terganggu! 📵',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Anda terdeteksi meninggalkan aplikasi MindTrack saat timer sesi fokus sedang aktif.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_paused_rounded, color: AppColors.accentGolden, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Total Gangguan: ${focusProvider.distractionCount} kali',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tetaplah di dalam aplikasi agar target waktu konsentrasi tercapai secara optimal!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                focusProvider.clearDistractionAlert();
                Navigator.pop(ctx);
                _isDialogShowing = false;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentCoral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Kembali Fokus', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
      focusProvider.clearDistractionAlert();
    });
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final focusProvider = context.watch<FocusProvider>();
    final isTimerActive = focusProvider.isRunning || focusProvider.isPaused;

    // 4 tab utama sesuai referensi desain dan kebutuhan Tugas Akhir
    final List<Widget> pages = [
      HomePage(onNavigateTab: _onTabSelected),
      const HabitsPage(),
      StatisticsPage(onBack: () => _onTabSelected(0)),
      const ProfilePage(),
    ];

    return PopScope(
      canPop: !isTimerActive && _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (isTimerActive) {
            _showExitWarningDialog(context, focusProvider);
          } else if (_currentIndex != 0) {
            _onTabSelected(0);
          }
        }
      },
      child: Scaffold(
        extendBody: true, // Memungkinkan konten mengalir di belakang floating navbar
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: _buildFloatingCurvedNavBar(),
      ),
    );
  }

  Widget _buildFloatingCurvedNavBar() {
    return SafeArea(
      child: Container(
        height: 74,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        decoration: BoxDecoration(
          color: AppColors.isDark ? const Color(0xFF0D1E18) : Colors.white,
          borderRadius: BorderRadius.circular(36),
          border: Border.all(
            color: AppColors.isDark ? const Color(0xFF1E3A30) : const Color(0xFFD6E4DC),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(AppColors.isDark ? 90 : 25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Tab 0: Home
            _buildNavItem(
              index: 0,
              icon: Icons.home_rounded,
              tooltip: 'Beranda',
            ),

            // Tab 1: Habits / Rutinitas (Icon Kalender seperti di Referensi)
            _buildNavItem(
              index: 1,
              icon: Icons.calendar_month_rounded,
              tooltip: 'Kebiasaan',
            ),

            // Center Floating Action Button: Mulai Timer Fokus (Coral Orange '+')
            _buildCenterActionButton(),

            // Tab 2: Status / Statistik (Layar 3 Referensi: Gauge / Analisis)
            _buildNavItem(
              index: 2,
              icon: Icons.av_timer_rounded,
              tooltip: 'Status',
            ),

            // Tab 3: Profil & Pengaturan
            _buildNavItem(
              index: 3,
              icon: Icons.person_outline_rounded,
              tooltip: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String tooltip,
  }) {
    final isSelected = _currentIndex == index;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () => _onTabSelected(index),
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? (AppColors.isDark ? const Color(0xFF1B382F) : const Color(0xFFE2F0E9))
                : Colors.transparent,
            shape: BoxShape.circle,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF2DD4BF).withAlpha(50),
                      blurRadius: 10,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 24,
            color: isSelected
                ? const Color(0xFF2DD4BF)
                : (AppColors.isDark ? const Color(0xFF8DA49D) : const Color(0xFF64748B)),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterActionButton() {
    return Tooltip(
      message: 'Tambah Kebiasaan Baru',
      child: GestureDetector(
        onTap: () {
          final habitProvider = context.read<HabitProvider>();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HabitFormPage()),
          ).then((_) => habitProvider.fetchHabits());
        },
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7A45), Color(0xFFFF5216)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF6B35).withAlpha(130),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}
