import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/main.dart';

void main() {
  testWidgets('FitSchedule app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const FitScheduleApp());
    await tester.pump();
    expect(find.text('FitSchedule'), findsOneWidget);
  });
}
