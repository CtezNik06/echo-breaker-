// lib/widgets/segmented_bias_bar.dart
import 'package:flutter/material.dart';
import '../app_theme.dart';

class SegmentedBiasBar extends StatelessWidget {
  final double leftBias;
  final double centerBias;
  final double rightBias;
  final double height;

  const SegmentedBiasBar({
    super.key,
    required this.leftBias,
    required this.centerBias,
    required this.rightBias,
    this.height = 12.0, // A bit thicker to be more tappable
  });

  // Helper to create each segment with a tooltip
  Widget _buildSegment(BuildContext context, double percentage, Color color, String label) {
    if (percentage <= 0) {
      return const SizedBox.shrink(); // Don't render a segment if its percentage is zero
    }
    
    return Tooltip(
      message: '$label: ${(percentage * 100).toStringAsFixed(1)}%',
      child: Expanded(
        flex: (percentage * 100).toInt(),
        child: Container(color: color),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: height,
        color: AppColors.progressTrack, // Background for the bar
        child: Row(
          children: [
            _buildSegment(context, leftBias, AppColors.biasLeft, 'Left'),
            _buildSegment(context, centerBias, AppColors.biasCenter, 'Center'),
            _buildSegment(context, rightBias, AppColors.biasRight, 'Right'),
          ],
        ),
      ),
    );
  }
}