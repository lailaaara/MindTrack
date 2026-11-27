import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/main_nav_scaffold.dart';
import 'package:mindtrack/providers/focus_provider.dart';
import 'package:mindtrack/providers/habit_provider.dart';
import 'package:mindtrack/providers/profile_provider.dart';
import 'package:mindtrack/providers/statistic_provider.dart';
import 'package:mindtrack/providers/theme_provider.dart';
import 'package:provider/provider.dart';

Future<void> _simulateLeaveAndReturn(
  WidgetTester tester,
) async {
  for (final state in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
  // Allow postFrameCallback -> showDialog route to render
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets(
      'Pressing Home and resuming records exactly 1 distraction per exit instead of 3',
      (WidgetTester tester) async {
    final focusProvider = FocusProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<FocusProvider>.value(value: focusProvider),
          ChangeNotifierProvider(create: (_) => HabitProvider()),
          ChangeNotifierProvider(create: (_) => StatisticProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ],
        child: const MaterialApp(home: MainNavScaffold()),
      ),
    );
    await tester.pump();

    focusProvider.startTimer();
    await tester.pump();
    expect(focusProvider.distractionCount, 0);

    // 1st exit/return cycle -> must count 1 (not 3)
    await _simulateLeaveAndReturn(tester);
    expect(focusProvider.distractionCount, 1);
    expect(find.text('Total Gangguan: 1 kali'), findsOneWidget);

    await tester.tap(find.text('Kembali Fokus'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 2nd exit/return cycle -> must count 2 (not 6)
    await _simulateLeaveAndReturn(tester);
    expect(focusProvider.distractionCount, 2);
    expect(find.text('Total Gangguan: 2 kali'), findsOneWidget);

    // Clean up active periodic timer before test exits
    focusProvider.resetTimer();
    await tester.pump();
  });
}
