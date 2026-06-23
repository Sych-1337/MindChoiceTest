import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/session_reset.dart';
import 'package:mind_choices_app/features/privacy/data/user_data_export_service.dart';
import 'package:mind_choices_app/features/settings/presentation/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final language = ref.watch(appLanguageProvider);

    return AppScaffold(
      showBackButton: true,
      title: s.settingsTitle,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        children: [
          Text(
            s.settingsSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          _SettingsGroup(
            icon: Icons.notifications_none_rounded,
            title: s.settingsNotifications,
            subtitle: s.settingsNotificationsSubtitle,
            children: [
              _ToggleTile(
                title: s.settingsGameReminders,
                subtitle: s.settingsGameRemindersSubtitle,
                value: settings.gameReminders,
                onChanged: notifier.toggleGameReminders,
              ),
              _ToggleTile(
                title: s.settingsDailyReflection,
                subtitle: s.settingsDailyReflectionSubtitle,
                value: settings.dailyReflection,
                onChanged: notifier.toggleDailyReflection,
              ),
              _ToggleTile(
                title: s.settingsNewReleases,
                subtitle: s.settingsNewReleasesSubtitle,
                value: settings.newReleases,
                onChanged: notifier.toggleNewReleases,
              ),
            ],
          ),
          _SettingsGroup(
            icon: Icons.tune_rounded,
            title: s.settingsPreferences,
            subtitle: s.settingsPreferencesSubtitle,
            children: [
              _ValueTile(
                title: s.settingsLanguage,
                value: language.nativeLabel,
                onTap: () => _pickLanguage(context, ref),
              ),
              _LinkTile(
                title: s.settingsRestartOnboarding,
                onTap: () => _restartOnboarding(context, ref),
              ),
              _ValueTile(title: s.settingsTheme, value: s.settingsThemeValue),
              _ValueTile(title: s.settingsStoryTone, value: s.settingsStoryToneValue),
            ],
          ),
          _SettingsGroup(
            icon: Icons.shield_outlined,
            title: s.settingsPrivacy,
            subtitle: s.settingsPrivacySubtitle,
            children: [
              _LinkTile(
                title: s.settingsHowDataUsed,
                onTap: () => context.push('/settings/privacy-data'),
              ),
              _ToggleTile(
                title: s.settingsAnonymousMode,
                subtitle: s.settingsAnonymousModeSubtitle,
                value: true,
                onChanged: (_) {},
              ),
              _LinkTile(
                title: s.settingsDownloadData,
                onTap: () => _downloadData(context, ref),
              ),
              _LinkTile(
                title: s.settingsDeleteData,
                onTap: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          _SettingsGroup(
            icon: Icons.auto_awesome,
            title: s.settingsAiPersonalization,
            subtitle: s.settingsAiPersonalizationSubtitle,
            children: [
              _ToggleTile(
                title: s.settingsPersonalizedSuggestions,
                subtitle: s.settingsPersonalizedSuggestionsSubtitle,
                value: settings.personalizedSuggestions,
                onChanged: notifier.togglePersonalizedSuggestions,
              ),
            ],
          ),
          _SettingsGroup(
            icon: Icons.headset_mic_outlined,
            title: s.settingsSupport,
            subtitle: s.settingsSupportSubtitle,
            children: [
              _LinkTile(title: s.settingsHelpCenter, onTap: () {}),
              _LinkTile(title: s.settingsContactSupport, onTap: () {}),
              _LinkTile(title: s.settingsPrivacyPolicy, onTap: () => context.push('/settings/privacy-data')),
              _LinkTile(title: s.settingsTerms, onTap: () {}),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 16, color: AppColors.magenta),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  s.settingsDataSecure,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final s = ref.read(appStringsProvider);
    final current = ref.read(appLanguageProvider);
    final selected = await AppDialog.showLanguagePicker(
      context,
      title: s.settingsAppLanguage,
      current: current,
      cancelLabel: s.commonCancel,
    );
    if (selected == null || selected == current || !context.mounted) return;
    await setAppLanguage(ref, selected);
  }

  Future<void> _downloadData(BuildContext context, WidgetRef ref) async {
    final s = ref.read(appStringsProvider);
    final json = UserDataExportService().buildPrettyJson(ref);
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;
    await AppDialog.showSuccess(
      context,
      title: s.settingsDataCopied,
      message: s.settingsDownloadDataMessage,
      confirmLabel: s.commonOk,
    );
  }

  Future<void> _restartOnboarding(BuildContext context, WidgetRef ref) async {
    final s = ref.read(appStringsProvider);
    await _runSessionReset(
      context,
      ref,
      title: s.settingsRestartOnboarding,
      message: s.settingsRestartOnboardingMessage,
      confirmLabel: s.settingsRestartOnboardingConfirm,
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final s = ref.read(appStringsProvider);
    await _runSessionReset(
      context,
      ref,
      title: s.settingsDeleteData,
      message: s.settingsDeleteDataMessage,
      confirmLabel: s.commonIUnderstand,
    );
  }

  Future<void> _runSessionReset(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final s = ref.read(appStringsProvider);
    final confirmed = await AppDialog.showConfirm(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: s.commonCancel,
      kind: AppDialogKind.warning,
    );
    if (!confirmed || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: AppColors.magenta),
      ),
    );

    try {
      await resetAppSession(ref);
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        context.go('/bootstrap?g=${DateTime.now().millisecondsSinceEpoch}');
      }
    } catch (_) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.settingsResetFailed,
        confirmLabel: s.commonOk,
      );
    }
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AppSurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.magenta),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.auto_awesome, size: 14, color: AppColors.magenta),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      value: value,
      activeThumbColor: AppColors.magenta,
      onChanged: onChanged,
    );
  }
}

class _ValueTile extends StatelessWidget {
  const _ValueTile({required this.title, required this.value, this.onTap});

  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
          const Icon(Icons.chevron_right, color: AppColors.magenta, size: 20),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: AppColors.magenta, size: 20),
      onTap: onTap,
    );
  }
}
