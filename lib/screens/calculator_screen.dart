import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engine/calculator_engine.dart';
import '../widgets/calc_button.dart';
import '../widgets/display_panel.dart';
import '../widgets/history_sheet.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorEngine _engine = CalculatorEngine();
  bool _isSci = false;

  void _press(String v) {
    HapticFeedback.lightImpact();
    setState(() => _engine.input(v));
  }

  void _eval() {
    HapticFeedback.mediumImpact();
    setState(() => _engine.evaluate());
  }

  void _clear() {
    HapticFeedback.heavyImpact();
    setState(() => _engine.clear());
  }

  void _back() {
    HapticFeedback.selectionClick();
    setState(() => _engine.backspace());
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => HistorySheet(history: _engine.history),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(children: [
          _topBar(),
          DisplayPanel(
            expression: _engine.expression,
            display: _engine.display,
            result: _engine.result,
          ),
          const SizedBox(height: 8),
          _modeToggle(),
          const SizedBox(height: 8),
          Expanded(child: _isSci ? _sciPad() : _basicPad()),
        ]),
      ),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Calculator',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        Row(children: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.white70),
            onPressed: _showHistory,
          ),
          GestureDetector(
            onTap: () => setState(() {
              _engine.angleMode = _engine.angleMode == AngleMode.deg
                  ? AngleMode.rad
                  : AngleMode.deg;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _engine.angleMode == AngleMode.deg
                    ? const Color(0xFF1565C0)
                    : const Color(0xFF6A0DAD),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _engine.angleMode == AngleMode.deg ? 'DEG' : 'RAD',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ]),
      ],
    ),
  );

  Widget _modeToggle() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(children: [
      _modeBtn('Basic', !_isSci, () => setState(() => _isSci = false)),
      const SizedBox(width: 8),
      _modeBtn('Scientific', _isSci, () => setState(() => _isSci = true)),
    ]),
  );

  Widget _modeBtn(String l, bool a, VoidCallback f) => GestureDetector(
    onTap: f,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: a
            ? const Color(0xFF1565C0)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: a ? const Color(0xFF1565C0) : Colors.white12),
      ),
      child: Text(l,
          style: TextStyle(
              color: a ? Colors.white : Colors.white54,
              fontSize: 14,
              fontWeight:
                  a ? FontWeight.w600 : FontWeight.normal)),
    ),
  );

  Widget _r(List<CalcButton> btns) => Expanded(
      child: Row(
          children:
              btns.map((b) => Expanded(flex: b.flex, child: b)).toList()));

  Widget _basicPad() => Padding(
    padding: const EdgeInsets.all(12),
    child: Column(children: [
      _r([
        CalcButton(label: 'AC',  type: BtnType.fn, onTap: _clear),
        CalcButton(label: '+/-', type: BtnType.fn, onTap: () => setState(() => _engine.toggleSign())),
        CalcButton(label: '%',   type: BtnType.fn, onTap: () => setState(() => _engine.percentage())),
        CalcButton(label: '÷',   type: BtnType.op, onTap: () => _press('/')),
      ]),
      _r([
        CalcButton(label: '7', onTap: () => _press('7')),
        CalcButton(label: '8', onTap: () => _press('8')),
        CalcButton(label: '9', onTap: () => _press('9')),
        CalcButton(label: '×', type: BtnType.op, onTap: () => _press('*')),
      ]),
      _r([
        CalcButton(label: '4', onTap: () => _press('4')),
        CalcButton(label: '5', onTap: () => _press('5')),
        CalcButton(label: '6', onTap: () => _press('6')),
        CalcButton(label: '−', type: BtnType.op, onTap: () => _press('-')),
      ]),
      _r([
        CalcButton(label: '1', onTap: () => _press('1')),
        CalcButton(label: '2', onTap: () => _press('2')),
        CalcButton(label: '3', onTap: () => _press('3')),
        CalcButton(label: '+', type: BtnType.op, onTap: () => _press('+')),
      ]),
      _r([
        CalcButton(label: '0', flex: 2, onTap: () => _press('0')),
        CalcButton(label: '.', onTap: () => _press('.')),
        CalcButton(label: '=', type: BtnType.eq, onTap: _eval),
      ]),
    ]),
  );

  Widget _sciPad() => Padding(
    padding: const EdgeInsets.all(10),
    child: Column(children: [
      _r([
        CalcButton(label: 'sin',  type: BtnType.sci, onTap: () => _press('sin(')),
        CalcButton(label: 'cos',  type: BtnType.sci, onTap: () => _press('cos(')),
        CalcButton(label: 'tan',  type: BtnType.sci, onTap: () => _press('tan(')),
        CalcButton(label: 'log',  type: BtnType.sci, onTap: () => _press('log(')),
        CalcButton(label: 'ln',   type: BtnType.sci, onTap: () => _press('ln(')),
      ]),
      _r([
        CalcButton(label: 'sin⁻¹', type: BtnType.sci, onTap: () => _press('asin('), fontSize: 11),
        CalcButton(label: 'cos⁻¹', type: BtnType.sci, onTap: () => _press('acos('), fontSize: 11),
        CalcButton(label: 'tan⁻¹', type: BtnType.sci, onTap: () => _press('atan('), fontSize: 11),
        CalcButton(label: '√',     type: BtnType.sci, onTap: () => _press('sqrt(')),
        CalcButton(label: '∛',     type: BtnType.sci, onTap: () => _press('cbrt(')),
      ]),
      _r([
        CalcButton(label: 'xʸ', type: BtnType.sci, onTap: () => _press('^')),
        CalcButton(label: 'x²', type: BtnType.sci, onTap: () => _press('^2')),
        CalcButton(label: 'π',  type: BtnType.sci, onTap: () => _press('π')),
        CalcButton(label: 'e',  type: BtnType.sci, onTap: () => _press('e')),
        CalcButton(label: 'n!', type: BtnType.sci, onTap: () => _press('fact(')),
      ]),
      _r([
        CalcButton(label: 'AC', type: BtnType.fn, onTap: _clear),
        CalcButton(label: '⌫',  type: BtnType.fn, onTap: _back),
        CalcButton(label: '(',  type: BtnType.fn, onTap: () => _press('(')),
        CalcButton(label: ')',  type: BtnType.fn, onTap: () => _press(')')),
        CalcButton(label: '÷',  type: BtnType.op, onTap: () => _press('/')),
      ]),
      _r([
        CalcButton(label: '7', onTap: () => _press('7')),
        CalcButton(label: '8', onTap: () => _press('8')),
        CalcButton(label: '9', onTap: () => _press('9')),
        CalcButton(label: '×', type: BtnType.op, onTap: () => _press('*')),
        CalcButton(label: '%', type: BtnType.fn, onTap: () => setState(() => _engine.percentage())),
      ]),
      _r([
        CalcButton(label: '4', onTap: () => _press('4')),
        CalcButton(label: '5', onTap: () => _press('5')),
        CalcButton(label: '6', onTap: () => _press('6')),
        CalcButton(label: '−', type: BtnType.op, onTap: () => _press('-')),
        CalcButton(label: '+/-', type: BtnType.fn, onTap: () => setState(() => _engine.toggleSign())),
      ]),
      _r([
        CalcButton(label: '1', onTap: () => _press('1')),
        CalcButton(label: '2', onTap: () => _press('2')),
        CalcButton(label: '3', onTap: () => _press('3')),
        CalcButton(label: '+', type: BtnType.op, onTap: () => _press('+')),
        CalcButton(label: '=', type: BtnType.eq, onTap: _eval),
      ]),
      _r([
        CalcButton(label: '0',   flex: 2, onTap: () => _press('0')),
        CalcButton(label: '.',   onTap: () => _press('.')),
        CalcButton(label: 'EXP', type: BtnType.sci, onTap: () => _press('*10^'), fontSize: 11),
        CalcButton(label: 'abs', type: BtnType.sci, onTap: () => _press('abs(')),
      ]),
    ]),
  );
}
