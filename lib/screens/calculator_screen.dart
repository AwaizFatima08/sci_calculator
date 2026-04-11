import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../engine/calculator_engine.dart';
import '../providers/theme_provider.dart';
import '../models/theme_settings.dart';
import '../widgets/calc_button.dart';
import '../widgets/history_sheet.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorEngine _engine = CalculatorEngine();
  bool _isSci = false;
  bool _showCustomize = false;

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
    final theme = context.watch<ThemeProvider>().current;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background ──────────────────────────────────
          _buildBackground(theme),
          if (theme.backgroundBlur > 0 && theme.backgroundImagePath != null)
            BackdropFilter(
              filter: ImageFilter.blur(
                  sigmaX: theme.backgroundBlur,
                  sigmaY: theme.backgroundBlur),
              child: Container(color: Colors.transparent),
            ),
          Container(color: Colors.black.withValues(alpha: 0.25)),

          // ── Main Calculator UI ───────────────────────────
          SafeArea(
            child: Column(children: [
              _topBar(),
              _displayPanel(),
              const SizedBox(height: 4),
              _modeToggle(),
              const SizedBox(height: 4),
              Expanded(child: _isSci ? _sciPad() : _basicPad()),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: const Text('Created by: Awaiz Fatima',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 11,
                      fontWeight: FontWeight.w400, letterSpacing: 0.5)),
              ),
            ]),
          ),

          // ── Customize Panel (same tree, no bottom sheet) ─
          if (_showCustomize)
            _CustomizeOverlay(
              onClose: () => setState(() => _showCustomize = false),
            ),
        ],
      ),
    );
  }

  Widget _buildBackground(ThemeSettings theme) {
    if (theme.backgroundImagePath != null) {
      final file = File(theme.backgroundImagePath!);
      if (file.existsSync()) return Image.file(file, fit: BoxFit.cover);
    }
    final gradients = [
      const LinearGradient(colors: [Color(0xFF0D0D0D), Color(0xFF1A1A2E)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      const LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      const LinearGradient(colors: [Color(0xFF0F0C29), Color(0xFF302B63),
          Color(0xFF24243E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      const LinearGradient(colors: [Color(0xFFf7971e), Color(0xFFffd200)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      const LinearGradient(colors: [Color(0xFF005C97), Color(0xFF363795)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
    ];
    final idx = theme.backgroundGradientIndex.clamp(0, gradients.length - 1);
    return Container(decoration: BoxDecoration(gradient: gradients[idx]));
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(_engine.expression, textAlign: TextAlign.right, maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
          child: Text(_engine.display.isEmpty ? '0' : _engine.display,
            style: TextStyle(
              color: _engine.display == 'Error' ? Colors.redAccent : Colors.white,
              fontSize: 44, fontWeight: FontWeight.w300)),
        ),
        if (_engine.result.isNotEmpty && _engine.result != _engine.display)
          Text('= ${_engine.result}',
              style: const TextStyle(color: Color(0xFF90CAF9), fontSize: 16)),
      ]),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('CalcCanvas',
          style: TextStyle(color: Colors.white, fontSize: 20,
              fontWeight: FontWeight.w700,
              shadows: [Shadow(color: Colors.black, blurRadius: 8)])),
      Row(children: [
        IconButton(
          icon: Icon(Icons.palette_rounded,
              color: _showCustomize ? Colors.blueAccent : Colors.white),
          onPressed: () => setState(() => _showCustomize = !_showCustomize),
          tooltip: 'Customize',
        ),
        IconButton(icon: const Icon(Icons.history_rounded, color: Colors.white),
            onPressed: _showHistory),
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
            child: Text(_engine.angleMode == AngleMode.deg ? 'DEG' : 'RAD',
                style: const TextStyle(color: Colors.white, fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ]),
    ]),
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
        color: a ? const Color(0xFF1565C0).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: a
            ? Colors.white.withValues(alpha: 0.4)
            : Colors.white.withValues(alpha: 0.2)),
      ),
      child: Text(l, style: TextStyle(color: Colors.white, fontSize: 13,
          fontWeight: a ? FontWeight.w700 : FontWeight.normal)),
    ),
  );

  Widget _r(List<CalcButton> btns) => Expanded(
      child: Row(
          children: btns.map((b) => Expanded(flex: b.flex, child: b)).toList()));

  Widget _basicPad() => Padding(
    padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
    child: Column(children: [
      _r([CalcButton(label: 'AC',  type: BtnType.fn, onTap: _clear),
          CalcButton(label: '+/-', type: BtnType.fn, onTap: () => setState(() => _engine.toggleSign())),
          CalcButton(label: '%',   type: BtnType.fn, onTap: () => setState(() => _engine.percentage())),
          CalcButton(label: '÷',   type: BtnType.op, onTap: () => _press('/'))]),
      _r([CalcButton(label: '7', onTap: () => _press('7')),
          CalcButton(label: '8', onTap: () => _press('8')),
          CalcButton(label: '9', onTap: () => _press('9')),
          CalcButton(label: '×', type: BtnType.op, onTap: () => _press('*'))]),
      _r([CalcButton(label: '4', onTap: () => _press('4')),
          CalcButton(label: '5', onTap: () => _press('5')),
          CalcButton(label: '6', onTap: () => _press('6')),
          CalcButton(label: '−', type: BtnType.op, onTap: () => _press('-'))]),
      _r([CalcButton(label: '1', onTap: () => _press('1')),
          CalcButton(label: '2', onTap: () => _press('2')),
          CalcButton(label: '3', onTap: () => _press('3')),
          CalcButton(label: '+', type: BtnType.op, onTap: () => _press('+'))]),
      _r([CalcButton(label: '0', flex: 2, onTap: () => _press('0')),
          CalcButton(label: '.', onTap: () => _press('.')),
          CalcButton(label: '=', type: BtnType.eq, onTap: _eval)]),
    ]),
  );

  Widget _sciPad() => Padding(
    padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
    child: Column(children: [
      _r([CalcButton(label: 'sin',   type: BtnType.sci, onTap: () => _press('sin('),  fontSize: 12, compact: true),
          CalcButton(label: 'cos',   type: BtnType.sci, onTap: () => _press('cos('),  fontSize: 12, compact: true),
          CalcButton(label: 'tan',   type: BtnType.sci, onTap: () => _press('tan('),  fontSize: 12, compact: true),
          CalcButton(label: 'log',   type: BtnType.sci, onTap: () => _press('log('),  fontSize: 12, compact: true),
          CalcButton(label: 'ln',    type: BtnType.sci, onTap: () => _press('ln('),   fontSize: 12, compact: true)]),
      _r([CalcButton(label: 'sin⁻¹', type: BtnType.sci, onTap: () => _press('asin('), fontSize: 10, compact: true),
          CalcButton(label: 'cos⁻¹', type: BtnType.sci, onTap: () => _press('acos('), fontSize: 10, compact: true),
          CalcButton(label: 'tan⁻¹', type: BtnType.sci, onTap: () => _press('atan('), fontSize: 10, compact: true),
          CalcButton(label: '√',     type: BtnType.sci, onTap: () => _press('sqrt('), fontSize: 14, compact: true),
          CalcButton(label: '∛',     type: BtnType.sci, onTap: () => _press('cbrt('), fontSize: 14, compact: true)]),
      _r([CalcButton(label: 'xʸ',  type: BtnType.sci, onTap: () => _press('^'),     fontSize: 12, compact: true),
          CalcButton(label: 'x²',  type: BtnType.sci, onTap: () => _press('^2'),    fontSize: 12, compact: true),
          CalcButton(label: 'π',   type: BtnType.sci, onTap: () => _press('π'),     fontSize: 14, compact: true),
          CalcButton(label: 'e',   type: BtnType.sci, onTap: () => _press('e'),     fontSize: 14, compact: true),
          CalcButton(label: 'n!',  type: BtnType.sci, onTap: () => _press('fact('), fontSize: 12, compact: true)]),
      _r([CalcButton(label: 'AC',  type: BtnType.fn, onTap: _clear,            fontSize: 13, compact: true),
          CalcButton(label: '⌫',   type: BtnType.fn, onTap: _back,             fontSize: 14, compact: true),
          CalcButton(label: '(',   type: BtnType.fn, onTap: () => _press('('), fontSize: 14, compact: true),
          CalcButton(label: ')',   type: BtnType.fn, onTap: () => _press(')'), fontSize: 14, compact: true),
          CalcButton(label: '÷',   type: BtnType.op, onTap: () => _press('/'), fontSize: 16, compact: true)]),
      _r([CalcButton(label: '7', onTap: () => _press('7'), compact: true),
          CalcButton(label: '8', onTap: () => _press('8'), compact: true),
          CalcButton(label: '9', onTap: () => _press('9'), compact: true),
          CalcButton(label: '×', type: BtnType.op, onTap: () => _press('*'), compact: true),
          CalcButton(label: '%', type: BtnType.fn, onTap: () => setState(() => _engine.percentage()), fontSize: 14, compact: true)]),
      _r([CalcButton(label: '4', onTap: () => _press('4'), compact: true),
          CalcButton(label: '5', onTap: () => _press('5'), compact: true),
          CalcButton(label: '6', onTap: () => _press('6'), compact: true),
          CalcButton(label: '−', type: BtnType.op, onTap: () => _press('-'), compact: true),
          CalcButton(label: '+/-', type: BtnType.fn, onTap: () => setState(() => _engine.toggleSign()), fontSize: 11, compact: true)]),
      _r([CalcButton(label: '1', onTap: () => _press('1'), compact: true),
          CalcButton(label: '2', onTap: () => _press('2'), compact: true),
          CalcButton(label: '3', onTap: () => _press('3'), compact: true),
          CalcButton(label: '+', type: BtnType.op, onTap: () => _press('+'), compact: true),
          CalcButton(label: '=', type: BtnType.eq, onTap: _eval, compact: true)]),
      _r([CalcButton(label: '0',   flex: 2, onTap: () => _press('0'), compact: true),
          CalcButton(label: '.',   onTap: () => _press('.'), compact: true),
          CalcButton(label: 'EXP', type: BtnType.sci, onTap: () => _press('*10^'), fontSize: 10, compact: true),
          CalcButton(label: 'abs', type: BtnType.sci, onTap: () => _press('abs('), fontSize: 11, compact: true)]),
    ]),
  );
}

// ── Customize Overlay (same widget tree as main screen) ───────────────────────

class _CustomizeOverlay extends StatefulWidget {
  final VoidCallback onClose;
  const _CustomizeOverlay({required this.onClose});
  @override
  State<_CustomizeOverlay> createState() => _CustomizeOverlayState();
}

class _CustomizeOverlayState extends State<_CustomizeOverlay> {
  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final t  = tp.current;

    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onClose,
        child: Container(
          color: Colors.black.withValues(alpha: 0.5),
          child: GestureDetector(
            onTap: () {}, // prevent closing when tapping inside panel
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.82,
                decoration: const BoxDecoration(
                  color: Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(children: [
                  // Handle
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Container(width: 40, height: 4,
                        decoration: BoxDecoration(color: Colors.white30,
                            borderRadius: BorderRadius.circular(2))),
                  ),
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Customize CalcCanvas',
                            style: TextStyle(color: Colors.white, fontSize: 18,
                                fontWeight: FontWeight.w700)),
                        GestureDetector(
                          onTap: widget.onClose,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                                color: Colors.blueAccent,
                                borderRadius: BorderRadius.circular(20)),
                            child: const Text('Done',
                                style: TextStyle(color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Scrollable content
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                      children: [

                        // ── Background ──────────────────────
                        _sectionTitle('Background'),
                        Row(children: [
                          _actionBtn(
                            icon: Icons.photo_library_rounded,
                            label: 'Pick from Gallery',
                            onTap: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                  source: ImageSource.gallery);
                              if (picked != null && mounted) {
                                tp.setBackgroundImage(picked.path);
                              }
                            },
                          ),
                          const SizedBox(width: 10),
                          if (t.backgroundImagePath != null)
                            _actionBtn(
                              icon: Icons.hide_image_rounded,
                              label: 'Remove',
                              onTap: () => tp.setBackgroundImage(null),
                              color: Colors.redAccent,
                            ),
                        ]),
                        const SizedBox(height: 12),
                        if (t.backgroundImagePath == null) ...[
                          const Text('Gradient Preset',
                              style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 8),
                          _gradientPicker(tp, t),
                          const SizedBox(height: 12),
                        ],
                        if (t.backgroundImagePath != null) ...[
                          Text('Blur: ${t.backgroundBlur.toStringAsFixed(1)}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13)),
                          Slider(
                              value: t.backgroundBlur, min: 0, max: 20,
                              activeColor: Colors.blueAccent,
                              onChanged: (v) => tp.setBlur(v)),
                        ],

                        // ── Button Shape ─────────────────────
                        _sectionTitle('Button Shape'),
                        _shapePicker(tp, t),
                        const SizedBox(height: 16),

                        // ── Opacity ───────────────────────────
                        Text('Button Opacity: ${(t.buttonOpacity * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        Slider(
                            value: t.buttonOpacity, min: 0.1, max: 1.0,
                            activeColor: Colors.blueAccent,
                            onChanged: (v) => tp.setButtonOpacity(v)),

                        // ── Font Size ─────────────────────────
                        Text('Font Size: ${t.fontSize.toStringAsFixed(0)}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        Slider(
                            value: t.fontSize, min: 12, max: 28,
                            activeColor: Colors.blueAccent,
                            onChanged: (v) => tp.setFontSize(v)),

                        // ── Font Family ───────────────────────
                        _sectionTitle('Font'),
                        _fontPicker(tp, t),
                        const SizedBox(height: 16),

                        // ── Button Colors ─────────────────────
                        _sectionTitle('Button Colors'),
                        _colorRow('Numbers',    t.numberButtonColorValue,
                                (c) => tp.setNumberButtonColor(c)),
                        _colorRow('Operators',  t.operatorButtonColorValue,
                                (c) => tp.setOperatorButtonColor(c)),
                        _colorRow('Scientific', t.scientificButtonColorValue,
                                (c) => tp.setScientificButtonColor(c)),
                        _colorRow('Equal',      t.equalButtonColorValue,
                                (c) => tp.setEqualButtonColor(c)),
                        const SizedBox(height: 16),

                        // ── Label Colors ──────────────────────
                        _sectionTitle('Label Colors'),
                        _colorRow('Number Labels',    t.numberLabelColorValue,
                                (c) => tp.setNumberLabelColor(c)),
                        _colorRow('Operator Labels',  t.operatorLabelColorValue,
                                (c) => tp.setOperatorLabelColor(c)),
                        _colorRow('Scientific Labels',t.scientificLabelColorValue,
                                (c) => tp.setScientificLabelColor(c)),
                        const SizedBox(height: 16),

                        // ── Presets ───────────────────────────
                        _sectionTitle('Presets'),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: tp.builtInPresets.map((p) =>
                            GestureDetector(
                              onTap: () => tp.applyPreset(p),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: t.themeName == p.themeName
                                      ? Colors.blueAccent.withValues(alpha: 0.4)
                                      : Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: t.themeName == p.themeName
                                        ? Colors.blueAccent : Colors.white24,
                                  ),
                                ),
                                child: Text(p.themeName,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ),
                            ),
                          ).toList(),
                        ),
                        const SizedBox(height: 20),

                        // ── Apply & Close ─────────────────────
                        GestureDetector(
                          onTap: widget.onClose,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                                color: Colors.blueAccent,
                                borderRadius: BorderRadius.circular(16)),
                            child: const Center(
                              child: Text('Apply & Close',
                                  style: TextStyle(color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Text(t, style: const TextStyle(color: Colors.white54, fontSize: 12,
        fontWeight: FontWeight.w600, letterSpacing: 1.2)),
  );

  Widget _actionBtn({required IconData icon, required String label,
      required VoidCallback onTap, Color color = Colors.blueAccent}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 13)),
        ]),
      ),
    );

  Widget _gradientPicker(ThemeProvider tp, ThemeSettings t) {
    final colors = [
      [const Color(0xFF0D0D0D), const Color(0xFF1A1A2E)],
      [const Color(0xFF1A1A2E), const Color(0xFF16213E)],
      [const Color(0xFF0F0C29), const Color(0xFF302B63)],
      [const Color(0xFFf7971e), const Color(0xFFffd200)],
      [const Color(0xFF005C97), const Color(0xFF363795)],
    ];
    return Row(children: List.generate(5, (i) => GestureDetector(
      onTap: () { tp.updateTheme(t..backgroundGradientIndex = i); },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        width: 44, height: 44,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors[i],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: t.backgroundGradientIndex == i
                  ? Colors.white : Colors.white24,
              width: t.backgroundGradientIndex == i ? 2 : 1)),
        child: t.backgroundGradientIndex == i
            ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
      ),
    )));
  }

  Widget _shapePicker(ThemeProvider tp, ThemeSettings t) {
    final shapes = ['Round', 'Square', 'Squircle', 'Pill'];
    final icons  = [Icons.circle_outlined, Icons.crop_square_rounded,
        Icons.rounded_corner, Icons.panorama_fish_eye_rounded];
    return Row(children: List.generate(4, (i) => GestureDetector(
      onTap: () => tp.setButtonShape(i),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: t.buttonShapeIndex == i
              ? Colors.blueAccent.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: t.buttonShapeIndex == i
              ? Colors.blueAccent : Colors.white24)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icons[i], color: Colors.white70, size: 20),
          const SizedBox(height: 4),
          Text(shapes[i],
              style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ]),
      ),
    )));
  }

  Widget _fontPicker(ThemeProvider tp, ThemeSettings t) {
    final fonts = ['Roboto', 'Serif', 'Monospace'];
    return Wrap(spacing: 8, children: fonts.map((f) => GestureDetector(
      onTap: () => tp.setFontFamily(f),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: t.fontFamily == f
              ? Colors.blueAccent.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: t.fontFamily == f
              ? Colors.blueAccent : Colors.white24)),
        child: Text(f, style: TextStyle(
            color: Colors.white, fontSize: 13, fontFamily: f)),
      ),
    )).toList());
  }

  Widget _colorRow(String label, Color current, Function(Color) onChanged) {
    final palette = [
      Colors.white, Colors.blueAccent, Colors.blue.shade800,
      Colors.orange, Colors.green, Colors.purple,
      Colors.red, Colors.teal, Colors.pink,
      Colors.amber, Colors.cyan, Colors.indigo,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6,
          children: palette.map((c) => GestureDetector(
            onTap: () => onChanged(c),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: c, shape: BoxShape.circle,
                border: Border.all(
                    color: current.value == c.value
                        ? Colors.white : Colors.white24,
                    width: current.value == c.value ? 2.5 : 1)),
            ),
          )).toList()),
      ]),
    );
  }
}
