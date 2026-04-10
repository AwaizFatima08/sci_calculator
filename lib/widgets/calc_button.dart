import 'package:flutter/material.dart';

enum BtnType { num, op, fn, eq, sci }

class CalcButton extends StatefulWidget {
  final String label;
  final BtnType type;
  final VoidCallback onTap;
  final int flex;
  final double? fontSize;

  const CalcButton({
    super.key,
    required this.label,
    this.type = BtnType.num,
    required this.onTap,
    this.flex = 1,
    this.fontSize,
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
    _scale = Tween(begin: 1.0, end: 0.92).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _bg {
    switch (widget.type) {
      case BtnType.op:  return const Color(0xFF1565C0);
      case BtnType.fn:  return const Color(0xFF2A2A40);
      case BtnType.eq:  return const Color(0xFF0D47A1);
      case BtnType.sci: return const Color(0xFF1A1A35);
      case BtnType.num: return const Color(0xFF1E1E30);
    }
  }

  Color get _fg {
    switch (widget.type) {
      case BtnType.op:  return Colors.white;
      case BtnType.fn:  return const Color(0xFF90CAF9);
      case BtnType.eq:  return Colors.white;
      case BtnType.sci: return const Color(0xFFCE93D8);
      case BtnType.num: return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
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
              borderRadius: BorderRadius.circular(16),
              border: widget.type == BtnType.sci
                  ? Border.all(
                      color: const Color(0xFF6A0DAD).withOpacity(0.3),
                      width: 0.5)
                  : null,
            ),
            child: Center(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: _fg,
                  fontSize: widget.fontSize ??
                      (widget.type == BtnType.sci ? 13 : 22),
                  fontWeight: widget.type == BtnType.num
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
