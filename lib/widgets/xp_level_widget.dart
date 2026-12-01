import 'package:flutter/material.dart';

class XPLevelWidget extends StatelessWidget {
  final int xp;
  final int level;

  const XPLevelWidget({super.key, required this.xp, required this.level});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star, color: Colors.amber),
        const SizedBox(width: 8),
        Text('Level $level',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 16),
        Text('$xp XP'),
      ],
    );
  }
}
