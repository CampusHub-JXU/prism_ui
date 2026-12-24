import 'package:material_ui/material_ui.dart';

import '../tokens/campus_theme.dart';
import '../tokens/campus_tokens.dart';
import '../prism/glass.dart';
import 'controls.dart';

class CampusAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CampusAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.onBack,
    this.titleOpacity,
  });
  final VoidCallback? onBack;
  final Animation<double>? titleOpacity;
  final String title;
  final List<Widget> actions;
  @override
  Size get preferredSize => const Size.fromHeight(60);
  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            if (onBack != null || ModalRoute.of(context)?.canPop == true) ...[
              CampusGlassIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                label: '返回',
                onPressed: onBack ?? () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: titleOpacity ?? const AlwaysStoppedAnimation(1),
                  child: Text(
                    title,
                    style: CampusTokens.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    ),
  );
}

enum CampusCardStyle { plain, tinted }

class CampusCard extends StatelessWidget {
  const CampusCard({
    super.key,
    required this.child,
    this.style = CampusCardStyle.plain,
    this.onTap,
    this.accentBarColor,
    this.side = BorderSide.none,
    this.radius = CampusRadius.lg,
    this.padding = const EdgeInsets.all(CampusSpace.lg),
  });
  final double radius;
  final Widget child;
  final CampusCardStyle style;
  final VoidCallback? onTap;
  final Color? accentBarColor;
  final BorderSide side;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    final surfaces = CampusThemeData.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = RoundedSuperellipseBorder(
      side: side,
      borderRadius: BorderRadius.circular(radius),
    );
    final card = DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: dark ? CampusTokens.darkCardShadow : CampusTokens.cardShadow,
      ),
      child: Material(
        color: style == CampusCardStyle.plain
            ? surfaces.card
            : Color.lerp(
                surfaces.card,
                Theme.of(context).colorScheme.primary,
                0.09,
              ),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Padding(padding: padding, child: child),

            if (accentBarColor != null)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: CampusTokens.accentWidth,
                child: ColoredBox(color: accentBarColor!),
              ),
          ],
        ),
      ),
    );
    return onTap == null ? card : PressEffect(onTap: onTap, child: card);
  }
}

class CampusSectionHeader extends StatelessWidget {
  const CampusSectionHeader(
    this.title, {
    super.key,
    this.action,
    this.padding = const EdgeInsets.only(
      top: CampusSpace.xl,
      bottom: CampusSpace.md,
    ),
  });
  final EdgeInsetsGeometry padding;
  final String title;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(child: Text(title, style: CampusTokens.section)),
        ?action,
      ],
    ),
  );
}

class CampusListGroup extends StatelessWidget {
  const CampusListGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => CampusCard(
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, row) in children.indexed) ...[
          if (i > 0)
            const Divider(
              indent: CampusSpace.lg,
              height: 1,
              thickness: CampusTokens.divider,
            ),
          row,
        ],
      ],
    ),
  );
}

class CampusListTile extends StatelessWidget {
  const CampusListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.titleColor,
    this.badge,
    this.value,
    this.showChevron,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final Color? titleColor;
  final Widget? badge, value;
  final bool? showChevron;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final label = Text(
      title,
      style: CampusTokens.body.copyWith(color: titleColor),
    );
    final labels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (badge == null)
          label
        else
          Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [label, badge!],
          ),
        if (subtitle != null)
          Text(subtitle!, style: CampusTokens.caption.copyWith(color: muted)),
      ],
    );
    return Semantics(
      button: onTap == null ? null : true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(
            minHeight: subtitle == null
                ? CampusTokens.row
                : CampusTokens.doubleRow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: value == null
                    ? labels
                    : LayoutBuilder(
                        builder: (context, box) => Row(
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: box.maxWidth * .6,
                              ),
                              child: labels,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: value!),
                          ],
                        ),
                      ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              if (showChevron ?? (onTap != null && trailing == null)) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, size: 20, color: muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class CampusSwitchTile extends StatelessWidget {
  const CampusSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.badge,
    this.switchKey,
  });
  final String title;
  final Widget? badge;
  final Key? switchKey;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: CampusListTile(
      title: title,
      subtitle: subtitle,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      badge: badge,
      trailing: CampusSwitch(
        key: switchKey,
        value: value,
        onChanged: onChanged,
      ),
    ),
  );
}

class CampusBadge extends StatelessWidget {
  const CampusBadge(this.label, {super.key, this.color});
  final String label;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final ink = color ?? Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(CampusRadius.sm),
        color: ink.withValues(alpha: 0.12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CampusSpace.sm,
          vertical: CampusSpace.xs,
        ),
        child: Text(label, style: CampusTokens.caption.copyWith(color: ink)),
      ),
    );
  }
}

class CampusChip extends StatelessWidget {
  const CampusChip(
    this.label, {
    super.key,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = selected ? scheme.primary : scheme.onSurface;
    return Semantics(
      selected: selected,
      child: PressEffect(
        onTap: () => onSelected(!selected),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CampusRadius.pill),
            color: ink.withValues(alpha: selected ? .12 : .055),
          ),
          child: Text(
            label,
            style: TextStyle(color: ink, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
