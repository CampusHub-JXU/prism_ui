import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/motion.dart' as prism;

class CampusMotionScope extends InheritedTheme {
  const CampusMotionScope({
    super.key,
    required this.reduceMotion,
    required super.child,
  });
  final bool reduceMotion;
  @override
  Widget wrap(BuildContext context, Widget child) =>
      CampusMotionScope(reduceMotion: reduceMotion, child: child);
  @override
  bool updateShouldNotify(CampusMotionScope oldWidget) =>
      reduceMotion != oldWidget.reduceMotion;
}

abstract final class CampusMotion {
  static const snappySpring = SpringDescription(
    mass: 1,
    stiffness: 900,
    damping: 43,
  );
  static const pressSpring = SpringDescription(
    mass: 1,
    stiffness: 2025,
    damping: 65,
  );
  static const sheetSpring = SpringDescription(
    mass: 1,
    stiffness: 841,
    damping: 41.5,
  );

  static void hapticSelection(BuildContext context) {
    if (!reduced(context)) HapticFeedback.selectionClick();
  }

  static void hapticLight(BuildContext context) {
    if (!reduced(context)) HapticFeedback.lightImpact();
  }

  // Positions are normalized to one slot, one track or one sheet height.
  static SpringSimulation simulation(
    SpringDescription spring,
    double from,
    double to,
    double velocity,
  ) => SpringSimulation(
    spring,
    from,
    to,
    velocity,
    snapToEnd: true,
    tolerance: const Tolerance(distance: .001, velocity: .04),
  );

  static void settle(
    AnimationController controller,
    double target,
    SpringDescription spring, {
    double? velocity,
  }) {
    final speed = velocity ?? controller.velocity;
    if (controller.value == target && speed == 0) {
      controller.stop();
      return;
    }
    controller.animateWith(simulation(spring, controller.value, target, speed));
  }

  static bool reduced(BuildContext context) =>
      (context
              .dependOnInheritedWidgetOfExactType<CampusMotionScope>()
              ?.reduceMotion ??
          false) ||
      MediaQuery.disableAnimationsOf(context);
  static const springDuration = Duration(milliseconds: 340);
  static const lightDuration = Duration(milliseconds: 90);
  static final dropletSpring = prism.SpringCurve(
    snappySpring,
    seconds: springDuration.inMilliseconds / 1000,
  );
  static Duration duration(BuildContext context) =>
      reduced(context) ? lightDuration : springDuration;
  static Curve curve(BuildContext context) =>
      reduced(context) ? Curves.linear : dropletSpring;
}
