import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/focus_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/custom_card.dart';

class FocusTimerPage extends StatefulWidget {
  const FocusTimerPage({super.key});

  @override
  State<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends State<FocusTimerPage> {
  static const List<({TimerMode mode, String title, int minutes, String defaultActivity})> _presets = [
    (mode: TimerMode.focus, title: 'Sesi Fokus', minutes: 25, defaultActivity: 'Sesi Fokus Mandiri'),
    (mode: TimerMode.shortBreak, title: 'Rehat Singkat', minutes: 5, defaultActivity: 'Istirahat Singkat'),
    (mode: TimerMode.longBreak, title: 'Rehat Panjang', minutes: 15, defaultActivity: 'Istirahat Panjang'),
  ];

  late TextEditingController _activityController;
  TimerMode _selectedMode = TimerMode.focus;
  int _durationMinutes = 25;

  @override
  void initState() {
    super.initState();
    final provider = context.read<FocusProvider>();
    _activityController = TextEditingController(text: provider.currentActivityName);
    _selectedMode = provider.timerMode;
    _durationMinutes = provider.targetMinutes;
  }

  void _selectPreset(TimerMode mode, int minutes, String defaultActivity) {
    setState(() {
      _selectedMode = mode;
      _durationMinutes = minutes;
      _activityController.text = defaultActivity;
    });
  }

  @override
  void dispose() {
    _activityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final provider = context.watch<FocusProvider>();

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text('Pengaturan Timer'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Preset Cards (3 Kolom Berdampingan: Sesi Fokus, Rehat Singkat, Rehat Panjang)
            Row(
              children: [
                for (var i = 0; i < _presets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _buildPresetCard(
                      title: _presets[i].title,
                      minutes: _presets[i].minutes,
                      isSelected: _selectedMode == _presets[i].mode,
                      onTap: () => _selectPreset(
                        _presets[i].mode,
                        _presets[i].minutes,
                        _presets[i].defaultActivity,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // 2. Activity Name Input Card
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nama Aktivitas',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _activityController,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Skripsi Bab 4, Belajar Flutter...',
                      prefixIcon: Icon(Icons.edit_note_rounded, color: AppColors.accentMint),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Session Length Card (Slider with striped hatch effect)
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.schedule_rounded, color: AppColors.textSecondary, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Durasi Sesi',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Durasi: $_durationMinutes menit',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Visual Progress bar slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.accentCoral,
                      inactiveTrackColor: AppColors.surfaceVariant,
                      thumbColor: Colors.white,
                      overlayColor: AppColors.accentCoral.withAlpha(50),
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                      trackHeight: 12,
                    ),
                    child: Slider(
                      value: _durationMinutes.clamp(5, 90).toDouble(),
                      min: 5,
                      max: 90,
                      divisions: 17,
                      label: '$_durationMinutes mnt',
                      onChanged: (val) {
                        setState(() => _durationMinutes = val.toInt());
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 4. Action Button (Terapkan Pengaturan Saja, Tidak Langsung Mulai)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentCoral,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 22),
                label: const Text(
                  'Terapkan Pengaturan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                onPressed: () {
                  final chosenActivity = _activityController.text.trim().isEmpty
                      ? 'Sesi Fokus Mandiri'
                      : _activityController.text.trim();
                  provider.configureTimer(
                    activityName: chosenActivity,
                    targetMinutes: _durationMinutes,
                    mode: _selectedMode,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.surface,
                      content: Text(
                        'Pengaturan diterapkan: $chosenActivity ($_durationMinutes menit)',
                        style: const TextStyle(color: AppColors.accentMint),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildPresetCard({
    required String title,
    required int minutes,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (AppColors.isDark ? const Color(0xFF1E3830) : const Color(0xFFE0F2EC))
              : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.accentMint : AppColors.border,
            width: isSelected ? 1.8 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accentMint.withAlpha(40),
                    blurRadius: 10,
                  )
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.accentMintText : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              '$minutes',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
