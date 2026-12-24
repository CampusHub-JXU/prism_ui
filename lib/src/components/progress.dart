import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/campus_motion.dart';

class CampusProgressBar extends StatelessWidget {
  const CampusProgressBar({super.key, required this.value})
    : assert(value >= 0 && value <= 1);
  final double value;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      value: '${(value * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(1.5),
        child: Container(
          height: 3,
          color: colors.onSurface.withValues(alpha: .12),
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: value,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(1.5),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class CampusSpinner extends StatefulWidget {
  const CampusSpinner({super.key, this.size = 22});
  final double size;
  @override
  State<CampusSpinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<CampusSpinner>
    with SingleTickerProviderStateMixin {
  late final turns = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (CampusMotion.reduced(context)) {
      turns.stop();
    } else if (!turns.isAnimating) {
      turns.repeat();
    }
  }

  @override
  void dispose() {
    turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: '加载中',
    child: RotationTransition(
      turns: turns,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _Arc(Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}

class _Arc extends CustomPainter {
  const _Arc(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawArc(
    (Offset.zero & size).deflate(1),
    -math.pi / 2,
    math.pi * 1.48,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = color,
  );
  @override
  bool shouldRepaint(_Arc oldDelegate) => color != oldDelegate.color;
}
