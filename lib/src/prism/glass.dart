import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/common_button.dart' as prism;
import 'package:prism_ui/search_field.dart' as prism;
import 'package:prism_ui/navigation_dock.dart' as prism;
import 'package:prism_ui/navigation_bar.dart' as prism;
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/popup.dart' as prism;
import 'package:prism_ui/press_region.dart' as prism;
import 'package:prism_ui/shape.dart' as prism;

import '../tokens/campus_motion.dart';
import '../tokens/campus_tokens.dart';
import 'theme.dart';

part 'menu.dart';
part 'selectors.dart';

Color _selectionInk(ColorScheme colors) => colors.brightness == Brightness.dark
    ? Color.lerp(colors.primary, colors.onSurface, .75)!
    : colors.primary;

enum CampusGlassLevel {
  clear,
  balanced,
  frosted;

  prism.LiquidGlassStyle apply(prism.LiquidGlassStyle style) {
    if (this == balanced) return style;
    final alpha = style.tint.a;
    final frostedGlass = this == frosted;
    return style.copyWith(
      tint: style.tint.withValues(
        alpha: frostedGlass ? alpha + (1 - alpha) * .64 : alpha * .72,
      ),
      // A haze with zero sigma reintroduces sharp text in both quality tiers.
      haze: frostedGlass && style.hazeBlur > 0
          ? style.haze + (1 - style.haze) * .8
          : style.haze,
      blur: frostedGlass ? math.max(style.blur, 8) : style.blur,
      hazeBlur: frostedGlass ? style.hazeBlur * 1.5 : style.hazeBlur,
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
    this.radius = CampusRadius.pill,
  });
  final Widget? child;
  final bool lens, wide, menu, focused;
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
    final scheme = prismColors(colors);
    final preset = lens
        ? prism.LiquidGlassStyle.lens(scheme)
        : !wide
        ? prism.LiquidGlassStyle.regular(scheme)
        : prism.LiquidGlassStyle.pill(scheme);
    final reduced = !CampusPrismTheme.glassEnabled(context);
    if (menu && !reduced) {
      return ValueListenableBuilder<bool>(
        valueListenable: prism.AnchoredPopupRoute.platterOf(context),
        builder: (context, bare, content) => prism.PopupMenuCard(
          grow: 1,
          origin: null,
          shadows: prism.menuShadows(scheme),
          fill: colors.surface,
          dim: Colors.transparent,
          glass: _menuStyle(context),
          rim: prism.LiquidGlassRim.menu(scheme),
          bare: bare,
          child: content,
        ),
        child: child,
      );
    }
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
                        : colors.surface,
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
                  shadows: lens ? const [] : prism.dockShadows(scheme),
                  // The selection lens uses the same accent as its label.
                  // Frost the backing surface without darkening that accent.
                  style: lens
                      ? preset
                      : CampusGlassScope.of(context).apply(preset),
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

  bool get _reduced => widget.glass
      ? !CampusPrismTheme.glassEnabled(context)
      : CampusMotion.reduced(context);
  bool pressed = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduced) {
      scale.value = 1;
      pressed = false;
    }
  }

  void press(bool down, {bool tapped = false}) {
    if (down == pressed || _reduced) return;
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
    final button = prism.IconButton(
      onPressed: onPressed,
      style: prism.ButtonStyle.from(
        foregroundColor:
            IconTheme.of(context).color ??
            Theme.of(context).colorScheme.onSurface,
      ),
      padding: EdgeInsets.zero,
      icon: iconBox,
    );
    return Tooltip(
      message: label,
      child: SizedBox.square(
        dimension: 48,
        child: shared
            ? button
            : PressEffect(glass: true, child: GlassSurface(child: button)),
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

/// 玻璃卡片可整面点击，也可由内部 InkWell 分别处理各行操作。
class CampusGlassCard extends StatelessWidget {
  const CampusGlassCard({
    super.key,
    required this.child,
    this.radius = CampusRadius.lg,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.wide = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) => CampusPrismTheme(
    child: PressEffect(
      onTap: onTap,
      child: GlassSurface(
        radius: radius,
        wide: wide,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child),
        ),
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
  TextEditingController? _owned;
  TextEditingController get _controller =>
      widget.controller ?? (_owned ??= TextEditingController());
  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CampusPrismTheme(
    child: GlassSurface(
      wide: true,
      child: prism.SearchField(
        contextMenuBuilder: (context, state) =>
            AdaptiveTextSelectionToolbar.editableText(editableTextState: state),
        height: widget.compact ? 40 : 48,
        controller: _controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        hintText: widget.hint,
        clearTooltip: widget.onClear == null
            ? MaterialLocalizations.of(context).clearButtonTooltip
            : '清除搜索',
        onClear: widget.onClear,
        onChanged: widget.onChanged,
        onSubmitted: () => widget.onSubmitted?.call(_controller.text),
      ),
    ),
  );
}
