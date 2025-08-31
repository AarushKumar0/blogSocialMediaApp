import 'package:flutter/material.dart';
import '../core/utils.dart';


class StatBadge extends StatelessWidget {
  final IconData icon;
  final num count;
  final String label;
  const StatBadge({super.key, required this.icon, required this.count, required this.label});


  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.outline),
        const SizedBox(width: 6),
        Text('${shortCount(count)} $label', style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline)),
      ],
    );
  }
}



