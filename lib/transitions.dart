import 'package:flutter/material.dart';

/// Smooth page transition used by every route of the app:
/// the new page fades in while sliding a few pixels, and the page behind it
/// drifts away slightly. It follows the text direction (works for Arabic/RTL).
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final dir = Directionality.of(context);
    final inAnim = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    final outAnim = secondaryAnimation.drive(CurveTween(curve: Curves.easeOutCubic));
    return SlideTransition(
      textDirection: dir,
      position: outAnim.drive(Tween(begin: Offset.zero, end: const Offset(-0.05, 0))),
      child: FadeTransition(
        opacity: inAnim,
        child: SlideTransition(
          textDirection: dir,
          position: inAnim.drive(Tween(begin: const Offset(0.07, 0), end: Offset.zero)),
          child: child,
        ),
      ),
    );
  }
}

/// Same transition for every platform (web included).
const kSmoothPageTransitions = PageTransitionsTheme(builders: {
  TargetPlatform.android: SmoothPageTransitionsBuilder(),
  TargetPlatform.iOS: SmoothPageTransitionsBuilder(),
  TargetPlatform.windows: SmoothPageTransitionsBuilder(),
  TargetPlatform.macOS: SmoothPageTransitionsBuilder(),
  TargetPlatform.linux: SmoothPageTransitionsBuilder(),
  TargetPlatform.fuchsia: SmoothPageTransitionsBuilder(),
});

/// Entrance animation (fade + slide up), a little longer for each [index].
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0, this.dy = 16});

  final Widget child;
  final int index;
  final double dy;

  @override
  Widget build(BuildContext context) {
    final i = index.clamp(0, 8);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + i * 60),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, dy * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}