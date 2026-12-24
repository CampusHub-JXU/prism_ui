import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/campus_motion.dart';

class CampusProgressBar extends StatelessWidget {
  const CampusProgressBar({super.key, this.value, this.color, this.height = 3})
    : assert(value == null || (value >= 0 && value <= 1));
  final double? value;
  final Color? color;
  final double height;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final value = this.value;
    if (value == null) {
      return LinearProgressIndicator(
        value: CampusMotion.reduced(context) ? 0 : null,
        minHeight: height,
        color: color ?? colors.primary,
        backgroundColor: colors.onSurface.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(height / 2),
      );
    }
    return Semantics(
      value: '${(value * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: Container(
          height: height,
          color: colors.onSurface.withValues(alpha: .12),
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: value,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color ?? colors.primary,
                borderRadius: BorderRadius.circular(height / 2),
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
  const CampusSpinner({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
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
        painter: _Arc(widget.color ?? Theme.of(context).colorScheme.primary),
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
