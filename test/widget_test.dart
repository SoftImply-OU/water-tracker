import 'package:flutter_test/flutter_test.dart';
import 'package:water_tracker/main.dart';

void main() {
  testWidgets('renders app title', (WidgetTester tester) async {
    await tester.pumpWidget(const WaterTrackerApp());

    expect(find.text('Water Tracker'), findsOneWidget);
  });
}
