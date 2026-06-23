import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Curated motion for MindChoices — soft fades, subtle drift, no harsh slides.
abstract final class AppPageTransitions {
  static const Duration onboardingDuration = Duration(milliseconds: 520);
  static const Duration onboardingReverseDuration = Duration(milliseconds: 420);

  static const Duration storyDuration = Duration(milliseconds: 580);
  static const Duration storyReverseDuration = Duration(milliseconds: 460);

  static const Duration modalDuration = Duration(milliseconds: 440);
  static const Duration modalReverseDuration = Duration(milliseconds: 360);

  static const Duration welcomeDuration = Duration(milliseconds: 640);
  static const Duration welcomeReverseDuration = Duration(milliseconds: 480);

  static const Duration rootDuration = Duration(milliseconds: 700);
  static const Duration rootReverseDuration = Duration(milliseconds: 500);

  /// Premium ease — fast start, long soft landing.
  static const Curve enterCurve = Cubic(0.22, 1, 0.36, 1);
  static const Curve exitCurve = Cubic(0.4, 0, 0.2, 1);

  static CustomTransitionPage<T> welcome<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return _page<T>(
      state: state,
      child: child,
      duration: welcomeDuration,
      reverseDuration: welcomeReverseDuration,
      builder: _composedTransition(enter: _fadeScaleEnter(scaleBegin: 0.985)),
    );
  }

  static CustomTransitionPage<T> onboarding<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return _page<T>(
      state: state,
      child: child,
      duration: onboardingDuration,
      reverseDuration: onboardingReverseDuration,
      builder: _composedTransition(
        enter: _fadeSlideEnter(slideBegin: const Offset(0.045, 0)),
      ),
    );
  }

  /// Generating / meet — calmer cross-fade with a breath of scale.
  static CustomTransitionPage<T> onboardingReveal<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return _page<T>(
      state: state,
      child: child,
      duration: onboardingDuration,
      reverseDuration: onboardingReverseDuration,
      builder: _composedTransition(
        enter: _fadeScaleEnter(scaleBegin: 0.97, drift: const Offset(0, 0.012)),
      ),
    );
  }

  static CustomTransitionPage<T> story<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return _page<T>(
      state: state,
      child: child,
      duration: storyDuration,
      reverseDuration: storyReverseDuration,
      builder: _composedTransition(
        enter: _fadeSlideEnter(slideBegin: const Offset(0, 0.028)),
        underlayParallax: const Offset(-0.012, -0.006),
      ),
    );
  }

  static CustomTransitionPage<T> modal<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return _page<T>(
      state: state,
      child: child,
      duration: modalDuration,
      reverseDuration: modalReverseDuration,
      builder: _composedTransition(
        enter: _fadeScaleEnter(scaleBegin: 0.96, drift: const Offset(0, 0.02)),
      ),
    );
  }

  /// Entering the main app after onboarding.
  static CustomTransitionPage<T> root<T>({
    required GoRouterState state,
    required Widget child,
  }) {
    return _page<T>(
      state: state,
      child: child,
      duration: rootDuration,
      reverseDuration: rootReverseDuration,
      builder: _composedTransition(
        enter: _fadeScaleEnter(scaleBegin: 0.975, drift: const Offset(0, 0.016)),
      ),
    );
  }

  static CustomTransitionPage<T> _page<T>({
    required GoRouterState state,
    required Widget child,
    required Duration duration,
    required Duration reverseDuration,
    required Widget Function(
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) builder,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      opaque: false,
      barrierColor: Colors.transparent,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: reverseDuration,
      transitionsBuilder: builder,
    );
  }

  static Widget Function(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) _composedTransition({
    required Widget Function(Animation<double> enter, Widget child) enter,
    Offset underlayParallax = const Offset(-0.018, 0),
    double underlayFadeTo = 0.9,
    double underlayScaleTo = 0.985,
  }) {
    return (context, animation, secondaryAnimation, child) {
      final enterAnim = CurvedAnimation(parent: animation, curve: enterCurve, reverseCurve: exitCurve);
      final coverAnim = CurvedAnimation(
        parent: secondaryAnimation,
        curve: exitCurve,
        reverseCurve: enterCurve,
      );

      final content = enter(enterAnim, child);

      return ScaleTransition(
        scale: Tween<double>(begin: 1, end: underlayScaleTo).animate(coverAnim),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1, end: underlayFadeTo).animate(coverAnim),
          child: SlideTransition(
            position: Tween<Offset>(begin: Offset.zero, end: underlayParallax).animate(coverAnim),
            child: content,
          ),
        ),
      );
    };
  }

  static Widget Function(Animation<double> enter, Widget child) _fadeSlideEnter({
    required Offset slideBegin,
  }) {
    return (enter, child) {
      return FadeTransition(
        opacity: Tween<double>(begin: 0, end: 1).animate(enter),
        child: SlideTransition(
          position: Tween<Offset>(begin: slideBegin, end: Offset.zero).animate(enter),
          child: child,
        ),
      );
    };
  }

  static Widget Function(Animation<double> enter, Widget child) _fadeScaleEnter({
    required double scaleBegin,
    Offset drift = Offset.zero,
  }) {
    return (enter, child) {
      return FadeTransition(
        opacity: Tween<double>(begin: 0, end: 1).animate(enter),
        child: SlideTransition(
          position: Tween<Offset>(begin: drift, end: Offset.zero).animate(enter),
          child: ScaleTransition(
            scale: Tween<double>(begin: scaleBegin, end: 1).animate(enter),
            child: child,
          ),
        ),
      );
    };
  }
}
