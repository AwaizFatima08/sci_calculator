import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'screens/calculator_screen.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Catch framework-level errors (e.g. a bad build()) instead of letting
    // them crash to a red screen in debug or drop silently in release.
    FlutterError.onError = FlutterError.presentError;
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('Uncaught platform error: $error\n$stack');
      return true;
    };

    final themeProvider = ThemeProvider();
    await themeProvider.init();

    runApp(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: const CalcCanvasApp(),
      ),
    );
  }, (error, stack) {
    // Catches anything outside the Flutter framework's own error zone
    // (e.g. an uncaught exception in an unawaited Future).
    debugPrint('Uncaught zone error: $error\n$stack');
  });
}

class CalcCanvasApp extends StatelessWidget {
  const CalcCanvasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalcCanvas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CalculatorScreen(),
    );
  }
}
