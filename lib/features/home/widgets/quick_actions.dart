import 'package:flutter/material.dart';

import '../../../core/constants.dart';

/// A horizontal row of quick action buttons for the home screen.
class QuickActions extends StatelessWidget {
  final VoidCallback onAdd;
  final VoidCallback onInsights;
  final VoidCallback onSetLimit;

  const QuickActions({
    super.key,
    required this.onAdd,
    required this.onInsights,
    required this.onSetLimit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onInsights,
            icon: const Icon(Icons.pie_chart_outline),
            label: const Text('Insights'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onSetLimit,
            icon: const Icon(Icons.settings),
            label: const Text('Limit'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
            ),
          ),
        ),
      ],
    );
  }
}