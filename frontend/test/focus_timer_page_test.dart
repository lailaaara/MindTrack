import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/core/constants/app_colors.dart';
import 'package:mindtrack/features/focus/focus_timer_page.dart';
import 'package:mindtrack/providers/focus_provider.dart';
import 'package:provider/provider.dart';

bool _isPresetHighlighted(WidgetTester tester, String title) {
  final cardFinder = find.ancestor(
    of: find.text(title),
    matching: find.byType(AnimatedContainer),
  );
  final container = tester.widget<AnimatedContainer>(cardFinder.first);
  final decoration = container.decoration! as BoxDecoration;
  final border = decoration.border! as Border;
  return border.top.color == AppColors.accentMint;
}

void main() {
  testWidgets(
      'Selected preset mode stays highlighted regardless of slider minutes (25/5/15 cross-over)',
      (WidgetTester tester) async {
    final provider = FocusProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<FocusProvider>.value(
        value: provider,
        child: const MaterialApp(home: FocusTimerPage()),
      ),
    );

    // Placeholder DND/AOD switches have been removed
    expect(find.byType(Switch), findsNothing);
    expect(find.textContaining('DND'), findsNothing);
    expect(find.textContaining('AOD'), findsNothing);

    // Default: Sesi Fokus is selected
    expect(_isPresetHighlighted(tester, 'Sesi Fokus'), isTrue);
    expect(_isPresetHighlighted(tester, 'Rehat Singkat'), isFalse);
    expect(_isPresetHighlighted(tester, 'Rehat Panjang'), isFalse);

    // Case 1: User selects Rehat Singkat, then sets duration via slider to 25 minutes
    await tester.tap(find.text('Rehat Singkat'));
    await tester.pump();
    expect(_isPresetHighlighted(tester, 'Rehat Singkat'), isTrue);
    expect(_isPresetHighlighted(tester, 'Sesi Fokus'), isFalse);

    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged?.call(25);
    await tester.pump();

    // Even at 25 minutes, Rehat Singkat must remain highlighted and Sesi Fokus must NOT light up
    expect(find.text('Durasi: 25 menit'), findsOneWidget);
    expect(_isPresetHighlighted(tester, 'Rehat Singkat'), isTrue);
    expect(_isPresetHighlighted(tester, 'Sesi Fokus'), isFalse);
    expect(_isPresetHighlighted(tester, 'Rehat Panjang'), isFalse);

    // Case 2: User selects Sesi Fokus, then sets duration via slider to 5 and 15 minutes
    await tester.tap(find.text('Sesi Fokus'));
    await tester.pump();
    expect(_isPresetHighlighted(tester, 'Sesi Fokus'), isTrue);

    tester.widget<Slider>(find.byType(Slider)).onChanged?.call(5);
    await tester.pump();
    expect(find.text('Durasi: 5 menit'), findsOneWidget);
    expect(_isPresetHighlighted(tester, 'Sesi Fokus'), isTrue);
    expect(_isPresetHighlighted(tester, 'Rehat Singkat'), isFalse);

    tester.widget<Slider>(find.byType(Slider)).onChanged?.call(15);
    await tester.pump();
    expect(find.text('Durasi: 15 menit'), findsOneWidget);
    expect(_isPresetHighlighted(tester, 'Sesi Fokus'), isTrue);
    expect(_isPresetHighlighted(tester, 'Rehat Panjang'), isFalse);

    // Save 15-min focus mode to provider and verify persisted state on reopen
    await tester.ensureVisible(find.text('Terapkan Pengaturan'));
    await tester.tap(find.text('Terapkan Pengaturan'));
    await tester.pump();

    expect(provider.timerMode, TimerMode.focus);
    expect(provider.targetMinutes, 15);
  });
}
