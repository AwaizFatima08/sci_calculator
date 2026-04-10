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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF12122A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            expression,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4), fontSize: 15),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              display.isEmpty ? '0' : display,
              style: TextStyle(
                color: display == 'Error' ? Colors.redAccent : Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          if (result.isNotEmpty && result != display)
            Text(
              '= $result',
              style: const TextStyle(
                  color: Color(0xFF64B5F6), fontSize: 18),
            ),
        ],
      ),
    );
  }
}
