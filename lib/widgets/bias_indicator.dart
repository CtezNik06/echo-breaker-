// lib/widgets/bias_indicator.dart
import 'package:flutter/material.dart';
import '../app_theme.dart';

class BiasIndicator extends StatelessWidget {
  final String label;
  final double percentage;
  final Color color;
  final bool isCondensed; // Use for the smaller version on cards

  const BiasIndicator({
    super.key,
    required this.label,
    required this.percentage,
    required this.color,
    this.isCondensed = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percentageText = '${(percentage * 100).toStringAsFixed(1)}%';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: textTheme.bodyMedium),
            Text(percentageText, style: textTheme.bodyMedium),
          ],
        ),
        if (!isCondensed) const SizedBox(height: 6),
        if (isCondensed) const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: AppColors.progressTrack,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: isCondensed ? 6 : 8,
          ),
        ),
      ],
    );
  }
}