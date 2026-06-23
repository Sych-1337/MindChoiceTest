import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_persistence.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_cloud_storage.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_service.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_storage.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_portrait_provider.dart';

class HeroinePortraitGenerateCard extends ConsumerWidget {
  const HeroinePortraitGenerateCard({
    super.key,
    required this.heroine,
    required this.strings,
  });

  final Heroine heroine;
  final AppStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGenerating = ref.watch(heroinePortraitGeneratingProvider);

    if (!heroine.canGeneratePortrait) {
      return const SizedBox.shrink();
    }

    return AppSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.blush,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: AppColors.magenta),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.heroinePortraitTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.heroinePortraitSubtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: isGenerating ? strings.heroinePortraitGenerating : strings.heroinePortraitGenerate,
            trailingIcon: Icons.image_outlined,
            onPressed: isGenerating ? null : () => _generate(context, ref),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            strings.heroinePortraitOnceHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialog.showConfirm(
      context,
      title: strings.heroinePortraitConfirmTitle,
      message: strings.heroinePortraitConfirmMessage(heroine.heroineName),
      confirmLabel: strings.heroinePortraitGenerate,
      cancelLabel: strings.commonCancel,
      kind: AppDialogKind.info,
    );
    if (!confirmed || !context.mounted) return;

    ref.read(heroinePortraitGeneratingProvider.notifier).state = true;
    AppDialog.showBlockingProgress(
      context,
      title: strings.heroinePortraitWaitingTitle,
      message: strings.heroinePortraitWaitingMessage(heroine.heroineName),
    );

    try {
      final imageBase64 = await ref.read(heroinePortraitServiceProvider).generatePortrait(heroine);
      final portraitPath = await HeroinePortraitStorage.savePortrait(
        heroineId: heroine.id,
        imageBase64: imageBase64,
      );

      String? storagePath;
      String? storageUri;
      final session = await FirebaseAuthService.ensureSignedIn();
      if (session.canUseFirestore && session.uid != null) {
        final upload = await HeroinePortraitCloudStorage.uploadPortrait(
          authUid: session.uid!,
          heroineId: heroine.id,
          imageBase64: imageBase64,
        );
        storagePath = upload.storagePath;
        storageUri = upload.storageUri;
      }

      final updated = heroine.copyWith(
        portraitLocalPath: portraitPath,
        portraitStoragePath: storagePath,
        portraitStorageUri: storageUri,
        portraitGeneratedAt: DateTime.now(),
      );
      await persistActiveHeroine(ref, updated);

      if (!context.mounted) return;
      AppDialog.hideBlockingProgress(context);
      await AppDialog.showSuccess(
        context,
        title: strings.commonSuccess,
        message: strings.heroinePortraitSuccess(heroine.heroineName),
        confirmLabel: strings.commonOk,
      );
    } on HeroinePortraitException catch (error) {
      if (!context.mounted) return;
      AppDialog.hideBlockingProgress(context);
      await AppDialog.showError(
        context,
        title: strings.commonErrorTitle,
        message: error.message,
        confirmLabel: strings.commonOk,
      );
    } catch (_) {
      if (!context.mounted) return;
      AppDialog.hideBlockingProgress(context);
      await AppDialog.showError(
        context,
        title: strings.commonErrorTitle,
        message: strings.heroinePortraitFailed,
        confirmLabel: strings.commonOk,
      );
    } finally {
      ref.read(heroinePortraitGeneratingProvider.notifier).state = false;
    }
  }
}
