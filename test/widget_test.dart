import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:calc_canvas/main.dart';
import 'package:calc_canvas/providers/theme_provider.dart';
import 'package:calc_canvas/widgets/calc_button.dart';

/// Wraps [CalcCanvasApp] with the [ThemeProvider] it expects an ancestor to
/// supply (normally done in `main()`). Deliberately skips `ThemeProvider
/// .init()` — that reads SharedPreferences, which would need platform-channel
/// mocking; the default in-memory ThemeSettings is enough for a UI smoke test.
Widget _testApp() {
  return ChangeNotifierProvider(
    create: (_) => ThemeProvider(),
    child: const CalcCanvasApp(),
  );
}

/// Finds a calculator keypad button by its label specifically (as opposed to
/// `find.text(...)`, which would also match the same characters if they're
/// currently showing in the expression/result display).
Finder _key(String label) =>
    find.byWidgetPredicate((w) => w is CalcButton && w.label == label);

void main() {
  testWidgets('Calculator loads', (WidgetTester tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(find.text('CalcCanvas'), findsOneWidget);
    expect(_key('0'), findsOneWidget);
  });

  testWidgets('Basic keypad entry evaluates correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(_key('7'));
    await tester.pump();
    await tester.tap(_key('+'));
    await tester.pump();
    await tester.tap(_key('3'));
    await tester.pump();
    await tester.tap(_key('='));
    await tester.pumpAndSettle();

    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('Division by zero shows infinity instead of crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(_key('5'));
    await tester.pump();
    await tester.tap(_key('÷'));
    await tester.pump();
    await tester.tap(_key('0'));
    await tester.pump();
    await tester.tap(_key('='));
    await tester.pumpAndSettle();

    expect(find.text('∞'), findsOneWidget);
  });

  testWidgets('Scientific mode toggle reveals scientific keys',
      (WidgetTester tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    expect(_key('sin'), findsNothing);
    await tester.tap(find.text('Scientific'));
    await tester.pumpAndSettle();
    expect(_key('sin'), findsOneWidget);
  });
}
