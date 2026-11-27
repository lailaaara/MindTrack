import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/habit.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/app_gradient_background.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_indicator.dart';
import 'habit_detail_page.dart';
import 'habit_form_page.dart';

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  String _selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().fetchHabits();
    });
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
                      'Kebiasaan Produktif',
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
                      onPressed: () => context.read<HabitProvider>().fetchHabits(),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Consumer<HabitProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading && provider.habits.isEmpty) {
                      return const LoadingIndicator(message: 'Memuat daftar kebiasaan...');
                    }

                    if (provider.errorMessage != null && provider.habits.isEmpty) {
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
                                  'Gagal Memuat Kebiasaan',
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
                                  onPressed: () => provider.fetchHabits(),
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

                    if (provider.habits.isEmpty) {
                      return EmptyStateView(
                        icon: Icons.checklist_rounded,
                        title: 'Belum Ada Kebiasaan',
                        message: 'Mulai bangun disiplin dengan menambahkan kebiasaan produktif pertama Anda.',
                        actionLabel: 'Tambah Kebiasaan',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const HabitFormPage()),
                          ).then((_) => provider.fetchHabits());
                        },
                      );
                    }

                    // Poin d: Daftar Kategori Unik untuk Filter Chips
                    final categorySet = <String>{'Semua'};
                    for (final h in provider.habits) {
                      if (h.category.trim().isNotEmpty) {
                        categorySet.add(h.category.trim());
                      }
                    }
                    final categoryList = categorySet.toList();
                    final activeCategory =
                        categoryList.contains(_selectedCategory) ? _selectedCategory : 'Semua';

                    // Filter berdasarkan kategori yang dipilih (Poin d)
                    final filtered = activeCategory == 'Semua'
                        ? provider.habits
                        : provider.habits
                            .where((h) => h.category.trim().toLowerCase() == activeCategory.toLowerCase())
                            .toList();

                    // Poin e: Urutkan kebiasaan - yang belum selesai di atas, yang sudah selesai di paling bawah
                    final sortedHabits = List<Habit>.from(filtered)
                      ..sort((a, b) {
                        if (a.completedToday == b.completedToday) return 0;
                        return a.completedToday ? 1 : -1;
                      });

                    return RefreshIndicator(
                      color: AppColors.accentCoral,
                      backgroundColor: AppColors.surface,
                      onRefresh: () => provider.fetchHabits(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Progress Card
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: AppColors.border, width: 1.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(AppColors.isDark ? 50 : 15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Progress Hari Ini',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${provider.completedTodayCount} dari ${provider.totalHabits} Selesai',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${(provider.todayCompletionRate * 100).round()}% rutinitas tercapai',
                                          style: const TextStyle(
                                            color: AppColors.accentMint,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: 56,
                                    height: 56,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        CircularProgressIndicator(
                                          value: provider.todayCompletionRate,
                                          strokeWidth: 6,
                                          backgroundColor: AppColors.surfaceLight,
                                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentCoral),
                                        ),
                                        Center(
                                          child: Text(
                                            '${(provider.todayCompletionRate * 100).round()}%',
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Poin d: Filter Baris Kategori (Scroll Horizontal)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Daftar Rutinitas',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (activeCategory != 'Semua')
                                  GestureDetector(
                                    onTap: () => setState(() => _selectedCategory = 'Semua'),
                                    child: const Text(
                                      'Reset Filter',
                                      style: TextStyle(
                                        color: AppColors.accentCoral,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Filter Chips
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: categoryList.map((cat) {
                                  final isSelected = activeCategory == cat;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(cat),
                                      selected: isSelected,
                                      checkmarkColor: Colors.white,
                                      onSelected: (_) {
                                        setState(() => _selectedCategory = cat);
                                      },
                                      selectedColor: AppColors.accentCoral,
                                      backgroundColor: AppColors.surface,
                                      labelStyle: TextStyle(
                                        color: isSelected ? Colors.white : AppColors.textSecondary,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                        fontSize: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(
                                          color: isSelected ? AppColors.accentCoral : AppColors.border,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Empty filter state
                            if (sortedHabits.isEmpty) ...[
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
                                    const Icon(Icons.filter_list_off_rounded, size: 36, color: AppColors.accentCoral),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tidak ada kebiasaan untuk kategori "$_selectedCategory"',
                                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Poin e: List Items (Uncompleted first, completed automatically at the bottom)
                              ...sortedHabits.map((habit) => _buildHabitCard(context, habit, provider)),
                            ],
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

  Widget _buildHabitCard(BuildContext context, Habit habit, HabitProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HabitDetailPage(habitId: habit.id),
              ),
            ).then((_) => provider.fetchHabits());
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: habit.completedToday ? AppColors.accentEmerald.withAlpha(100) : AppColors.border,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(AppColors.isDark ? 40 : 15),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                // Interactive Checkbox Button
                GestureDetector(
                  onTap: () {
                    provider.toggleHabitCompletion(habit.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: habit.completedToday ? AppColors.accentEmerald : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: habit.completedToday ? AppColors.accentEmerald : AppColors.border,
                        width: 1.5,
                      ),
                      boxShadow: habit.completedToday
                          ? [
                              BoxShadow(
                                color: AppColors.accentEmerald.withAlpha(80),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: habit.completedToday
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                        : null,
                  ),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: habit.color.withAlpha(30),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: habit.color.withAlpha(80)),
                            ),
                            child: Text(
                              habit.category,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: habit.color,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Target: ${habit.targetCount}x/${habit.frequency == 'daily' ? 'hari' : 'mgg'}',
                            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        habit.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: habit.completedToday ? AppColors.textMuted : AppColors.textPrimary,
                          decoration: habit.completedToday ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (habit.description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          habit.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
