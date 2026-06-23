import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';

class AppQuoteCard extends StatelessWidget {
  const AppQuoteCard({
    super.key,
    required this.quote,
    this.label = 'Quote',
    this.backgroundColor,
  });

  final String quote;
  final String label;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: backgroundColor ?? AppColors.blush,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.format_quote_rounded, color: AppColors.magenta, size: 20),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.magenta)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"$quote"',
            style: GoogleFonts.playfairDisplay(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: AppColors.navy,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class AppNarrativeCard extends StatelessWidget {
  const AppNarrativeCard({super.key, required this.text, this.highlight});

  final String text;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: AppColors.surfaceSoft,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: AppColors.magenta),
          const SizedBox(height: 8),
          Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.navy, height: 1.55)),
          if (highlight != null) ...[
            const SizedBox(height: 12),
            Text(
              highlight!,
              style: GoogleFonts.playfairDisplay(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: AppColors.magenta,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
