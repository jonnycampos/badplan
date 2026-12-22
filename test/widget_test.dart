import 'package:flutter_test/flutter_test.dart';
import 'package:badplan/main.dart';

void main() {
  testWidgets('BadPlan initial smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BadPlanApp());
    expect(find.byType(BadPlanApp), findsOneWidget);
  });
}
