import 'package:flutter/material.dart';

class DisplayPanel extends StatelessWidget {
  final String expression, display, result;

  const DisplayPanel({
    super.key,
    required this.expression,
    required this.display,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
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
            expression,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              display.isEmpty ? '0' : display,
              style: TextStyle(
                color: display == 'Error' ? Colors.redAccent : Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          if (result.isNotEmpty && result != display)
            Text(
              '= $result',
              style: const TextStyle(
                  color: Color(0xFF90CAF9), fontSize: 16),
            ),
        ],
      ),
    );
  }
}
