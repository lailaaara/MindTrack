import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/core/constants/app_colors.dart';
import 'package:mindtrack/core/theme/app_theme.dart';
import 'package:mindtrack/features/focus/focus_sessions_page.dart';
import 'package:mindtrack/features/habits/habit_form_page.dart';
import 'package:mindtrack/features/habits/habits_page.dart';
import 'package:mindtrack/models/focus_session.dart';
import 'package:mindtrack/models/habit.dart';
import 'package:mindtrack/models/habit_log.dart';
import 'package:mindtrack/providers/focus_provider.dart';
import 'package:mindtrack/providers/habit_provider.dart';
import 'package:mindtrack/providers/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeHabitProvider extends HabitProvider {
  List<Habit> _mockHabits;
  Habit? lastCreatedHabit;

  _FakeHabitProvider(this._mockHabits);

  @override
  List<Habit> get habits => _mockHabits;

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<void> fetchHabits() async {}

  @override
  Future<bool> createHabit(Habit habit) async {
    lastCreatedHabit = habit;
    _mockHabits = [habit, ..._mockHabits];
    notifyListeners();
    return true;
  }

  @override
  Future<void> toggleHabitCompletion(String habitId, {String? notes}) async {
    _mockHabits = _mockHabits.map((h) {
      if (h.id != habitId) return h;
      final nextCompleted = !h.completedToday;
      return Habit(
        id: h.id,
        userId: h.userId,
        title: h.title,
        description: h.description,
        targetCount: h.targetCount,
        frequency: h.frequency,
        category: h.category,
        colorHex: h.colorHex,
        isActive: h.isActive,
        completedToday: nextCompleted,
        currentCount: nextCompleted ? h.targetCount : 0,
        habitLogs: h.habitLogs,
        createdAt: h.createdAt,
      );
    }).toList();
    notifyListeners();
  }
}

class _FakeFocusProvider extends FocusProvider {
  final List<FocusSession> _mockSessions;

  _FakeFocusProvider(this._mockSessions);

  @override
  List<FocusSession> get sessions => _mockSessions;

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<void> fetchSessions({int? limit}) async {}
}

Habit _makeHabit({
  required String id,
  required String title,
  required String category,
  bool completedToday = false,
  List<HabitLog> logs = const [],
}) {
  return Habit(
    id: id,
    userId: 'u1',
    title: title,
    description: 'Deskripsi $title',
    targetCount: 1,
    frequency: 'daily',
    category: category,
    colorHex: '#10B981',
    isActive: true,
    completedToday: completedToday,
    currentCount: completedToday ? 1 : 0,
    habitLogs: logs,
    createdAt: DateTime(2026, 11, 1),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.isDark = true;
  });

  testWidgets('a. ThemeProvider switches between Dark Mode and Light Mode and updates AppColors',
      (WidgetTester tester) async {
    final themeProvider = ThemeProvider();
    await tester.pump();

    expect(themeProvider.isDarkMode, isTrue);
    expect(AppColors.isDark, isTrue);
    expect(AppColors.surface, const Color(0xFF142520));

    await themeProvider.toggleTheme();
    await tester.pump();

    expect(themeProvider.isDarkMode, isFalse);
    expect(themeProvider.themeMode, ThemeMode.light);
    expect(AppColors.isDark, isFalse);
    expect(AppColors.surface, const Color(0xFFFFFFFF));
    expect(AppColors.textPrimary, const Color(0xFF0F241D));

    await themeProvider.toggleTheme();
    expect(themeProvider.isDarkMode, isTrue);
  });

  testWidgets('b. FocusSessionsPage groups sessions by day and shows X/Y task selesai badge',
      (WidgetTester tester) async {
    final day15Logs = [
      HabitLog(
        id: 'l1',
        habitId: 'h1',
        userId: 'u1',
        logDate: '2026-11-15',
        completedCount: 1,
        notes: '',
        createdAt: DateTime(2026, 11, 15, 20),
      ),
    ];

    final habitProv = _FakeHabitProvider([
      _makeHabit(id: 'h1', title: 'Habit 1', category: 'Belajar', logs: day15Logs),
      _makeHabit(id: 'h2', title: 'Habit 2', category: 'Kesehatan'),
    ]);

    final focusProv = _FakeFocusProvider([
      FocusSession(
        id: 's1',
        userId: 'u1',
        activityName: 'Skripsi Bab 1',
        startTime: DateTime(2026, 11, 15, 9, 0),
        endTime: DateTime(2026, 11, 15, 9, 25),
        durationMinutes: 25,
        targetDurationMinutes: 25,
        concentrationLevel: 5,
        notes: '',
        status: 'completed',
        createdAt: DateTime(2026, 11, 15, 9, 25),
      ),
      FocusSession(
        id: 's2',
        userId: 'u1',
        activityName: 'Belajar API',
        startTime: DateTime(2026, 11, 14, 14, 0),
        endTime: DateTime(2026, 11, 14, 14, 30),
        durationMinutes: 30,
        targetDurationMinutes: 30,
        concentrationLevel: 4,
        notes: '',
        status: 'completed',
        createdAt: DateTime(2026, 11, 14, 14, 30),
      ),
    ]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HabitProvider>.value(value: habitProv),
          ChangeNotifierProvider<FocusProvider>.value(value: focusProv),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const FocusSessionsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('15 November 2026'), findsOneWidget);
    expect(find.textContaining('14 November 2026'), findsOneWidget);
    expect(find.text('1/2 task selesai'), findsOneWidget);
    expect(find.text('0/2 task selesai'), findsOneWidget);
  });

  testWidgets('c. HabitFormPage reveals custom category input when Lainnya is selected and saves it',
      (WidgetTester tester) async {
    final habitProv = _FakeHabitProvider([]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HabitProvider>.value(value: habitProv),
        ],
        child: const MaterialApp(home: HabitFormPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kategori Kustom Anda'), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, 'Latihan Piano');

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lainnya').last);
    await tester.pumpAndSettle();

    expect(find.text('Kategori Kustom Anda'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kategori Kustom Anda'),
      'Musik',
    );
    await tester.ensureVisible(find.text('Tambahkan Kebiasaan'));
    await tester.tap(find.text('Tambahkan Kebiasaan'));
    await tester.pumpAndSettle();

    expect(habitProv.lastCreatedHabit, isNotNull);
    expect(habitProv.lastCreatedHabit!.category, 'Musik');
  });

  testWidgets('d & e. HabitsPage filters by category and places completed habits at the bottom',
      (WidgetTester tester) async {
    final habitProv = _FakeHabitProvider([
      _makeHabit(id: 'h1', title: 'Selesai Duluan', category: 'Belajar', completedToday: true),
      _makeHabit(id: 'h2', title: 'Belum Selesai Belajar', category: 'Belajar', completedToday: false),
      _makeHabit(id: 'h3', title: 'Latihan Basket', category: 'Olahraga', completedToday: false),
    ]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HabitProvider>.value(value: habitProv),
        ],
        child: const MaterialApp(home: HabitsPage()),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Point d chips exist including custom 'Olahraga'
    expect(find.widgetWithText(ChoiceChip, 'Semua'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Belajar'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Olahraga'), findsOneWidget);

    // Verify Point e sorting: uncompleted habits appear higher (smaller Y) than completed habit
    final uncompletedY = tester.getTopLeft(find.text('Belum Selesai Belajar')).dy;
    final completedY = tester.getTopLeft(find.text('Selesai Duluan')).dy;
    expect(uncompletedY, lessThan(completedY));

    // Verify Point d filtering: tap 'Olahraga' shows only 'Latihan Basket'
    await tester.tap(find.widgetWithText(ChoiceChip, 'Olahraga'));
    await tester.pumpAndSettle();

    expect(find.text('Latihan Basket'), findsOneWidget);
    expect(find.text('Belum Selesai Belajar'), findsNothing);
    expect(find.text('Selesai Duluan'), findsNothing);
  });
}
