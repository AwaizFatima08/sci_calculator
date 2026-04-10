import 'package:flutter/material.dart';

enum BtnType { num, op, fn, eq, sci }

class CalcButton extends StatefulWidget {
  final String label;
  final BtnType type;
  final VoidCallback onTap;
  final int flex;
  final double? fontSize;
  final bool compact;

  const CalcButton({
    super.key,
    required this.label,
    this.type = BtnType.num,
    required this.onTap,
    this.flex = 1,
    this.fontSize,
    this.compact = false,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 80));
    _scale = Tween(begin: 1.0, end: 0.92)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Color get _bg {
    switch (widget.type) {
      case BtnType.op:  return const Color(0xFF1565C0).withValues(alpha: 0.75);
      case BtnType.fn:  return Colors.white.withValues(alpha: 0.15);
      case BtnType.eq:  return const Color(0xFF0D47A1).withValues(alpha: 0.85);
      case BtnType.sci: return Colors.white.withValues(alpha: 0.12);
      case BtnType.num: return Colors.white.withValues(alpha: 0.13);
    }
  }

  Color get _fg {
    switch (widget.type) {
      case BtnType.op:  return const Color(0xFF0D1B2A);
      case BtnType.fn:  return const Color(0xFF0A1628);
      case BtnType.eq:  return const Color(0xFF0D1B2A);
      case BtnType.sci: return const Color(0xFF1A0A2E);
      case BtnType.num: return const Color(0xFF0D0D1A);
    }
  }

  Border get _border => Border.all(
      color: Colors.white.withValues(alpha: 0.20), width: 0.5);

  @override
  Widget build(BuildContext context) {
    // compact mode: tighter padding, smaller radius, smaller font
    final double radius = widget.compact ? 10 : 16;
    final double pad    = widget.compact ? 2  : 4;

    double labelSize;
    if (widget.fontSize != null) {
      labelSize = widget.fontSize!;
    } else if (widget.compact) {
      labelSize = widget.type == BtnType.sci ? 13 : 20;
    } else {
      labelSize = widget.type == BtnType.sci ? 17 : 28;
    }

    return Padding(
      padding: EdgeInsets.all(pad),
      child: ScaleTransition(
        scale: _scale,
        child: GestureDetector(
          onTap: () {
            _ctrl.forward().then((_) => _ctrl.reverse());
            widget.onTap();
          },
          child: Container(
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(radius),
              border: _border,
            ),
            child: Center(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: _fg,
                  fontSize: labelSize,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(color: Colors.white30, blurRadius: 2,
                        offset: Offset(0, 1)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
