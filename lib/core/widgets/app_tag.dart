import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';

enum AppTagVariant { rose, lavender, blue, green }

class AppTagData {
  const AppTagData({required this.label, this.icon, this.variant = AppTagVariant.rose});

  final String label;
  final IconData? icon;
  final AppTagVariant variant;
}

class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.data});

  final AppTagData data;

  Color get _background {
    return switch (data.variant) {
      AppTagVariant.rose => AppColors.rose,
      AppTagVariant.lavender => AppColors.lavender,
      AppTagVariant.blue => const Color(0xFFE3EDF7),
      AppTagVariant.green => AppColors.greenSoft,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (data.icon != null) ...[
            Icon(data.icon, size: 14, color: AppColors.navy),
            const SizedBox(width: 4),
          ],
          Text(
            data.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
