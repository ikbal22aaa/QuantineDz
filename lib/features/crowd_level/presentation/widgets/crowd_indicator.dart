import 'package:flutter/material.dart';
import 'package:cantine_universitaire/core/constants/app_colors.dart';

class CrowdIndicator extends StatelessWidget {
  final String status;
  final double percentage;
  final bool showLabel;
  final double height;

  const CrowdIndicator({
    super.key,
    required this.status,
    required this.percentage,
    this.showLabel = true,
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;

    switch (status) {
      case 'empty':
        statusColor = AppColors.crowdEmpty;
        statusText = 'Empty';
        break;
      case 'low':
        statusColor = AppColors.crowdLow;
        statusText = 'Low';
        break;
      case 'medium':
        statusColor = AppColors.crowdMedium;
        statusText = 'Medium';
        break;
      case 'high':
        statusColor = AppColors.crowdHigh;
        statusText = 'High';
        break;
      case 'packed':
        statusColor = AppColors.crowdPacked;
        statusText = 'Packed';
        break;
      default:
        statusColor = AppColors.crowdLow;
        statusText = 'Unknown';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${(percentage * 100).toInt()}%',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        if (showLabel) const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            minHeight: height,
          ),
        ),
      ],
    );
  }
}
