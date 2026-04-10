import 'package:flutter_test/flutter_test.dart';
import 'package:sci_calculator/main.dart';

void main() {
  testWidgets('Calculator loads', (WidgetTester tester) async {
    await tester.pumpWidget(const SciCalculatorApp());
    expect(find.text('Calculator'), findsOneWidget);
  });
}
