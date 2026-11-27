import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';

class HabitProvider with ChangeNotifier {
  final HabitService _service = HabitService();

  List<Habit> _habits = [];
  Habit? _selectedHabit;
  bool _isLoading = false;
  String? _errorMessage;

  List<Habit> get habits => _habits;
  Habit? get selectedHabit => _selectedHabit;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalHabits => _habits.length;
  int get completedTodayCount => _habits.where((h) => h.completedToday).length;
  double get todayCompletionRate =>
      totalHabits > 0 ? (completedTodayCount / totalHabits) : 0.0;

  Future<void> fetchHabits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _habits = await _service.getHabits();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> fetchHabitById(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedHabit = await _service.getHabitById(id);
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<bool> createHabit(Habit habit) async {
    _isLoading = true;
    notifyListeners();

    try {
      final created = await _service.createHabit(habit);
      _habits.insert(0, created);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateHabit(String id, Map<String, dynamic> updateData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _service.updateHabit(id, updateData);
      final idx = _habits.indexWhere((h) => h.id == id);
      if (idx != -1) {
        _habits[idx] = updated;
      }
      if (_selectedHabit?.id == id) {
        _selectedHabit = updated;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteHabit(String id) async {
    try {
      await _service.deleteHabit(id);
      _habits.removeWhere((h) => h.id == id);
      if (_selectedHabit?.id == id) {
        _selectedHabit = null;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleHabitCompletion(String habitId, {String? notes}) async {
    // Optimistic UI update
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final old = _habits[index];
      final newCompleted = !old.completedToday;
      _habits[index] = Habit(
        id: old.id,
        userId: old.userId,
        title: old.title,
        description: old.description,
        targetCount: old.targetCount,
        frequency: old.frequency,
        category: old.category,
        colorHex: old.colorHex,
        isActive: old.isActive,
        completedToday: newCompleted,
        currentCount: newCompleted ? old.targetCount : 0,
        habitLogs: old.habitLogs,
        createdAt: old.createdAt,
      );
      if (_selectedHabit?.id == habitId) {
        _selectedHabit = _habits[index];
      }
      notifyListeners();
    }

    try {
      await _service.toggleHabitCompletion(habitId, notes: notes);
      await fetchHabits();
      if (_selectedHabit != null && _selectedHabit!.id == habitId) {
        await fetchHabitById(habitId);
      }
    } catch (e) {
      _errorMessage = e.toString();
      await fetchHabits();
    }
  }
}
