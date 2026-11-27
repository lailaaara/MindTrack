import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/core/constants/app_colors.dart';
import 'package:mindtrack/features/focus/focus_timer_page.dart';
import 'package:mindtrack/features/home/home_page.dart';
import 'package:mindtrack/providers/focus_provider.dart';
import 'package:mindtrack/providers/habit_provider.dart';
import 'package:mindtrack/providers/profile_provider.dart';
import 'package:mindtrack/providers/statistic_provider.dart';
import 'package:mindtrack/widgets/app_gradient_background.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AppGradientBackground applies MindTrack emerald gradient and allows taps',
      (WidgetTester tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppGradientBackground(
            child: Center(
              child: ElevatedButton(
                onPressed: () => tapped = true,
                child: const Text('Mulai'),
              ),
            ),
          ),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(AppGradientBackground),
        matching: find.byType(Container),
      ).first,
    );
    final decoration = container.decoration! as BoxDecoration;
    final gradient = decoration.gradient! as LinearGradient;

    expect(gradient.begin, Alignment.topLeft);
    expect(gradient.end, Alignment.bottomRight);
    expect(
      gradient.colors,
      const [
        AppColors.surfaceLight,
        AppColors.backgroundLight,
        AppColors.background,
        AppColors.backgroundDark,
      ],
    );

    await tester.tap(find.text('Mulai'));
    expect(tapped, isTrue);
  });

  testWidgets('HomePage and FocusTimerPage render with AppGradientBackground',
      (WidgetTester tester) async {
    Widget wrapWithProviders(Widget child) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FocusProvider()),
          ChangeNotifierProvider(create: (_) => HabitProvider()),
          ChangeNotifierProvider(create: (_) => StatisticProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ],
        child: MaterialApp(home: child),
      );
    }

    await tester.pumpWidget(wrapWithProviders(const HomePage()));
    await tester.pump();
    expect(find.byType(AppGradientBackground), findsOneWidget);

    await tester.pumpWidget(wrapWithProviders(const FocusTimerPage()));
    await tester.pump();
    expect(find.byType(AppGradientBackground), findsOneWidget);
  });
}
