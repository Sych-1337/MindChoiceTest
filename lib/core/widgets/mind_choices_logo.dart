import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/config/constants.dart';

enum MindChoicesLogoSize { small, medium, large, hero }

class MindChoicesLogo extends StatelessWidget {
  const MindChoicesLogo({
    super.key,
    this.size = MindChoicesLogoSize.medium,
    this.showBrandDivider = false,
    this.useAsset = true,
    this.width,
    this.height,
  });

  final MindChoicesLogoSize size;
  final bool showBrandDivider;
  final bool useAsset;
  final double? width;
  final double? height;

  double _resolveHeight(BuildContext context) {
    if (height != null) return height!;
    final compact = MediaQuery.sizeOf(context).height < 740;

    return switch (size) {
      MindChoicesLogoSize.small => 40,
      MindChoicesLogoSize.medium => 52,
      MindChoicesLogoSize.large => 68,
      MindChoicesLogoSize.hero => compact ? 80 : 96,
    };
  }

  double? _resolveWidth(BuildContext context) {
    if (width != null) return width;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (useAsset) {
      return Image.asset(
        AssetPaths.logoMindChoices,
        width: _resolveWidth(context),
        height: _resolveHeight(context),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => _TextLogo(
          size: size,
          showBrandDivider: showBrandDivider,
        ),
      );
    }

    return _TextLogo(size: size, showBrandDivider: showBrandDivider);
  }
}

class _TextLogo extends StatelessWidget {
  const _TextLogo({required this.size, required this.showBrandDivider});

  final MindChoicesLogoSize size;
  final bool showBrandDivider;

  @override
  Widget build(BuildContext context) {
    final fontSize = switch (size) {
      MindChoicesLogoSize.small => 18.0,
      MindChoicesLogoSize.medium => 22.0,
      MindChoicesLogoSize.large => 26.0,
      MindChoicesLogoSize.hero => 28.0,
    };
    final starSize = fontSize * 0.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.auto_awesome, size: starSize, color: AppColors.magenta),
        const SizedBox(height: 4),
        Text(
          AppConstants.appName,
          style: GoogleFonts.playfairDisplay(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
            letterSpacing: 0.3,
          ),
        ),
        if (showBrandDivider) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.auto_awesome, size: starSize * 0.85, color: AppColors.magenta),
              ),
              const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
            ],
          ),
        ],
      ],
    );
  }
}
