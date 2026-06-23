import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.magenta,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 20),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

class SparkleLoading extends StatefulWidget {
  const SparkleLoading({super.key});

  @override
  State<SparkleLoading> createState() => _SparkleLoadingState();
}

class _SparkleLoadingState extends State<SparkleLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.magenta.withValues(alpha: 0.15 + _controller.value * 0.1),
                AppColors.lavender.withValues(alpha: 0.2),
                AppColors.background,
              ],
            ),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(
            Icons.auto_awesome,
            size: 48,
            color: AppColors.magenta.withValues(alpha: 0.6 + _controller.value * 0.4),
          ),
        );
      },
    );
  }
}

typedef AppLoadingState = AppLoading;
