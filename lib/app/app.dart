import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/router.dart';
import 'package:mind_choices_app/app/theme/app_theme.dart';
import 'package:mind_choices_app/core/config/constants.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';

class MindChoicesApp extends ConsumerStatefulWidget {
  const MindChoicesApp({super.key});

  @override
  ConsumerState<MindChoicesApp> createState() => _MindChoicesAppState();
}

class _MindChoicesAppState extends ConsumerState<MindChoicesApp> {
  late final GoRouter _router = createRouter();

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(appLanguageProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
      locale: Locale(language.code),
      supportedLocales: const [
        Locale('en'),
        Locale('uk'),
        Locale('ru'),
        Locale('es'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
