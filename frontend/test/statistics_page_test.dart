import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/features/statistics/statistics_page.dart';
import 'package:mindtrack/models/statistic_summary.dart';
import 'package:mindtrack/providers/focus_provider.dart';
import 'package:mindtrack/providers/habit_provider.dart';
import 'package:mindtrack/providers/profile_provider.dart';
import 'package:mindtrack/providers/statistic_provider.dart';
import 'package:provider/provider.dart';

class _FakeStatisticProvider extends StatisticProvider {
  final StatisticSummary _mockSummary;

  _FakeStatisticProvider(this._mockSummary);

  @override
  StatisticSummary? get summary => _mockSummary;

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<void> fetchStatistics() async {}
}

StatisticSummary _sampleSummary() {
  return StatisticSummary(
    todayFocusMinutes: 75,
    todaySessionCount: 3,
    totalFocusMinutes: 200,
    totalSessions: 8,
    averageFocusMinutes: 25,
    averageConcentration: 4.5,
    activeHabitsCount: 4,
    todayCompletedHabitsCount: 2,
    habitCompletionPercentage: 50,
    concentrationDistribution: {5: 4, 4: 3, 3: 1, 2: 0, 1: 0},
    dailyTrend: [
      DailyTrendItem(date: '2026-11-20', day: 'Jum', focusMinutes: 25, sessionCount: 1, habitsCompleted: 1),
      DailyTrendItem(date: '2026-11-21', day: 'Sab', focusMinutes: 50, sessionCount: 2, habitsCompleted: 2),
      DailyTrendItem(date: '2026-11-22', day: 'Min', focusMinutes: 0, sessionCount: 0, habitsCompleted: 0),
      DailyTrendItem(date: '2026-11-23', day: 'Sen', focusMinutes: 30, sessionCount: 1, habitsCompleted: 2),
      DailyTrendItem(date: '2026-11-24', day: 'Sel', focusMinutes: 20, sessionCount: 1, habitsCompleted: 1),
      DailyTrendItem(date: '2026-11-25', day: 'Rab', focusMinutes: 0, sessionCount: 0, habitsCompleted: 0),
      DailyTrendItem(date: '2026-11-26', day: 'Kam', focusMinutes: 75, sessionCount: 3, habitsCompleted: 2),
    ],
    recentSessions: const [],
  );
}

void main() {
  testWidgets('StatisticsPage renders Today card values cleanly and triggers onBack when not pushed',
      (WidgetTester tester) async {
    var backPressed = false;
    final fakeStatProvider = _FakeStatisticProvider(_sampleSummary());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FocusProvider()),
          ChangeNotifierProvider(create: (_) => HabitProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider<StatisticProvider>.value(value: fakeStatProvider),
        ],
        child: MaterialApp(
          home: StatisticsPage(
            onBack: () => backPressed = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Total Fokus'), findsOneWidget);
    expect(find.text('1j 15m'), findsOneWidget);
    expect(find.text('Akumulasi fokus'), findsOneWidget);
    expect(find.text('Istirahat'), findsOneWidget);
    expect(find.text('0j 15m'), findsOneWidget);
    expect(find.text('Rasio Pomodoro'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(backPressed, isTrue);
  });

  testWidgets('StatisticsPage pops route when pushed from another page',
      (WidgetTester tester) async {
    final fakeStatProvider = _FakeStatisticProvider(_sampleSummary());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FocusProvider()),
          ChangeNotifierProvider(create: (_) => HabitProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider<StatisticProvider>.value(value: fakeStatProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StatisticsPage()),
                    );
                  },
                  child: const Text('Buka Statistik'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Statistik'));
    await tester.pumpAndSettle();

    expect(find.text('Statistik & Status'), findsOneWidget);
    expect(find.text('1j 15m'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Buka Statistik'), findsOneWidget);
  });
}
