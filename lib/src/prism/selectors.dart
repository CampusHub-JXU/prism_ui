part of 'glass.dart';

class CampusGlassDock extends StatelessWidget {
  const CampusGlassDock({
    super.key,
    required this.destinations,
    this.lowHaze = false,
    required this.index,
    required this.onChanged,
  });
  final List<prism.NavigationDestination> destinations;
  final bool lowHaze;
  final int index;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    assert(destinations.length >= 3 && destinations.length <= 4);
    assert(index >= 0 && index < destinations.length);
    final colors = Theme.of(context).colorScheme;
    final scheme = prismColors(colors);
    final level = CampusGlassScope.of(context);
    return CampusPrismTheme(
      child: prism.NavigationDock(
        selectedIndex: index,
        onSelected: onChanged,
        onReselected: onChanged,
        lensStyle: level.apply(prism.LiquidGlassStyle.lens(scheme)),
        style: level.apply(
          lowHaze
              ? prism.LiquidGlassStyle.regular(scheme)
              : prism.LiquidGlassStyle.pill(scheme),
        ),
        destinations: [
          for (final d in destinations)
            prism.NavigationDockDestination.custom(
              label: d.label,
              icon: d.iconFor,
              selectedColor: _selectionInk(colors),
            ),
        ],
      ),
    );
  }
}

class CampusGlassSegmentedControl<T> extends StatelessWidget {
  const CampusGlassSegmentedControl({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
  });
  final Map<T, String> items;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    assert(items.length >= 2 && items.containsKey(value));
    final keys = items.keys.toList();
    final selector = _Selector(
      index: keys.indexOf(value),
      count: keys.length,
      onChanged: (i) => onChanged(keys[i]),
      item: (i, _) => Padding(
        padding: const EdgeInsets.all(CampusSpace.sm),
        child: Text(
          items[keys[i]]!,
          textAlign: TextAlign.center,
          softWrap: true,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth) return selector;
        // Toolbars supply unbounded width. Measure the selected weight so taps never resize the track.
        final style = DefaultTextStyle.of(
          context,
        ).style.copyWith(fontWeight: FontWeight.w700);
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        var cell = kMinInteractiveDimension;
        for (final label in items.values) {
          final width = TextPainter.computeWidth(
            text: TextSpan(text: label, style: style),
            textDirection: direction,
            textScaler: scaler,
            locale: Localizations.maybeLocaleOf(context),
          );
          cell = math.max(cell, width.ceilToDouble() + 2 * CampusSpace.sm);
        }
        return SizedBox(width: cell * items.length, child: selector);
      },
    );
  }
}

class _Selector extends StatefulWidget {
  const _Selector({
    required this.count,
    required this.item,
    required this.index,
    required this.onChanged,
  });
  final int count, index;
  final Widget Function(int, bool) item;
  final ValueChanged<int> onChanged;
  @override
  State<_Selector> createState() => _SelectorState();
}

class _SelectorState extends State<_Selector> with TickerProviderStateMixin {
  static final _liftSpring = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 250),
  );
  late final travel = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );
  late final lift = AnimationController.unbounded(vsync: this);
  late final stretch = AnimationController.unbounded(vsync: this);
  late final frames = Listenable.merge([travel, lift, stretch]);
  bool held = false;
  bool reduced = false;
  Duration? previousTime;
  double previousX = 0;
  // Preview a fractional index. Only commit on release so the parent can navigate safely.
  double? drag;

  @override
  void dispose() {
    for (final c in [travel, lift, stretch]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = !CampusPrismTheme.glassEnabled(context);
    if (reduced) {
      lift.value = stretch.value = 0;
      travel.value = drag ?? widget.index.toDouble();
    }
  }

  @override
  void didUpdateWidget(_Selector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (drag == null && oldWidget.index != widget.index) settle(widget.index);
  }

  void settle(int index, [double? velocity]) {
    if (reduced) {
      travel.value = index.toDouble();
    } else {
      CampusMotion.settle(
        travel,
        index.toDouble(),
        CampusMotion.snappySpring,
        velocity: velocity,
      );
    }
  }

  void hold(bool down) {
    if (held == down) return;
    setState(() => held = down);
    if (!reduced) {
      CampusMotion.settle(lift, down ? 1 : 0, _liftSpring);
    }
  }

  void finish([double? velocity]) {
    hold(false);
    if (drag == null) return;
    final target = velocity == null ? widget.index : drag!.round();
    setState(() => drag = null);
    settle(target, velocity);
    if (target != widget.index) widget.onChanged(target);
  }

  double squash(double speed) => .11 * speed.abs() / (speed.abs() + 5);

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final colors = Theme.of(context).colorScheme;
    final selectedInk = _selectionInk(colors);
    final last = widget.count - 1;
    final selected = drag?.round() ?? widget.index;
    return prism.LiquidGlassGroup(
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth / widget.count;
          void move(Offset local, Duration? time) {
            final raw = (rtl ? box.maxWidth - local.dx : local.dx) / width - .5;
            final x = raw.clamp(0.0, last.toDouble());
            if (x.round() != (drag?.round() ?? widget.index)) {
              CampusMotion.hapticSelection(context);
            }
            setState(() => drag = x);
            travel.value = x;
            if (reduced) return;
            final dt = time != null && previousTime != null
                ? (time - previousTime!).inMicroseconds
                : 0;
            final speed =
                (local.dx - previousX) / width * 1e6 / (dt > 0 ? dt : 16667);
            previousTime = time;
            previousX = local.dx;
            // Decay the last sample even when the finger stops without lifting.
            stretch.value = squash(speed);
            CampusMotion.settle(stretch, 0, CampusMotion.pressSpring);
          }

          // A recognizer that already won the arena may report drag end on
          // pointer cancellation. Clear the preview before that callback.
          return Listener(
            onPointerDown: (e) {
              previousTime = e.timeStamp;
              previousX = e.localPosition.dx;
              hold(true);
            },
            onPointerUp: (_) => hold(false),
            onPointerCancel: (_) => finish(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) =>
                  move(d.localPosition, d.sourceTimeStamp),
              onHorizontalDragUpdate: (d) =>
                  move(d.localPosition, d.sourceTimeStamp),
              onHorizontalDragCancel: finish,
              onHorizontalDragEnd: (d) => finish(
                d.velocity.pixelsPerSecond.dx * (rtl ? -1 : 1) / width,
              ),
              child: AnimatedBuilder(
                animation: frames,
                builder: (context, items) {
                  final swell = math.max(
                    stretch.value,
                    squash(travel.velocity),
                  );
                  final raised = 1 + .07 * lift.value;
                  return GlassSurface(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PositionedDirectional(
                          start: travel.value.clamp(-.1, last + .1) * width,
                          top: 0,
                          bottom: 0,
                          width: width,
                          child: Transform.scale(
                            key: const ValueKey('campus.lens'),
                            scaleX: raised + swell,
                            scaleY: raised - .65 * swell,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: GlassSurface(
                                lens: true,
                                focused: held && !reduced,
                              ),
                            ),
                          ),
                        ),
                        items!,
                      ],
                    ),
                  );
                },
                child: Row(
                  children: [
                    for (var i = 0; i < widget.count; i++)
                      Expanded(
                        child: Semantics(
                          selected: selected == i,
                          button: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (widget.index != i) {
                                CampusMotion.hapticSelection(context);
                              }
                              widget.onChanged(i);
                            },
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: kMinInteractiveDimension,
                              ),
                              child: Center(
                                child: IconTheme.merge(
                                  data: IconThemeData(
                                    color: selected == i
                                        ? selectedInk
                                        : colors.onSurface,
                                    size: 23,
                                  ),
                                  child: DefaultTextStyle.merge(
                                    style: TextStyle(
                                      color: selected == i
                                          ? selectedInk
                                          : colors.onSurface,
                                      fontWeight: selected == i
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                    child: widget.item(i, i == selected),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
