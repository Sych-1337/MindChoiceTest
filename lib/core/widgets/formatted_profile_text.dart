import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';

/// Splits heroine profile copy into readable paragraphs for UI rendering.
abstract final class ProfileTextFormatter {
  static List<String> paragraphsFrom(String raw) {
    final normalized = raw.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return const [];

    if (normalized.contains('\n\n')) {
      return normalized
          .split(RegExp(r'\n{2,}'))
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList();
    }

    if (normalized.contains('\n')) {
      return normalized
          .split('\n')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .toList();
    }

    final sentences = normalized
        .split(RegExp(r'(?<=[.!?…])\s+'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    if (sentences.length <= 2) return [normalized];

    final paragraphs = <String>[];
    for (var index = 0; index < sentences.length; index += 2) {
      final end = (index + 2).clamp(0, sentences.length);
      paragraphs.add(sentences.sublist(index, end).join(' '));
    }
    return paragraphs;
  }
}

class FormattedProfileText extends StatelessWidget {
  const FormattedProfileText({
    super.key,
    required this.text,
    this.emphasizeFirst = true,
  });

  final String text;
  final bool emphasizeFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paragraphs = ProfileTextFormatter.paragraphsFrom(text);
    if (paragraphs.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < paragraphs.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
          Text(
            paragraphs[index],
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.55,
              fontWeight: emphasizeFirst && index == 0 ? FontWeight.w500 : FontWeight.w400,
              color: emphasizeFirst && index == 0 ? AppColors.navySoft : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
