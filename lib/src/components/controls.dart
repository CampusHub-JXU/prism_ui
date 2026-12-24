import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/slider.dart' as prism;
import 'package:prism_ui/switch.dart' as prism;

import '../prism/glass.dart';
import '../prism/theme.dart';
import '../tokens/campus_motion.dart';
import '../tokens/campus_tokens.dart';

enum CampusButtonVariant { primary, secondary, ghost, glass }

class CampusButton extends StatelessWidget {
  const CampusButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.variant = CampusButtonVariant.primary,
    this.destructive = false,
  }) : icon = null;
  const CampusButton.icon({
    super.key,
    required Widget label,
    required this.icon,
    required this.onPressed,
    this.variant = CampusButtonVariant.primary,
    this.destructive = false,
  }) : child = label;
  final Widget? icon;
  final Widget child;
  final VoidCallback? onPressed;
  final CampusButtonVariant variant;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final primary = variant == CampusButtonVariant.primary;
    final accent = destructive ? colors.error : colors.primary;
    final ink = primary
        ? (destructive ? colors.onError : colors.onPrimary)
        : accent;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CampusTokens.control),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: IconTheme.merge(
            data: IconThemeData(color: ink, size: 20),
            child: DefaultTextStyle.merge(
              style: CampusTokens.body.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
              child: icon == null
                  ? child
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon!,
                        const SizedBox(width: 8),
                        Flexible(child: child),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
    final surface = variant == CampusButtonVariant.glass
        ? GlassSurface(radius: CampusRadius.md, child: content)
        : DecoratedBox(
            decoration: BoxDecoration(
              color: primary
                  ? accent
                  : variant == CampusButtonVariant.secondary
                  ? accent.withValues(alpha: .11)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(CampusRadius.md),
            ),
            child: content,
          );
    return onPressed == null
        ? Semantics(
            button: true,
            enabled: false,
            child: Opacity(opacity: .42, child: surface),
          )
        : PressEffect(
            glass: variant == CampusButtonVariant.glass,
            onTap: onPressed,
            child: surface,
          );
  }
}

class CampusTextField extends StatefulWidget {
  const CampusTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.onChanged,
    this.onSubmitted,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final ValueChanged<String>? onChanged, onSubmitted;
  @override
  State<CampusTextField> createState() => _FieldState();
}

class _FieldState extends State<CampusTextField> {
  bool focused = false;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Focus(
      onFocusChange: (v) => setState(() => focused = v),
      child: AnimatedContainer(
        constraints: const BoxConstraints(minHeight: 48),
        duration: CampusMotion.lightDuration,
        decoration: BoxDecoration(
          color: colors.brightness == Brightness.light
              ? const Color(0xfff2f2f7)
              : const Color(0xff292a30),
          borderRadius: BorderRadius.circular(CampusRadius.md),
          border: Border.all(
            color: focused
                ? colors.primary.withValues(alpha: .58)
                : Colors.transparent,
          ),
          boxShadow: focused
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: .12),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            textAlignVertical: TextAlignVertical.center,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            style: CampusTokens.body,
            decoration: InputDecoration(
              hintText: widget.hint,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }
}

class CampusSwitch extends StatelessWidget {
  const CampusSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => CampusPrismTheme(
    child: prism.Switch(
      value: value,
      onChanged: onChanged == null
          ? null
          : (next) {
              CampusMotion.hapticSelection(context);
              onChanged!(next);
            },
    ),
  );
}

class CampusSlider extends StatelessWidget {
  const CampusSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  }) : assert(max > min && value >= min && value <= max);
  final double value, min, max;
  final ValueChanged<double>? onChanged;
  @override
  Widget build(BuildContext context) {
    var last = value;
    return CampusPrismTheme(
      child: TickerMode(
        enabled: !CampusMotion.reduced(context),
        child: prism.Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged == null
              ? null
              : (next) {
                  if (next != last && (next == min || next == max)) {
                    CampusMotion.hapticLight(context);
                  }
                  last = next;
                  onChanged!(next);
                },
        ),
      ),
    );
  }
}
