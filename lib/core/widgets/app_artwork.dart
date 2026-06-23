import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/core/platform/platform_local_file.dart';
import 'package:mind_choices_app/core/widgets/local_file_image.dart';

class AppArtwork extends StatelessWidget {
  const AppArtwork({
    super.key,
    this.assetPath,
    this.filePath,
    this.networkUrl,
    this.memoryBytes,
    this.height = 200,
    this.width,
    this.aspectRatio,
    this.borderRadius = 20,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.auto_stories_outlined,
    this.fallbackLabel,
    this.elevated = false,
  }) : assert(
          assetPath != null ||
              filePath != null ||
              networkUrl != null ||
              memoryBytes != null,
          'Provide assetPath, filePath, networkUrl, or memoryBytes',
        );

  final String? assetPath;
  final String? filePath;
  final String? networkUrl;
  final Uint8List? memoryBytes;
  final double height;
  final double? width;
  final double? aspectRatio;
  final double borderRadius;
  final BoxFit fit;
  final IconData fallbackIcon;
  final String? fallbackLabel;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: aspectRatio != null
          ? AspectRatio(
              aspectRatio: aspectRatio!,
              child: _buildImage(),
            )
          : SizedBox(
              height: height,
              width: width ?? double.infinity,
              child: _buildImage(),
            ),
    );

    if (!elevated) return image;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: image,
    );
  }

  Widget _buildImage() {
    final bytes = memoryBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _buildNetworkLocalOrAsset(),
      );
    }
    return _buildNetworkLocalOrAsset();
  }

  Widget _buildNetworkLocalOrAsset() {
    final remoteUrl = networkUrl;
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      return Image.network(
        remoteUrl,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildLocalOrAsset(),
      );
    }
    return _buildLocalOrAsset();
  }

  Widget _buildLocalOrAsset() {
    final localPath = filePath;
    if (platformLocalFileExists(localPath)) {
      final localImage = buildLocalFileImage(
        path: localPath!,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildAssetOrFallback(),
      );
      if (localImage != null) return localImage;
    }
    return _buildAssetOrFallback();
  }

  Widget _buildAssetOrFallback() {
    final path = assetPath;
    if (path == null || path.isEmpty) {
      return _GradientFallback(
        icon: fallbackIcon,
        label: fallbackLabel,
      );
    }
    return Image.asset(
      path,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => _GradientFallback(
        icon: fallbackIcon,
        label: fallbackLabel,
      ),
    );
  }
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback({required this.icon, this.label});

  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blush, AppColors.lavender, AppColors.rose],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: AppColors.navySoft.withValues(alpha: 0.7)),
            if (label != null) ...[
              const SizedBox(height: 8),
              Text(
                label!,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
