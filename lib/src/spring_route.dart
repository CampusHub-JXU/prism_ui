import 'package:flutter/widgets.dart';

import 'tokens/campus_motion.dart';

// Keep opacity and the modal barrier in range while the page can overshoot.
class _OpacityProgress extends Animatable<double> {
  @override
  double transform(double t) => t.clamp(0, 1);
}

class SpringRoute<T> extends RawDialogRoute<T> {
  SpringRoute({
    required super.pageBuilder,
    required super.barrierColor,
    required super.barrierLabel,
    required this.reduced,
    this.spring = CampusMotion.snappySpring,
  }) : super(
         transitionDuration: reduced
             ? Duration.zero
             : CampusMotion.springDuration,
       );

  final SpringDescription spring;
  final bool reduced;
  double? _releaseSpeed;

  @override
  AnimationController createAnimationController() => reduced
      ? super.createAnimationController()
      : AnimationController.unbounded(vsync: navigator!);

  @override
  Animation<double> createAnimation() =>
      super.createAnimation().drive(_OpacityProgress());

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => super.buildPage(context, controller!.view, secondaryAnimation);

  @override
  Simulation? createSimulation({required bool forward}) {
    if (reduced) return null;
    final c = controller!;
    return CampusMotion.simulation(
      forward ? spring : CampusMotion.pressSpring,
      c.value,
      forward ? 1 : 0,
      _releaseSpeed ?? c.velocity,
    );
  }

  void dragSheet(double fraction) {
    if (!reduced && isCurrent) controller!.value = 1 - fraction;
  }

  void releaseSheet(double velocity, {required bool dismiss}) {
    if (!isCurrent) return;
    if (dismiss) {
      _releaseSpeed = -velocity;
      navigator!.pop();
    } else if (!reduced) {
      CampusMotion.settle(controller!, 1, spring, velocity: -velocity);
    }
  }
}
