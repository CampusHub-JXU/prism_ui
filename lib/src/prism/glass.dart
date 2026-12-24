import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/popup.dart' as prism;
import 'package:prism_ui/press_region.dart' as prism;
import 'package:prism_ui/shape.dart' as prism;

import '../tokens/campus_motion.dart';
import '../tokens/campus_tokens.dart';
import 'theme.dart';

part 'menu.dart';
part 'selectors.dart';

enum CampusGlassLevel {
  clear,
  balanced,
  frosted;

  prism.LiquidGlassStyle apply(prism.LiquidGlassStyle style) {
    if (this == balanced) return style;
    final clearGlass = this == clear;
    final alpha = style.tint.a;
    return style.copyWith(
      tint: style.tint.withValues(
        alpha: clearGlass ? alpha * .45 : alpha + (1 - alpha) * .46,
      ),
      refraction: style.refraction * (clearGlass ? 1.15 : .62),
      blur: clearGlass ? style.blur * .6 : style.blur + 8,
      hazeBlur: clearGlass ? style.hazeBlur * .6 : style.hazeBlur + 8,
    );
  }
}

class CampusGlassScope extends InheritedWidget {
  const CampusGlassScope({
    super.key,
    required this.level,
    required super.child,
  });
  final CampusGlassLevel level;
  static CampusGlassLevel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CampusGlassScope>()?.level ??
      CampusGlassLevel.balanced;
  @override
  bool updateShouldNotify(CampusGlassScope oldWidget) =>
      oldWidget.level != level;
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    this.child,
    this.lens = false,
    this.wide = false,
    this.menu = false,
    this.focused = false,
    this.dock = false,
    this.radius = CampusRadius.pill,
  });
  final Widget? child;
  final bool lens, wide, menu, focused, dock;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final pressed =
        focused ||
        (context.dependOnInheritedWidgetOfExactType<_GlassPress>()?.pressed ??
            false);
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final corners = BorderRadius.circular(radius);
    final tint = dark ? const Color(0x63090b11) : const Color(0x30ffffff);
    final reduced = CampusMotion.reduced(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: reduced
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: lens
                        ? (dark
                              ? const Color(0xff303138)
                              : colors.primary.withValues(alpha: .14))
                        : tint.withValues(alpha: 0.90),
                    borderRadius: corners,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x20111828),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                )
              : prism.LiquidGlass(
                  pressed: pressed,
                  borderRadius: corners,
                  shadows: lens
                      ? const [
                          BoxShadow(
                            color: Color(0x14101835),
                            blurRadius: 5,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : const [
                          BoxShadow(
                            color: Color(0x14101835),
                            blurRadius: 22,
                            offset: Offset(0, 8),
                          ),
                          BoxShadow(
                            color: Color(0x10101835),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                  style: CampusGlassScope.of(context).apply(
                    menu
                        ? prism.LiquidGlassStyle.menu(prismColors(colors))
                        : lens
                        ? prism.LiquidGlassStyle.lens(
                            prismColors(colors),
                          ).copyWith(blur: dock ? 10 : null)
                        : wide
                        ? prism.LiquidGlassStyle.pill(prismColors(colors))
                        : prism.LiquidGlassStyle(
                            tint: tint,
                            contrast: dark ? -0.38 : 0.34,
                            // Dock 与透镜共用一种模糊半径，无需再采样第二层雾面。
                            blur: dock ? 10 : 2,
                            haze: dock ? 0 : .035,
                            hazeBlur: 8,
                            refraction: 68,
                            bevel: 18,
                            saturation: 1.2,
                            brightness: dark ? 1.33 : 1,
                            rim: pressed ? 1 : (dark ? .68 : .82),
                            rimBlur: 2,
                            rimWidth: 1.45,
                            rimFocus: 1,
                            rimTail: 0.20,
                            rimAdded: 0.38,
                            endShade: 0.055,
                            dispersion: 3.6,
                            hairline: 0,
                          ),
                  ),
                ),
        ),
        ?child,
      ],
    );
  }
}

class _GlassPress extends InheritedWidget {
  const _GlassPress(this.pressed, {required super.child});
  final bool pressed;
  @override
  bool updateShouldNotify(_GlassPress oldWidget) =>
      pressed != oldWidget.pressed;
}

class PressEffect extends StatefulWidget {
  const PressEffect({
    super.key,
    this.onTap,
    this.glass = false,
    required this.child,
  });
  final bool glass;
  final VoidCallback? onTap;
  final Widget child;
  @override
  State<PressEffect> createState() => _PressState();
}

class _PressState extends State<PressEffect>
    with SingleTickerProviderStateMixin {
  late final scale = AnimationController.unbounded(vsync: this, value: 1);

  @override
  void dispose() {
    scale.dispose();
    super.dispose();
  }

  bool pressed = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (CampusMotion.reduced(context)) {
      scale.value = 1;
      pressed = false;
    }
  }

  void press(bool down, {bool tapped = false}) {
    if (down == pressed || CampusMotion.reduced(context)) return;
    setState(() => pressed = down);
    final target = widget.glass ? 1.06 : .97;
    // A tap shorter than one frame still imparts a small impulse.
    final impulse = tapped && scale.value == 1 && scale.velocity == 0;
    CampusMotion.settle(
      scale,
      down ? target : 1,
      CampusMotion.pressSpring,
      velocity: impulse ? (target - 1) * 70 : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effect = Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => press(true),
      onPointerUp: (_) => press(false, tapped: true),
      onPointerCancel: (_) => press(false),
      child: ScaleTransition(
        scale: scale,
        child: widget.glass
            ? _GlassPress(pressed, child: widget.child)
            : widget.child,
      ),
    );
    if (widget.onTap == null) return effect;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapCancel: () => press(false),
        child: effect,
      ),
    );
  }
}

/// Keep an existing action's focus, tooltip, disabled state and callbacks.
class CampusGlassAction extends StatelessWidget {
  const CampusGlassAction({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => GlassSurface(
    child: SizedBox.square(dimension: 48, child: Center(child: child)),
  );
}

class CampusGlassButtonGroup extends StatelessWidget {
  const CampusGlassButtonGroup({super.key, required this.children})
    : assert(children.length > 1);
  final List<CampusGlassIconButton> children;
  @override
  Widget build(BuildContext context) => PressEffect(
    glass: true,
    child: GlassSurface(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, button) in children.indexed) ...[
            if (i > 0)
              Container(
                width: .5,
                height: 18,
                color: Theme.of(context).dividerColor,
              ),
            button,
          ],
        ],
      ),
    ),
  );
}

class CampusGlassIconButton extends StatelessWidget {
  const CampusGlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.unread = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool unread;
  @override
  Widget build(BuildContext context) {
    final shared =
        context.findAncestorWidgetOfExactType<CampusGlassButtonGroup>() != null;
    final iconBox = SizedBox.square(
      dimension: 48,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 22),
            if (unread)
              Positioned(
                right: -1,
                top: -1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  child: const SizedBox.square(dimension: 7),
                ),
              ),
          ],
        ),
      ),
    );
    return Tooltip(
      message: label,
      child: shared
          ? Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPressed,
                child: iconBox,
              ),
            )
          : PressEffect(
              glass: true,
              onTap: onPressed,
              child: GlassSurface(child: iconBox),
            ),
    );
  }
}

class CampusGlassFloatingPill extends StatelessWidget {
  const CampusGlassFloatingPill({
    super.key,
    required this.child,
    required this.onPressed,
  });
  final Widget child;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => PressEffect(
    glass: true,
    onTap: onPressed,
    child: GlassSurface(
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: CampusSpace.xl),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    ),
  );
}

class CampusGlassSearchBar extends StatefulWidget {
  const CampusGlassSearchBar({
    super.key,
    this.focusNode,
    this.autofocus = false,
    this.compact = false,
    this.onClear,
    this.hint = '搜索',
    this.controller,
    this.onChanged,
    this.onSubmitted,
  });
  final FocusNode? focusNode;
  final bool autofocus, compact;
  final VoidCallback? onClear;
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged, onSubmitted;
  @override
  State<CampusGlassSearchBar> createState() => _SearchState();
}

class _SearchState extends State<CampusGlassSearchBar> {
  bool focused = false;
  final _focusNode = FocusNode();
  FocusNode get focusNode => widget.focusNode ?? _focusNode;
  TextEditingController? _owned;
  TextEditingController get _controller =>
      widget.controller ?? (_owned ??= TextEditingController());

  @override
  void dispose() {
    _focusNode.dispose();
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    onFocusChange: (value) => setState(() => focused = value),
    child: SizedBox(
      height: widget.compact ? 40 : 48,
      child: GlassSurface(
        focused: focused,
        child: Material(
          type: MaterialType.transparency,
          child: TextFieldTapRegion(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: focusNode.requestFocus,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 20),
                    const SizedBox(width: 9),
                    Expanded(
                      child: TextField(
                        focusNode: focusNode,
                        autofocus: widget.autofocus,
                        autocorrect: false,
                        enableSuggestions: false,
                        controller: _controller,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        textInputAction: TextInputAction.search,
                        textAlignVertical: TextAlignVertical.center,
                        style: CampusTokens.body,
                        onTapOutside: widget.focusNode == null
                            ? (_) => focusNode.unfocus()
                            : null,
                        decoration: InputDecoration(
                          filled: false,
                          hintText: widget.hint,
                          isDense: true,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                          enabledBorder: InputBorder.none,
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: _controller,
                      builder: (context, value, _) => value.text.isEmpty
                          ? const SizedBox(width: 12)
                          : SizedBox(
                              width: 49,
                              child: IconButton(
                                tooltip: widget.onClear == null
                                    ? MaterialLocalizations.of(
                                        context,
                                      ).clearButtonTooltip
                                    : '清除搜索',
                                icon: const Icon(Icons.cancel, size: 24),
                                onPressed:
                                    widget.onClear ??
                                    () {
                                      _controller.clear();
                                      widget.onChanged?.call('');
                                    },
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
