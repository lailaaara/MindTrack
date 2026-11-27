import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrack/main.dart';

void main() {
  testWidgets('MindTrack App Smoke Test', (WidgetTester tester) async {
    await tester.pumpWidget(const MindTrackApp());
    expect(find.byType(MindTrackApp), findsOneWidget);
  });
}
