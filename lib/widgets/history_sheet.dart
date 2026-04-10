import 'package:flutter/material.dart';

class HistorySheet extends StatelessWidget {
  final List<String> history;

  const HistorySheet({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 40, height: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(2)),
      ),
      const Text('History',
          style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Expanded(
        child: history.isEmpty
            ? const Center(
                child: Text('No history yet',
                    style: TextStyle(color: Colors.white38)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: history.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white12),
                itemBuilder: (_, i) {
                  final p = history[i].split(' = ');
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(p.first,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 14)),
                        Text(
                          p.length > 1 ? '= ${p.last}' : '',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w300),
                        ),
                      ],
                    ),
                  );
                }),
      ),
    ]);
  }
}
