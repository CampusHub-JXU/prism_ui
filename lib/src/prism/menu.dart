part of 'glass.dart';

const _menuRadius = CampusRadius.sheet;

prism.LiquidGlassStyle _menuStyle(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  final dark = colors.brightness == Brightness.dark;
  final ultra = CampusPrismTheme.ultra(context);
  final style = prism.LiquidGlassStyle.menu(prismColors(colors));
  final (alpha, sigma) = switch (CampusGlassScope.of(context)) {
    CampusGlassLevel.clear => (dark ? .60 : .46, 14.0),
    CampusGlassLevel.balanced => (.69, 20.0),
    CampusGlassLevel.frosted => (.93, 28.0),
  };
  return style.copyWith(
    tint: (ultra ? style.tint : colors.surfaceContainerHigh).withValues(
      alpha: ultra ? alpha : alpha + .05,
    ),
    blur: ultra ? sigma : sigma + 4,
  );
}

class CampusGlassPopoverMenu<T> extends StatelessWidget {
  const CampusGlassPopoverMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.selected,
    this.enabled,
    this.destructive,
    this.icons = const {},
    this.width = 232,
    this.maxHeight = 400,
  });

  final Map<T, String> items;
  final ValueChanged<T> onSelected;
  final T? selected;
  final Map<T, bool>? enabled;
  final Set<T>? destructive;
  final Map<T, IconData> icons;
  final double width, maxHeight;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final fallbackBlur =
        CampusPrismTheme.glassEnabled(context) &&
            !ImageFilter.isShaderFilterSupported
        ? _menuStyle(context).blur
        : null;
    final available =
        media.size.height - media.padding.vertical - media.viewInsets.vertical;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.min(maxHeight, math.max(0, available * 2 / 3)),
      ),
      child: SizedBox(
        width: width,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            // Keep the fallback blur off the route's moving glass.
            if (fallbackBlur != null)
              Positioned.fill(
                child: ValueListenableBuilder<bool>(
                  valueListenable: prism.AnchoredPopupRoute.platterOf(context),
                  builder: (context, bare, blur) =>
                      bare ? const SizedBox.shrink() : blur!,
                  child: ClipRSuperellipse(
                    borderRadius: BorderRadius.circular(_menuRadius),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: fallbackBlur,
                        sigmaY: fallbackBlur,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            GlassSurface(
              menu: true,
              radius: _menuRadius,
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final entry in items.entries) _row(context, entry),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, MapEntry<T, String> entry) {
    final colors = Theme.of(context).colorScheme;
    // Older callers include the check in their localized label.
    final marked = entry.value.endsWith(' ✓');
    final active = selected == null ? marked : selected == entry.key;
    final canSelect = enabled?[entry.key] ?? true;
    final danger = destructive?.contains(entry.key) ?? false;
    final accent = danger ? colors.error : colors.primary;
    final ink = !canSelect
        ? Theme.of(context).disabledColor
        : danger
        ? colors.error
        : active
        ? colors.brightness == Brightness.light
              ? Color.lerp(colors.primary, colors.onSurface, .18)!
              : _selectionInk(colors)
        : colors.onSurface;
    final row = Semantics(
      enabled: canSelect,
      selected: active,
      child: prism.PressRegion(
        shape: prism.AppShape.all(CampusRadius.sm),
        overlay: prism.PressRegion.pressOverlay,
        enableFeedback: !CampusMotion.reduced(context),
        fill: active ? accent.withValues(alpha: .14) : null,
        onTap: canSelect ? () => onSelected(entry.key) : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (icons.isNotEmpty) ...[
                SizedBox.square(
                  dimension: 20,
                  child: Center(
                    child: Icon(icons[entry.key], size: 20, color: ink),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  entry.value,
                  style: CampusTokens.body.copyWith(
                    color: ink,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (active && !marked) Icon(Icons.check, size: 20, color: ink),
            ],
          ),
        ),
      ),
    );
    return active && selected != null ? _RevealSelection(child: row) : row;
  }
}

class _RevealSelection extends StatefulWidget {
  const _RevealSelection({required this.child});
  final Widget child;
  @override
  State<_RevealSelection> createState() => _RevealSelectionState();
}

class _RevealSelectionState extends State<_RevealSelection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: .5);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Prism reads its theme and glass scope above the page in buildTransitions.
class _CampusPopupRoute<T> extends prism.AnchoredPopupRoute<T> {
  _CampusPopupRoute({
    required super.anchorOf,
    required super.builder,
    required super.barrierLabel,
    required this.themes,
    required this.reduced,
    required super.expressive,
    required super.menuGlass,
  }) : super(placement: prism.PopupPlacement.belowPoint, morphFromAnchor: true);

  final CapturedThemes themes;
  final bool reduced;

  @override
  Duration get transitionDuration =>
      reduced ? Duration.zero : super.transitionDuration;
  @override
  Duration get reverseTransitionDuration =>
      reduced ? Duration.zero : super.reverseTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => themes.wrap(
    CampusPrismTheme(
      child: Builder(
        builder: (context) => FadeTransition(
          // The first layout reveals the selected row before it becomes visible.
          opacity: animation.drive(CurveTween(curve: const Interval(0, .2))),
          child: super.buildTransitions(
            context,
            animation,
            secondaryAnimation,
            child,
          ),
        ),
      ),
    ),
  );
}

/// Pass the trigger's own BuildContext to position the menu at its edge.
Future<T?> showCampusGlassMenu<T>(
  BuildContext anchor, {
  required Map<T, String> items,
  T? selected,
  Map<T, bool>? enabled,
  Set<T>? destructive,
  bool expressive = true,
  Key menuKey = const ValueKey('campus.popover'),
  Map<T, IconData> icons = const {},
  double width = 232,
  double maxHeight = 400,
  double anchorGap = 0,
}) {
  final nav = Navigator.of(anchor);
  final overlay = nav.overlay!.context.findRenderObject()! as RenderBox;
  final glass = CampusPrismTheme.glassEnabled(anchor);
  final ultra = CampusPrismTheme.ultra(anchor);
  CampusMotion.hapticLight(anchor);
  return nav.push(
    _CampusPopupRoute<T>(
      expressive: expressive && ultra,
      menuGlass: glass ? _menuStyle(anchor) : null,
      reduced: !glass,
      themes: InheritedTheme.capture(from: anchor, to: nav.context),
      barrierLabel: MaterialLocalizations.of(anchor).modalBarrierDismissLabel,
      anchorOf: () {
        if (!anchor.mounted || !overlay.attached) return null;
        final box = anchor.findRenderObject();
        if (box is! RenderBox || !box.attached || !box.hasSize) return null;
        final rect = MatrixUtils.transformRect(
          box.getTransformTo(overlay),
          Offset.zero & box.size,
        );
        return Rect.fromLTRB(
          rect.left,
          rect.top - anchorGap,
          rect.right,
          rect.bottom + anchorGap,
        );
      },
      builder: (context) => CampusGlassPopoverMenu<T>(
        key: menuKey,
        items: items,
        enabled: enabled,
        destructive: destructive,
        selected: selected,
        icons: icons,
        width: width,
        maxHeight: maxHeight,
        onSelected: (key) {
          if (ModalRoute.isCurrentOf(context) == true) nav.pop(key);
        },
      ),
    ),
  );
}
