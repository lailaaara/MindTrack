import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/habit.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/app_gradient_background.dart';

class HabitFormPage extends StatefulWidget {
  final Habit? habitToEdit;

  const HabitFormPage({super.key, this.habitToEdit});

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  int _targetCount = 1;
  String _frequency = 'daily';
  String _category = 'Belajar';
  String _selectedColorHex = '#10B981';

  final List<String> _categories = [
    'Belajar',
    'Edukasi',
    'Kesehatan',
    'Akademik',
    'Produktivitas',
    'Lainnya'
  ];

  final List<String> _colorPalette = [
    '#10B981', // Emerald
    '#2DD4BF', // Mint
    '#FBBF24', // Amber
    '#FF6B35', // Coral
    '#38BDF8', // Sky
    '#A855F7', // Purple
  ];

  @override
  void initState() {
    super.initState();
    final h = widget.habitToEdit;
    _titleController = TextEditingController(text: h?.title ?? '');
    _descController = TextEditingController(text: h?.description ?? '');
    if (h != null) {
      _targetCount = h.targetCount;
      _frequency = h.frequency;
      _category = h.category;
      _selectedColorHex = h.colorHex;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveHabit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<HabitProvider>();
    bool success;

    if (widget.habitToEdit == null) {
      final newHabit = Habit(
        id: '',
        userId: '',
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        targetCount: _targetCount,
        frequency: _frequency,
        category: _category,
        colorHex: _selectedColorHex,
        isActive: true,
        completedToday: false,
        currentCount: 0,
        habitLogs: [],
        createdAt: DateTime.now(),
      );
      success = await provider.createHabit(newHabit);
    } else {
      success = await provider.updateHabit(
        widget.habitToEdit!.id,
        {
          'title': _titleController.text.trim(),
          'description': _descController.text.trim(),
          'target_count': _targetCount,
          'frequency': _frequency,
          'category': _category,
          'color': _selectedColorHex,
        },
      );
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.surface,
            content: Text(
              widget.habitToEdit == null
                  ? 'Kebiasaan baru berhasil ditambahkan'
                  : 'Kebiasaan berhasil diperbarui',
              style: const TextStyle(color: AppColors.accentMint),
            ),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.surface,
            content: Text('Gagal: ${provider.errorMessage}', style: const TextStyle(color: AppColors.error)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.habitToEdit != null;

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
                    Text(
                      isEditing ? 'Ubah Kebiasaan' : 'Tambah Kebiasaan',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),

              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card 1: Nama & Deskripsi
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Nama Kebiasaan',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _titleController,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.surfaceLight,
                                  hintText: 'Contoh: Belajar Pemrograman Flutter...',
                                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                                  prefixIcon: const Icon(Icons.check_box_outlined, color: AppColors.textSecondary, size: 20),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accentCoral)),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Nama kebiasaan tidak boleh kosong';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Deskripsi (Opsional)',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _descController,
                                maxLines: 2,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.surfaceLight,
                                  hintText: 'Target harian atau catatan pengingat kebiasaan...',
                                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accentCoral)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Card 2: Kategori & Target
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border, width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Kategori',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: _categories.contains(_category) ? _category : _categories.first,
                                dropdownColor: AppColors.surfaceVariant,
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.surfaceLight,
                                  prefixIcon: const Icon(Icons.category_outlined, color: AppColors.textSecondary, size: 20),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.border)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accentCoral)),
                                ),
                                items: _categories.map((c) {
                                  return DropdownMenuItem(value: c, child: Text(c));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _category = val);
                                },
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Target Harian (Kali)',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, color: Colors.white),
                                      onPressed: _targetCount > 1 ? () => setState(() => _targetCount--) : null,
                                    ),
                                    Text(
                                      '$_targetCount kali per hari',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add, color: Colors.white),
                                      onPressed: () => setState(() => _targetCount++),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Warna Aksen Kebiasaan',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: _colorPalette.map((hex) {
                                  final isSelected = _selectedColorHex == hex;
                                  final color = Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
                                  return GestureDetector(
                                    onTap: () => setState(() => _selectedColorHex = hex),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected ? Colors.white : Colors.transparent,
                                          width: isSelected ? 3 : 1,
                                        ),
                                        boxShadow: isSelected
                                            ? [
                                                BoxShadow(
                                                  color: color.withAlpha(150),
                                                  blurRadius: 10,
                                                  spreadRadius: 2,
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: isSelected
                                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                                          : null,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentCoral,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            icon: const Icon(Icons.save_rounded),
                            label: Text(
                              isEditing ? 'Simpan Perubahan' : 'Tambahkan Kebiasaan',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            onPressed: _saveHabit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
