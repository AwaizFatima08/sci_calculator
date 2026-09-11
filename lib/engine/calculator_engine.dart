import 'dart:math' as math;

enum AngleMode { deg, rad }

class CalculatorEngine {
  String _expression = '';
  String _display = '0';
  String _result = '';
  AngleMode angleMode = AngleMode.deg;
  bool _justEvaluated = false;
  final List<String> _history = [];

  String get display => _display;
  String get expression => _expression;
  String get result => _result;
  List<String> get history => List.unmodifiable(_history);

  void input(String value) {
    if (_justEvaluated) {
      if (_isOperator(value) || value == ')') {
        _expression = _result + value;
      } else {
        _expression = value;
        _result = '';
      }
      _justEvaluated = false;
    } else {
      _expression += value;
    }
    _display = _expression;
  }

  void clear() {
    _expression = '';
    _display = '0';
    _result = '';
    _justEvaluated = false;
  }

  void backspace() {
    if (_expression.isNotEmpty) {
      final ops = ['sin(','cos(','tan(','asin(','acos(','atan(','log(','ln(','sqrt('];
      for (final op in ops) {
        if (_expression.endsWith(op)) {
          _expression = _expression.substring(0, _expression.length - op.length);
          _display = _expression.isEmpty ? '0' : _expression;
          return;
        }
      }
      _expression = _expression.substring(0, _expression.length - 1);
      _display = _expression.isEmpty ? '0' : _expression;
    }
  }

  void toggleSign() {
    if (_expression.isNotEmpty) {
      _expression = _expression.startsWith('-')
          ? _expression.substring(1)
          : '-$_expression';
      _display = _expression;
    }
  }

  void percentage() {
    try {
      final val = _evaluateExpression(_expression);
      _expression = (val / 100).toString();
      _display = _expression;
    } catch (_) {}
  }

  String evaluate() {
    if (_expression.isEmpty) return _display;
    try {
      final val = _evaluateExpression(_expression);
      _result = _formatResult(val);
      _history.insert(0, '$_expression = $_result');
      if (_history.length > 50) _history.removeLast();
      _display = _result;
      _justEvaluated = true;
      return _result;
    } catch (e) {
      _display = 'Error';
      _justEvaluated = true;
      return 'Error';
    }
  }

  String _formatResult(double val) {
    if (val.isNaN) return 'Error';
    if (val.isInfinite) return val > 0 ? '∞' : '-∞';
    if (val == val.roundToDouble() && val.abs() < 1e15) {
      return val.toInt().toString();
    }
    if (val.abs() >= 1e12 || (val.abs() < 1e-6 && val != 0)) {
      return val.toStringAsExponential(6);
    }
    String s = val.toStringAsFixed(10);
    return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  double _evaluateExpression(String expr) {
    String e = expr
        .replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-')
        .replaceAll('π', math.pi.toString())
        .replaceAll(RegExp(r'(?<![a-z])e(?![a-z])'), math.e.toString());
    final parser = _Parser(e.trim(), angleMode);
    final value = parser.parse();
    // The grammar (AddSub -> MulDiv -> Pow -> Unary -> Primary) only
    // consumes operators it recognizes and otherwise just stops — so a
    // genuinely unrecognized trailing token (e.g. "2@3") was silently
    // dropped instead of raising an error, returning a wrong-but-plausible
    // result. Reject anything left unconsumed after a full parse.
    if (parser.pos != parser.tokens.length) {
      throw Exception('Unexpected token at position ${parser.pos}');
    }
    return value;
  }

  bool _isOperator(String s) => ['+','-','*','/','^','×','÷'].contains(s);
}

// Separate parser class — avoids forward-reference errors
class _Parser {
  final List<String> tokens;
  final AngleMode angleMode;
  int pos = 0;

  _Parser(String expr, this.angleMode) : tokens = _tokenize(expr);

  double parse() => _parseAddSub();

  double _parseAddSub() {
    double left = _parseMulDiv();
    while (pos < tokens.length &&
        (tokens[pos] == '+' || tokens[pos] == '-')) {
      final op = tokens[pos++];
      final right = _parseMulDiv();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  }

  double _parseMulDiv() {
    double left = _parsePow();
    while (pos < tokens.length &&
        (tokens[pos] == '*' || tokens[pos] == '/')) {
      final op = tokens[pos++];
      final right = _parsePow();
      left = op == '*' ? left * right : left / right;
    }
    return left;
  }

  double _parsePow() {
    double base = _parseUnary();
    if (pos < tokens.length && tokens[pos] == '^') {
      pos++;
      final exp = _parsePow();
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double _parseUnary() {
    if (pos < tokens.length && tokens[pos] == '-') {
      pos++;
      return -_parsePrimary();
    }
    if (pos < tokens.length && tokens[pos] == '+') pos++;
    return _parsePrimary();
  }

  double _parsePrimary() {
    if (pos >= tokens.length) throw Exception('Unexpected end');
    final tok = tokens[pos];

    if (RegExp(r'^-?\d*\.?\d+$').hasMatch(tok)) {
      pos++;
      return double.parse(tok);
    }

    if (tok == '(') {
      pos++;
      final val = _parseAddSub();
      if (pos < tokens.length && tokens[pos] == ')') pos++;
      return val;
    }

    final funcs = <String, double Function(double)>{
      'sin':   (x) => math.sin(_toRad(x)),
      'cos':   (x) => math.cos(_toRad(x)),
      'tan':   (x) => math.tan(_toRad(x)),
      'asin':  (x) => _fromRad(math.asin(x)),
      'acos':  (x) => _fromRad(math.acos(x)),
      'atan':  (x) => _fromRad(math.atan(x)),
      'log':   (x) => math.log(x) / math.ln10,
      'ln':    (x) => math.log(x),
      'sqrt':  (x) => math.sqrt(x),
      'cbrt':  (x) => math.pow(x, 1 / 3).toDouble(),
      'abs':   (x) => x.abs(),
      'floor': (x) => x.floorToDouble(),
      'ceil':  (x) => x.ceilToDouble(),
      'exp':   (x) => math.exp(x),
      'fact':  (x) => _factorial(x.toInt()),
    };

    if (funcs.containsKey(tok)) {
      pos++;
      if (pos < tokens.length && tokens[pos] == '(') {
        pos++;
        final arg = _parseAddSub();
        if (pos < tokens.length && tokens[pos] == ')') pos++;
        return funcs[tok]!(arg);
      }
    }

    throw Exception('Unknown token: $tok');
  }

  double _toRad(double x) =>
      angleMode == AngleMode.deg ? x * math.pi / 180 : x;
  double _fromRad(double x) =>
      angleMode == AngleMode.deg ? x * 180 / math.pi : x;

  static double _factorial(int n) {
    if (n < 0) throw Exception('Negative factorial');
    // 171! already exceeds the max finite double, and Dart's native `int`
    // is a fixed 64-bit type (not arbitrary precision) — computing in `int`
    // would silently wrap around well before that. Compute in `double`
    // instead (matches every other function in this table) and short-circuit
    // past the point where the result is guaranteed to overflow, so a huge
    // typed-in value (e.g. fact(999999999)) returns instantly instead of
    // looping and blocking the UI thread.
    if (n > 170) return double.infinity;
    double r = 1;
    for (int i = 2; i <= n; i++) {
      r *= i;
    }
    return r;
  }

  static List<String> _tokenize(String e) {
    final tokens = <String>[];
    int i = 0;
    while (i < e.length) {
      if (e[i] == ' ') {
        i++;
        continue;
      }
      const funcs = [
        'asin','acos','atan','sqrt','cbrt','abs','floor',
        'ceil','exp','fact','log','ln','sin','cos','tan'
      ];
      bool matched = false;
      for (final f in funcs) {
        if (e.substring(i).startsWith(f)) {
          tokens.add(f);
          i += f.length;
          matched = true;
          break;
        }
      }
      if (matched) continue;
      if (RegExp(r'[\d.]').hasMatch(e[i])) {
        int j = i;
        while (j < e.length && RegExp(r'[\d.]').hasMatch(e[j])) {
          j++;
        }
        tokens.add(e.substring(i, j));
        i = j;
        continue;
      }
      tokens.add(e[i]);
      i++;
    }
    return tokens;
  }
}
