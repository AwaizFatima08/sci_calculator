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

  void _press(String v) { HapticFeedback.lightImpact(); setState(() => _engine.input(v)); }
  void _eval()           { HapticFeedback.mediumImpact(); setState(() => _engine.evaluate()); }
  void _clear()          { HapticFeedback.heavyImpact(); setState(() => _engine.clear()); }
  void _back()           { HapticFeedback.selectionClick(); setState(() => _engine.backspace()); }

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
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Hadi's photo — increased opacity (was 0.35 tint, now 0.15 tint = 20% more visible)
          Image.asset('assets/images/hadi.jpg', fit: BoxFit.cover),
          // Reduced dark overlay from 0.35 to 0.15 so photo is 20% more visible
          Container(color: Colors.black.withValues(alpha: 0.15)),
          SafeArea(
            child: Column(children: [
              _topBar(),
              _displayPanel(),
              const SizedBox(height: 4),
              _modeToggle(),
              const SizedBox(height: 4),
              Expanded(child: _isSci ? _sciPad() : _basicPad()),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _displayPanel() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _engine.expression,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _engine.display.isEmpty ? '0' : _engine.display,
              style: TextStyle(
                color: _engine.display == 'Error' ? Colors.redAccent : Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          if (_engine.result.isNotEmpty && _engine.result != _engine.display)
            Text('= ${_engine.result}',
                style: const TextStyle(color: Color(0xFF90CAF9), fontSize: 16)),
        ],
      ),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Hadi's Calculator",
            style: TextStyle(
                color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w700,
                shadows: [Shadow(color: Colors.black, blurRadius: 8)])),
        Row(children: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.white),
            onPressed: _showHistory,
          ),
          GestureDetector(
            onTap: () => setState(() {
              _engine.angleMode = _engine.angleMode == AngleMode.deg
                  ? AngleMode.rad : AngleMode.deg;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _engine.angleMode == AngleMode.deg
                    ? const Color(0xFF1565C0).withValues(alpha: 0.85)
                    : const Color(0xFF6A0DAD).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Text(
                _engine.angleMode == AngleMode.deg ? 'DEG' : 'RAD',
                style: const TextStyle(color: Colors.white, fontSize: 12,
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      decoration: BoxDecoration(
        color: a
            ? const Color(0xFF1565C0).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: a
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(l,
          style: TextStyle(
              color: Colors.white, fontSize: 13,
              fontWeight: a ? FontWeight.w700 : FontWeight.normal)),
    ),
  );

  Widget _r(List<CalcButton> btns) => Expanded(
      child: Row(
          children: btns.map((b) => Expanded(flex: b.flex, child: b)).toList()));

  // Basic pad — normal sized buttons, 5 rows
  Widget _basicPad() => Padding(
    padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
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

  // Scientific pad — compact buttons, tight padding, 8 rows of 5
  Widget _sciPad() => Padding(
    padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
    child: Column(children: [
      _r([
        CalcButton(label: 'sin',   type: BtnType.sci, onTap: () => _press('sin('),  fontSize: 12, compact: true),
        CalcButton(label: 'cos',   type: BtnType.sci, onTap: () => _press('cos('),  fontSize: 12, compact: true),
        CalcButton(label: 'tan',   type: BtnType.sci, onTap: () => _press('tan('),  fontSize: 12, compact: true),
        CalcButton(label: 'log',   type: BtnType.sci, onTap: () => _press('log('),  fontSize: 12, compact: true),
        CalcButton(label: 'ln',    type: BtnType.sci, onTap: () => _press('ln('),   fontSize: 12, compact: true),
      ]),
      _r([
        CalcButton(label: 'sin⁻¹', type: BtnType.sci, onTap: () => _press('asin('), fontSize: 10, compact: true),
        CalcButton(label: 'cos⁻¹', type: BtnType.sci, onTap: () => _press('acos('), fontSize: 10, compact: true),
        CalcButton(label: 'tan⁻¹', type: BtnType.sci, onTap: () => _press('atan('), fontSize: 10, compact: true),
        CalcButton(label: '√',     type: BtnType.sci, onTap: () => _press('sqrt('), fontSize: 14, compact: true),
        CalcButton(label: '∛',     type: BtnType.sci, onTap: () => _press('cbrt('), fontSize: 14, compact: true),
      ]),
      _r([
        CalcButton(label: 'xʸ',  type: BtnType.sci, onTap: () => _press('^'),      fontSize: 12, compact: true),
        CalcButton(label: 'x²',  type: BtnType.sci, onTap: () => _press('^2'),     fontSize: 12, compact: true),
        CalcButton(label: 'π',   type: BtnType.sci, onTap: () => _press('π'),      fontSize: 14, compact: true),
        CalcButton(label: 'e',   type: BtnType.sci, onTap: () => _press('e'),      fontSize: 14, compact: true),
        CalcButton(label: 'n!',  type: BtnType.sci, onTap: () => _press('fact('),  fontSize: 12, compact: true),
      ]),
      _r([
        CalcButton(label: 'AC',  type: BtnType.fn, onTap: _clear,                  fontSize: 13, compact: true),
        CalcButton(label: '⌫',   type: BtnType.fn, onTap: _back,                   fontSize: 14, compact: true),
        CalcButton(label: '(',   type: BtnType.fn, onTap: () => _press('('),       fontSize: 14, compact: true),
        CalcButton(label: ')',   type: BtnType.fn, onTap: () => _press(')'),       fontSize: 14, compact: true),
        CalcButton(label: '÷',   type: BtnType.op, onTap: () => _press('/'),       fontSize: 16, compact: true),
      ]),
      _r([
        CalcButton(label: '7', onTap: () => _press('7'), compact: true),
        CalcButton(label: '8', onTap: () => _press('8'), compact: true),
        CalcButton(label: '9', onTap: () => _press('9'), compact: true),
        CalcButton(label: '×', type: BtnType.op, onTap: () => _press('*'), compact: true),
        CalcButton(label: '%', type: BtnType.fn, onTap: () => setState(() => _engine.percentage()), fontSize: 14, compact: true),
      ]),
      _r([
        CalcButton(label: '4', onTap: () => _press('4'), compact: true),
        CalcButton(label: '5', onTap: () => _press('5'), compact: true),
        CalcButton(label: '6', onTap: () => _press('6'), compact: true),
        CalcButton(label: '−', type: BtnType.op, onTap: () => _press('-'), compact: true),
        CalcButton(label: '+/-', type: BtnType.fn, onTap: () => setState(() => _engine.toggleSign()), fontSize: 11, compact: true),
      ]),
      _r([
        CalcButton(label: '1', onTap: () => _press('1'), compact: true),
        CalcButton(label: '2', onTap: () => _press('2'), compact: true),
        CalcButton(label: '3', onTap: () => _press('3'), compact: true),
        CalcButton(label: '+', type: BtnType.op, onTap: () => _press('+'), compact: true),
        CalcButton(label: '=', type: BtnType.eq, onTap: _eval, compact: true),
      ]),
      _r([
        CalcButton(label: '0',   flex: 2, onTap: () => _press('0'), compact: true),
        CalcButton(label: '.',   onTap: () => _press('.'), compact: true),
        CalcButton(label: 'EXP', type: BtnType.sci, onTap: () => _press('*10^'), fontSize: 10, compact: true),
        CalcButton(label: 'abs', type: BtnType.sci, onTap: () => _press('abs('), fontSize: 11, compact: true),
      ]),
    ]),
  );
}
