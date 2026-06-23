import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.showBackButton = false,
    this.actions,
    this.bottom,
    this.showLogo = false,
  });

  final Widget body;
  final String? title;
  final bool showBackButton;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: title == null && !showBackButton,
      appBar: title == null && !showBackButton
          ? null
          : AppBar(
              title: title != null ? Text(title!) : null,
              centerTitle: true,
              leading: showBackButton ? const AppBackButton() : null,
              actions: actions,
            ),
      body: AppPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: body,
            ),
          ),
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }
}
