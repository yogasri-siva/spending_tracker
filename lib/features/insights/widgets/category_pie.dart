import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/constants.dart';

/// Draws a pie chart for category totals using fl_chart.
class CategoryPie extends StatelessWidget {
  final Map<String, double> data;

  const CategoryPie({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0.0, (sum, e) => sum + e);
    final sections = <PieChartSectionData>[];
    data.forEach((category, value) {
      final percentage = total == 0 ? 0.0 : value / total;
      final colour = AppColors.categoryColors[category] ?? AppColors.accent;
      sections.add(PieChartSectionData(
        value: value,
        title:
            '${(percentage * 100).toStringAsFixed(0)}%',
        color: colour,
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ));
    });
    return PieChart(
      PieChartData(
        sections: sections,
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        borderData: FlBorderData(show: false),
      ),
    );
  }
}