import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/theme_settings.dart';
import '../providers/theme_provider.dart';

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
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color _bg(ThemeSettings t) {
    final base = switch (widget.type) {
      BtnType.op  => Color(t.operatorButtonColor),
      BtnType.eq  => Color(t.equalButtonColor),
      BtnType.sci => Color(t.scientificButtonColor),
      BtnType.fn  => Colors.white,
      BtnType.num => Color(t.numberButtonColor),
    };
    return base.withValues(alpha: t.buttonOpacity);
  }

  Color _fg(ThemeSettings t) {
    return switch (widget.type) {
      BtnType.op  => Color(t.operatorLabelColor),
      BtnType.fn  => Colors.white,
      BtnType.eq  => Colors.white,
      BtnType.sci => Color(t.scientificLabelColor),
      BtnType.num => Color(t.numberLabelColor),
    };
  }

  BorderRadius _radius(ThemeSettings t) {
    return switch (t.buttonShape) {
      ButtonShape.round    => BorderRadius.circular(100),
      ButtonShape.square   => BorderRadius.circular(4),
      ButtonShape.squircle => BorderRadius.circular(widget.compact ? 10 : 16),
      ButtonShape.pill     => BorderRadius.circular(50),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).current;
    final double pad = widget.compact ? 2 : 4;

    double labelSize;
    if (widget.fontSize != null) {
      labelSize = widget.fontSize! * (theme.fontSize / 18.0);
    } else if (widget.compact) {
      labelSize = (widget.type == BtnType.sci ? 13 : 20) * (theme.fontSize / 18.0);
    } else {
      labelSize = (widget.type == BtnType.sci ? 17 : 28) * (theme.fontSize / 18.0);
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
              color: _bg(theme),
              borderRadius: _radius(theme),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.20), width: 0.5),
            ),
            child: Center(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: _fg(theme),
                  fontSize: labelSize,
                  fontFamily: theme.fontFamily == "Roboto" ? null : theme.fontFamily,
                  fontWeight: FontWeight.w700,
                  shadows: const [
                    Shadow(color: Colors.black45, blurRadius: 3,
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
