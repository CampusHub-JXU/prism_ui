import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/checkbox.dart' as prism;
import 'package:prism_ui/slider.dart' as prism;
import 'package:prism_ui/switch.dart' as prism;

import '../prism/glass.dart';
import '../prism/theme.dart';
import '../tokens/campus_motion.dart';
import '../tokens/campus_tokens.dart';
import 'progress.dart';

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
            decoration: ShapeDecoration(
              color: primary
                  ? accent
                  : variant == CampusButtonVariant.secondary
                  ? accent.withValues(alpha: .11)
                  : Colors.transparent,
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(CampusRadius.md),
              ),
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
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.helperText,
    this.helperMaxLines,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? helperText;
  final int? helperMaxLines;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final bool enabled;
  final bool autocorrect;
  final bool enableSuggestions;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged, onSubmitted;
  @override
  State<CampusTextField> createState() => _FieldState();
}

class _FieldState extends State<CampusTextField> {
  bool focused = false;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = focused ? colors.primary : colors.onSurfaceVariant;
    final multiline = widget.maxLines == null || widget.maxLines! > 1;
    final fieldBox = Focus(
      onFocusChange: (v) => setState(() => focused = v),
      child: AnimatedContainer(
        constraints: const BoxConstraints(minHeight: 48),
        duration: CampusMotion.lightDuration,
        decoration: ShapeDecoration(
          color: colors.brightness == Brightness.light
              ? const Color(0xfff2f2f7)
              : const Color(0xff292a30),
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(CampusRadius.md),
            side: BorderSide(
              color: focused
                  ? colors.primary.withValues(alpha: .58)
                  : Colors.transparent,
            ),
          ),
          shadows: focused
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
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.prefixIcon != null)
                Padding(
                  padding: EdgeInsets.only(
                    left: 14,
                    right: 2,
                    top: multiline ? 12 : 0,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: iconColor, size: 20),
                    child: widget.prefixIcon!,
                  ),
                ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  textCapitalization: widget.textCapitalization,
                  minLines: widget.minLines,
                  maxLines: widget.obscureText ? 1 : widget.maxLines,
                  maxLength: widget.maxLength,
                  autocorrect: widget.autocorrect,
                  enableSuggestions: widget.enableSuggestions,
                  autofillHints: widget.autofillHints,
                  textAlignVertical: multiline
                      ? TextAlignVertical.top
                      : TextAlignVertical.center,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  style: CampusTokens.body.copyWith(color: colors.onSurface),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    counterText: widget.maxLength != null ? '' : null,
                    hintStyle: CampusTokens.body.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.72),
                    ),
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.fromLTRB(
                      widget.prefixIcon != null ? 8 : 14,
                      12,
                      widget.suffixIcon != null ? 4 : 14,
                      12,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              if (widget.suffixIcon != null)
                IconTheme.merge(
                  data: IconThemeData(color: colors.onSurfaceVariant, size: 20),
                  child: widget.suffixIcon!,
                ),
            ],
          ),
        ),
      ),
    );
    final hasLabel = widget.label != null && widget.label!.isNotEmpty;
    final hasHelper =
        widget.helperText != null && widget.helperText!.isNotEmpty;
    if (!hasLabel && !hasHelper) {
      return fieldBox;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasLabel)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              widget.label!,
              style: CampusTokens.caption.copyWith(
                color: focused ? colors.primary : colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        fieldBox,
        if (hasHelper)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              widget.helperText!,
              maxLines: widget.helperMaxLines,
              overflow: widget.helperMaxLines != null
                  ? TextOverflow.ellipsis
                  : null,
              style: CampusTokens.caption.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }
}

class CampusPasswordField extends StatefulWidget {
  const CampusPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.helperText,
    this.helperMaxLines = 2,
    this.textInputAction,
    this.enabled = true,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.showPasswordTooltip = '显示密码',
    this.hidePasswordTooltip = '隐藏密码',
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? helperText;
  final int? helperMaxLines;
  final TextInputAction? textInputAction;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged, onSubmitted;
  final String showPasswordTooltip;
  final String hidePasswordTooltip;

  @override
  State<CampusPasswordField> createState() => _CampusPasswordFieldState();
}

class _CampusPasswordFieldState extends State<CampusPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return CampusTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      hint: widget.hint,
      helperText: widget.helperText,
      helperMaxLines: widget.helperMaxLines,
      obscureText: _obscure,
      enabled: widget.enabled,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: _obscure
            ? widget.showPasswordTooltip
            : widget.hidePasswordTooltip,
        onPressed: widget.enabled
            ? () => setState(() => _obscure = !_obscure)
            : null,
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    );
  }
}

class CampusCheckbox extends StatelessWidget {
  const CampusCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => CampusPrismTheme(
    child: prism.Checkbox(
      value: value,
      onChanged: onChanged == null ? null : (next) => onChanged!(next ?? false),
    ),
  );
}

class CampusCheckboxTile extends StatelessWidget {
  const CampusCheckboxTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        customBorder: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(CampusRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CampusCheckbox(value: value, onChanged: onChanged),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: CampusTokens.body.copyWith(
                    color: colors.onSurface,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CampusCaptchaField extends StatelessWidget {
  const CampusCaptchaField({
    super.key,
    this.controller,
    this.focusNode,
    required this.hint,
    required this.imageBytes,
    this.loading = false,
    this.refreshDisabled = false,
    this.hasError = false,
    this.refreshLabel = '刷新验证码',
    required this.onRefresh,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hint;
  final Uint8List? imageBytes;
  final bool loading;
  final bool refreshDisabled;
  final bool hasError;
  final String refreshLabel;
  final VoidCallback onRefresh;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final VoidCallback? refresh = (loading || refreshDisabled)
        ? null
        : onRefresh;
    final bytes = imageBytes;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: CampusTextField(
            controller: controller,
            focusNode: focusNode,
            hint: hint,
            prefixIcon: const Icon(Icons.shield_outlined),
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: onSubmitted,
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: refreshLabel,
          excludeSemantics: true,
          enabled: refresh != null,
          onTap: refresh,
          child: SizedBox(
            width: 136,
            height: 64,
            child: Material(
              color: Colors.white,
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(CampusRadius.md),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.5),
                  width: 0.8,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: refresh,
                excludeFromSemantics: true,
                child: bytes != null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      )
                    : (hasError && !loading)
                    ? Icon(Icons.refresh, color: colors.error, size: 24)
                    : const Center(child: CampusSpinner()),
              ),
            ),
          ),
        ),
      ],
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
