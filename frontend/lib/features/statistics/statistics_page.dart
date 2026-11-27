import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../../models/statistic_summary.dart';
import '../../providers/focus_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/statistic_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/loading_indicator.dart';

class StatisticsPage extends StatefulWidget {
  final VoidCallback? onBack;

  const StatisticsPage({super.key, this.onBack});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatisticProvider>().fetchStatistics();
    });
  }

  void _showServerConfigDialog() {
    final controller = TextEditingController(text: ApiConstants.baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border),
        ),
        title: Text('Pengaturan Server Backend', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih atau masukkan alamat IP backend Express.js:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceLight,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.border)),
                focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: AppColors.accentCoral)),
                hintText: ApiConstants.defaultBaseUrl,
                hintStyle: TextStyle(color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPresetChip('Cloud (Vercel)', ApiConstants.defaultBaseUrl, controller),
                _buildPresetChip('USB (127.0.0.1)', 'http://127.0.0.1:5000', controller),
                _buildPresetChip('Emulator', 'http://10.0.2.2:5000', controller),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final newUrl = controller.text.trim();
              if (newUrl.isNotEmpty) {
                ApiConstants.setCustomBaseUrl(newUrl);
                Navigator.pop(ctx);
                context.read<StatisticProvider>().fetchStatistics();
                context.read<ProfileProvider>().fetchProfile();
                context.read<HabitProvider>().fetchHabits();
                context.read<FocusProvider>().fetchSessions(limit: 4);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.surface,
                    content: Text('Server backend diubah ke: ${ApiConstants.baseUrl}', style: const TextStyle(color: AppColors.accentMint)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCoral),
            child: const Text('Simpan & Uji'),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, String url, TextEditingController controller) {
    return ActionChip(
      backgroundColor: AppColors.surfaceLight,
      side: BorderSide(color: AppColors.border),
      label: Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      onPressed: () {
        controller.text = url;
      },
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
              // Top Bar styled like Layar 3 Reference: Arrow left, centered "Status", right settings
              _buildTopBar(),

              // Body content
              Expanded(
                child: Consumer<StatisticProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.summary == null) {
                      return const LoadingIndicator(message: 'Menganalisis data produktivitas...');
                    }

                    if (provider.errorMessage != null && provider.summary == null) {
                      return _buildErrorState(provider);
                    }

                    final summary = provider.summary;
                    if (summary == null) {
                      return Center(
                        child: Text(
                          'Data statistik belum tersedia.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: AppColors.accentCoral,
                      backgroundColor: AppColors.surface,
                      onRefresh: () => provider.fetchStatistics(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. "Hari Ini" Section
                            Text(
                              'Hari Ini',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Today 2-column cards (Total Fokus & Istirahat)
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTodayCard(
                                    title: 'Total Fokus',
                                    value: _formatHoursMinutes(summary.todayFocusMinutes),
                                    subtitle: 'Akumulasi fokus',
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _buildTodayCard(
                                    title: 'Istirahat',
                                    value: _formatBreakDuration(summary.todaySessionCount),
                                    subtitle: 'Rasio Pomodoro',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // 2. "Progres Fokus Anda" Section 1: Focus Journey with Golden Amber Bar Chart
                            Text(
                              'Progres Fokus Anda',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildJourneyCard(summary),
                            const SizedBox(height: 24),

                            // 3. "Evaluasi Produktivitas" Section 2
                            Text(
                              'Evaluasi & Kepatuhan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildProductivityReviewCard(summary),
                          ],
                        ),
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

  Widget _buildTopBar() {
    return Padding(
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
              tooltip: 'Kembali',
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  widget.onBack?.call();
                }
              },
            ),
          ),
          Text(
            'Statistik & Status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppColors.textSecondary, size: 22),
            tooltip: 'Segarkan Data',
            onPressed: () => context.read<StatisticProvider>().fetchStatistics(),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayCard({
    required String title,
    required String value,
    Color? accentColor,
    required String subtitle,
  }) {
    // Border harus seragam agar kompatibel dengan borderRadius; garis aksen opsional diletakkan di dalam ClipRRect.
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.isDark
              ? const [Color(0xFF162B23), Color(0xFF11211B)]
              : const [Color(0xFFFFFFFF), Color(0xFFF3F8F5)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          if (accentColor != null)
            BoxShadow(
              color: accentColor.withAlpha(25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          BoxShadow(
            color: Colors.black.withAlpha(AppColors.isDark ? 50 : 16),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (accentColor != null)
              Container(
                height: 3.5,
                decoration: BoxDecoration(
                  color: accentColor,
                  boxShadow: [
                    BoxShadow(color: accentColor.withAlpha(110), blurRadius: 6),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, accentColor != null ? 13 : 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (accentColor != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentColor,
                            boxShadow: [
                              BoxShadow(color: accentColor.withAlpha(160), blurRadius: 4),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJourneyCard(StatisticSummary summary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(AppColors.isDark ? 60 : 16),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title
          Text(
            'Tren Fokus Mingguan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),

          // 7-day Bar Chart with Golden Amber Gradient Bars
          SizedBox(
            height: 190,
            child: _buildBarChart(summary.dailyTrend),
          ),
        ],
      ),
    );
  }

  Widget _buildProductivityReviewCard(StatisticSummary summary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(AppColors.isDark ? 60 : 16),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title & Subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Evaluasi Produktivitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Fokus & capaian kebiasaan (${summary.habitCompletionPercentage}%)',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Habit completion progress row
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentEmerald.withAlpha(35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${summary.todayCompletedHabitsCount} dari ${summary.activeHabitsCount} Kebiasaan Selesai',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Target kepatuhan hari ini tercapai ${summary.habitCompletionPercentage}%',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Concentration distribution rating bars
          Text(
            'Distribusi Tingkat Konsentrasi',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Column(
            children: [5, 4, 3, 2, 1].map((rating) {
              final count = summary.concentrationDistribution[rating] ?? 0;
              final total = summary.totalSessions > 0 ? summary.totalSessions : 1;
              final percentage = count / total;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 55,
                      child: Row(
                        children: [
                          Text('$rating', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                          const SizedBox(width: 4),
                          const Icon(Icons.star_rounded, size: 15, color: AppColors.accentGolden),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentage,
                          minHeight: 7,
                          backgroundColor: AppColors.surfaceLight,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            rating >= 4
                                ? AppColors.accentEmerald
                                : rating == 3
                                    ? AppColors.accentGolden
                                    : AppColors.accentCoral,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 30,
                      child: Text(
                        '$count',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<DailyTrendItem> trend) {
    if (trend.isEmpty) {
      return Center(
        child: Text('Belum ada data mingguan', style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    final maxVal = trend
        .map((e) => e.focusMinutes.toDouble())
        .fold<double>(0.0, (curr, next) => curr > next ? curr : next);
    final maxY = maxVal > 0 ? (maxVal * 1.3).ceilToDouble() : 60.0;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => AppColors.surfaceVariant,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final item = trend[group.x.toInt()];
              return BarTooltipItem(
                '${item.day}\n${rod.toY.round()} menit',
                TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < trend.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      trend[idx].day,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                if (value == 0) {
                  return Text('0m', style: TextStyle(color: AppColors.textMuted, fontSize: 10));
                }
                if (value >= 60 && value % 60 == 0) {
                  return Text('${value ~/ 60}h', style: TextStyle(color: AppColors.textMuted, fontSize: 10));
                }
                if (value == (maxY * 0.5).roundToDouble()) {
                  return Text('${value.toInt()}m', style: TextStyle(color: AppColors.textMuted, fontSize: 10));
                }
                return const SizedBox();
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4 > 0 ? maxY / 4 : 15,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border,
            strokeWidth: 0.8,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: trend.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final hasValue = item.focusMinutes > 0;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: item.focusMinutes.toDouble(),
                gradient: hasValue
                    ? const LinearGradient(
                        colors: [
                          AppColors.accentGolden,
                          AppColors.accentCoral,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
                color: hasValue ? null : AppColors.surfaceLight,
                width: 18,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxY,
                  color: AppColors.surfaceLight.withAlpha(40),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildErrorState(StatisticProvider provider) {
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.error),
              ),
              const SizedBox(height: 16),
              Text(
                'Gagal Terhubung ke Backend',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage ?? 'Periksa koneksi server.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                'Target URL: ${ApiConstants.baseUrl}',
                style: TextStyle(color: AppColors.accentMintText, fontSize: 12, fontFamily: 'monospace'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _showServerConfigDialog,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text('Ubah IP', style: TextStyle(color: AppColors.textPrimary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => provider.fetchStatistics(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentCoral,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatHoursMinutes(int minutes) {
    if (minutes <= 0) return '0j 00m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final mStr = m.toString().padLeft(2, '0');
    return '${h}j ${mStr}m';
  }

  String _formatBreakDuration(int sessionCount) {
    // Estimasi break berbasis 5 menit per sesi
    final breakMinutes = (sessionCount * 5).clamp(0, 120);
    final h = breakMinutes ~/ 60;
    final m = breakMinutes % 60;
    final mStr = m.toString().padLeft(2, '0');
    return '${h}j ${mStr}m';
  }
}
