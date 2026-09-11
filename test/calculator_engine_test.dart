import 'package:flutter_test/flutter_test.dart';
import 'package:calc_canvas/engine/calculator_engine.dart';

void main() {
  group('CalculatorEngine — basic arithmetic', () {
    test('addition', () {
      final e = CalculatorEngine();
      e.input('2');
      e.input('+');
      e.input('3');
      expect(e.evaluate(), '5');
    });

    test('operator precedence (mul before add)', () {
      final e = CalculatorEngine();
      for (final ch in '2+3*4'.split('')) {
        e.input(ch);
      }
      expect(e.evaluate(), '14');
    });

    test('parentheses override precedence', () {
      final e = CalculatorEngine();
      for (final ch in '(2+3)*4'.split('')) {
        e.input(ch);
      }
      expect(e.evaluate(), '20');
    });
  });

  group('CalculatorEngine — edge cases that must not crash', () {
    test('division by zero returns infinity, not an exception', () {
      final e = CalculatorEngine();
      e.input('5');
      e.input('/');
      e.input('0');
      expect(e.evaluate(), '∞');
    });

    test('negative division by zero returns negative infinity', () {
      final e = CalculatorEngine();
      for (final ch in '-5/0'.split('')) {
        e.input(ch);
      }
      expect(e.evaluate(), '-∞');
    });

    test('negative factorial degrades to Error, does not throw', () {
      final e = CalculatorEngine();
      for (final ch in 'fact(-5)'.split('')) {
        e.input(ch);
      }
      expect(() => e.evaluate(), returnsNormally);
      expect(e.evaluate(), 'Error');
    });

    test('very large factorial returns infinity fast, not a hang or wraparound', () {
      final e = CalculatorEngine();
      for (final ch in 'fact(999999999)'.split('')) {
        e.input(ch);
      }
      final sw = Stopwatch()..start();
      final result = e.evaluate();
      sw.stop();
      expect(result, '∞');
      // Should be effectively instant (bounded loop) — generous ceiling to
      // avoid flakiness on a slow CI box, but this catches a real hang.
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });

    test('factorial just above the double-overflow boundary', () {
      final e = CalculatorEngine();
      for (final ch in 'fact(171)'.split('')) {
        e.input(ch);
      }
      expect(e.evaluate(), '∞');
    });

    test('unbalanced opening paren does not throw', () {
      final e = CalculatorEngine();
      for (final ch in '(2+3'.split('')) {
        e.input(ch);
      }
      expect(() => e.evaluate(), returnsNormally);
    });

    test('unknown token degrades to Error, does not throw', () {
      final e = CalculatorEngine();
      for (final ch in '2@3'.split('')) {
        e.input(ch);
      }
      expect(() => e.evaluate(), returnsNormally);
      expect(e.evaluate(), 'Error');
    });

    test('empty expression evaluate is a no-op', () {
      final e = CalculatorEngine();
      expect(() => e.evaluate(), returnsNormally);
    });

    test('percentage on invalid expression does not throw', () {
      final e = CalculatorEngine();
      e.input('(');
      expect(() => e.percentage(), returnsNormally);
    });
  });

  group('CalculatorEngine — scientific functions', () {
    test('sqrt of a perfect square', () {
      final e = CalculatorEngine();
      for (final ch in 'sqrt(9)'.split('')) {
        e.input(ch);
      }
      expect(e.evaluate(), '3');
    });

    test('sin(90) in degree mode is 1', () {
      final e = CalculatorEngine();
      e.angleMode = AngleMode.deg;
      for (final ch in 'sin(90)'.split('')) {
        e.input(ch);
      }
      expect(e.evaluate(), '1');
    });
  });

  group('CalculatorEngine — stress test', () {
    test('a large batch of generated expressions never throws or hangs', () {
      final ops = ['+', '-', '*', '/', '^'];
      final funcs = ['sin(', 'cos(', 'sqrt(', 'fact(', 'ln(', ''];
      final rand = List.generate(2000, (i) => i);
      final sw = Stopwatch()..start();

      for (final i in rand) {
        final e = CalculatorEngine();
        final op = ops[i % ops.length];
        final fn = funcs[i % funcs.length];
        final a = (i % 500) - 100; // includes negatives, zero
        final b = ((i * 7) % 500) - 50;
        final expr = '$fn$a$op$b${fn.isNotEmpty ? ')' : ''}';
        for (final ch in expr.split('')) {
          e.input(ch);
        }
        // The only contract that matters here: evaluate() never throws,
        // regardless of how malformed/adversarial the generated input is.
        expect(() => e.evaluate(), returnsNormally, reason: 'expr: $expr');
      }

      sw.stop();
      // 2000 evaluations of small expressions should be near-instant; a
      // large regression here would indicate a real perf problem in the
      // parser, not just test slowness.
      expect(sw.elapsedMilliseconds, lessThan(5000));
    });
  });
}
