import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/utils/recovery_code.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/features/bootstrap/data/bootstrap_service.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

Future<void> showRecoveryCodeSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => const _RecoveryCodeSheet(),
  );
}

class _RecoveryCodeSheet extends ConsumerStatefulWidget {
  const _RecoveryCodeSheet();

  @override
  ConsumerState<_RecoveryCodeSheet> createState() => _RecoveryCodeSheetState();
}

class _RecoveryCodeSheetState extends ConsumerState<_RecoveryCodeSheet> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = ref.read(appStringsProvider);
    final code = RecoveryCode.normalize(_controller.text);
    if (code == null) {
      setState(() => _error = s.recoveryInvalidCode);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await ref.read(recoveryServiceProvider).attemptRestore(code);
      if (!mounted) return;

      switch (result.status) {
        case RecoveryStatus.restored:
          final heroine = result.heroine!;
          final session = await FirebaseAuthService.ensureSignedIn();
          ref.read(firebaseAuthSessionProvider.notifier).state = session;
          ref.read(activeHeroineProvider.notifier).state = heroine;
          if (result.profile != null) {
            ref.read(userProfileProvider.notifier).state = result.profile;
          }
          final saved = ref.read(savedHeroinesProvider);
          ref.read(savedHeroinesProvider.notifier).state = [
            heroine,
            ...saved.where((h) => h.id != heroine.id),
          ];
          final storySession = await ref.read(storyRepositoryProvider).getLatestSession(heroine.id);
          if (storySession != null) {
            ref.read(storyPlayProvider.notifier).hydrateFromSession(storySession);
          }
          await ref.read(onboardingStoreProvider).markCompleted();
          if (!mounted) return;
          Navigator.pop(context);
          if (!mounted) return;
          context.go('/home');
        case RecoveryStatus.notFound:
          setState(() => _error = s.recoveryCodeNotFound);
        case RecoveryStatus.notAuthenticated:
          setState(() => _error = s.recoverySignInNotReady);
        case RecoveryStatus.noHeroineSaved:
          setState(() => _error = s.recoveryNoHeroine);
        case RecoveryStatus.serverUnavailable:
          setState(() => _error = s.recoveryServiceUnreachable);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = s.recoveryVerifyFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, bottomInset + AppSpacing.lg),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              s.recoveryTitle,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.recoverySubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.characters,
              maxLength: RecoveryCode.length,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    letterSpacing: 6,
                    fontWeight: FontWeight.w700,
                  ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                _RecoveryCodeFormatter(),
              ],
              decoration: InputDecoration(
                hintText: s.recoveryPlaceholder,
                counterText: '',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.magenta, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              ),
              onSubmitted: (_) => _loading ? null : _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppSurfaceCard(
                backgroundColor: AppColors.blush.withValues(alpha: 0.45),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.magenta, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _error!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.navy,
                              height: 1.35,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: _loading ? s.recoveryRestoring : s.recoveryRestoreHeroine,
              isLoading: _loading,
              onPressed: _loading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecoveryCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return TextEditingValue(
      text: text.length > RecoveryCode.length ? text.substring(0, RecoveryCode.length) : text,
      selection: TextSelection.collapsed(offset: text.length.clamp(0, RecoveryCode.length)),
    );
  }
}
