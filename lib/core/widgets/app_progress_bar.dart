import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.label,
    this.height = 8,
    this.showPercent = false,
  });

  final double value;
  final String? label;
  final double height;
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).clamp(0, 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null || showPercent)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                if (label != null)
                  Expanded(child: Text(label!, style: Theme.of(context).textTheme.bodySmall)),
                if (showPercent)
                  Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.magenta,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
              ],
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: height,
            backgroundColor: AppColors.border,
            color: AppColors.magenta,
          ),
        ),
      ],
    );
  }
}

class AppCircularProgress extends StatelessWidget {
  const AppCircularProgress({super.key, required this.value, this.size = 56});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).clamp(0, 100).round();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0.0, 1.0),
            strokeWidth: 5,
            backgroundColor: AppColors.border,
            color: AppColors.magenta,
          ),
          Text(
            '$percent%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
