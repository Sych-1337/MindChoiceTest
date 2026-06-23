import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_cloud_storage.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_storage.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Shows the generated portrait when available, otherwise the story-world artwork.
class HeroinePortraitArtwork extends ConsumerStatefulWidget {
  const HeroinePortraitArtwork({
    super.key,
    required this.heroine,
    this.height = 200,
    this.width,
    this.aspectRatio,
    this.borderRadius = 20,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.face_3_outlined,
    this.elevated = false,
  });

  final Heroine heroine;
  final double height;
  final double? width;
  final double? aspectRatio;
  final double borderRadius;
  final BoxFit fit;
  final IconData fallbackIcon;
  final bool elevated;

  @override
  ConsumerState<HeroinePortraitArtwork> createState() => _HeroinePortraitArtworkState();
}

class _HeroinePortraitArtworkState extends ConsumerState<HeroinePortraitArtwork> {
  Uint8List? _memoryBytes;
  String? _networkUrl;
  bool _loadingRemote = false;

  @override
  void initState() {
    super.initState();
    _resolvePortrait();
  }

  @override
  void didUpdateWidget(covariant HeroinePortraitArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.heroine.id != widget.heroine.id ||
        oldWidget.heroine.portraitLocalPath != widget.heroine.portraitLocalPath ||
        oldWidget.heroine.portraitStoragePath != widget.heroine.portraitStoragePath ||
        oldWidget.heroine.portraitStorageUri != widget.heroine.portraitStorageUri ||
        oldWidget.heroine.portraitGeneratedAt != widget.heroine.portraitGeneratedAt) {
      _resolvePortrait();
    }
  }

  bool _hasCloudPortraitTarget(String? authUid) {
    final storagePath = HeroinePortraitCloudStorage.resolveStoragePath(
      heroine: widget.heroine,
      authUid: authUid,
    );
    final storageUri = widget.heroine.portraitStorageUri;
    return (storagePath != null && storagePath.isNotEmpty) ||
        (storageUri != null && storageUri.isNotEmpty);
  }

  Future<void> _resolvePortrait() async {
    final localPath = HeroinePortraitStorage.resolveDisplayPath(widget.heroine.portraitLocalPath);
    if (localPath != null) {
      if (mounted) {
        setState(() {
          _memoryBytes = null;
          _networkUrl = null;
          _loadingRemote = false;
        });
      }
      return;
    }

    final authUid = await HeroinePortraitCloudStorage.waitForAuthUid();
    if (!_hasCloudPortraitTarget(authUid)) {
      if (mounted) {
        setState(() {
          _memoryBytes = null;
          _networkUrl = null;
          _loadingRemote = false;
        });
      }
      return;
    }

    if (mounted) setState(() => _loadingRemote = true);

    try {
      final source = await HeroinePortraitCloudStorage.loadPortraitForDisplay(
        heroine: widget.heroine,
        authUid: authUid,
      );

      if (!mounted) return;
      setState(() {
        _memoryBytes = source.bytes;
        _networkUrl = source.downloadUrl;
        _loadingRemote = false;
      });
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('HeroinePortraitArtwork: portrait load failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      if (!mounted) return;
      setState(() {
        _memoryBytes = null;
        _networkUrl = null;
        _loadingRemote = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(firebaseAuthSessionProvider, (previous, next) {
      if (previous?.uid != next?.uid) {
        _resolvePortrait();
      }
    });

    final portraitPath = HeroinePortraitStorage.resolveDisplayPath(widget.heroine.portraitLocalPath);
    final hasPortrait = portraitPath != null || _memoryBytes != null || _networkUrl != null;

    if (_loadingRemote && !hasPortrait) {
      return SizedBox(
        height: widget.height,
        width: widget.width,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return AppArtwork(
      assetPath: widget.heroine.artworkAsset,
      filePath: portraitPath,
      memoryBytes: _memoryBytes,
      networkUrl: _networkUrl,
      height: widget.height,
      width: widget.width,
      aspectRatio: widget.aspectRatio,
      borderRadius: widget.borderRadius,
      fit: widget.fit,
      fallbackIcon: widget.fallbackIcon,
      fallbackLabel: widget.heroine.heroineName,
      elevated: widget.elevated,
    );
  }
}
