import 'dart:async';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import '../spring_route.dart';
import 'controls.dart';
import 'progress.dart';

import '../tokens/campus_motion.dart';
import '../tokens/campus_theme.dart';
import '../tokens/campus_tokens.dart';

class CampusBottomSheet extends StatefulWidget {
  const CampusBottomSheet({
    super.key,
    required this.child,
    this.scrollable = true,
    this.constraints,
    this.showDragHandle = true,
  });
  final Widget child;

  /// Set false for content that manages its own scrolling, insets and padding.
  final bool scrollable, showDragHandle;
  final BoxConstraints? constraints;
  @override
  State<CampusBottomSheet> createState() => _SheetState();
}

class _SheetState extends State<CampusBottomSheet> {
  double distance = 0;
  double height = 1;
  bool dragging = false;

  void start(DragStartDetails details) {
    dragging = true;
    height = context.size!.height;
    final route = ModalRoute.of(context);
    // Invert the drag resistance so grabbing a rebounding sheet is continuous.
    final offset = route is SpringRoute ? 1 - route.animation!.value : 0.0;
    distance = height * offset / (1 - .5 * offset);
  }

  void move(DragUpdateDetails details) {
    distance = (distance + details.delta.dy).clamp(0, height * 2);
    final route = ModalRoute.of(context);
    final x = distance / height;
    if (route is SpringRoute) route.dragSheet(x / (1 + .5 * x));
  }

  void end([DragEndDetails? details]) {
    if (!dragging) return;
    dragging = false;
    final speed = details?.velocity.pixelsPerSecond.dy ?? 0;
    final dismiss =
        details != null &&
        (speed > 750 || (distance > height * .32 && speed > -500));
    final route = ModalRoute.of(context);
    if (route is SpringRoute) {
      route.releaseSheet(speed / height, dismiss: dismiss);
    } else if (dismiss) {
      Navigator.maybePop(context);
    }
  }

  Widget draggable(Widget child) => GestureDetector(
    dragStartBehavior: DragStartBehavior.down,
    behavior: HitTestBehavior.opaque,
    onVerticalDragStart: start,
    onVerticalDragUpdate: move,
    onVerticalDragEnd: end,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showDragHandle) ...[
          draggable(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(CampusRadius.pill),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: CampusSpace.md),
        ],
        if (widget.scrollable) widget.child else Flexible(child: widget.child),
      ],
    );
    return ConstrainedBox(
      constraints: widget.constraints ?? const BoxConstraints(),
      child: Listener(
        onPointerCancel: (_) => end(),
        child: draggable(
          Material(
            color: CampusThemeData.of(context).card,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(CampusRadius.sheet),
            ),
            clipBehavior: Clip.antiAlias,
            child: !widget.scrollable
                ? content
                : SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        CampusSpace.xl,
                        CampusSpace.md,
                        CampusSpace.xl,
                        CampusSpace.xl +
                            MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: content,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showCampusBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool scrollable = true,
  bool showDragHandle = true,
  bool useSafeArea = true,
  bool useRootNavigator = false,
  BoxConstraints? constraints,
}) => _present<T>(
  context,
  CampusBottomSheet(
    scrollable: scrollable,
    constraints: constraints,
    showDragHandle: showDragHandle,
    child: Builder(builder: builder),
  ),
  sheet: true,
  useSafeArea: useSafeArea,
  useRootNavigator: useRootNavigator,
);

Future<T?> _present<T>(
  BuildContext context,
  Widget child, {
  bool sheet = false,
  bool useSafeArea = true,
  bool useRootNavigator = false,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final reduced = CampusMotion.reduced(context);
  return navigator.push(
    SpringRoute<T>(
      reduced: reduced,
      spring: sheet ? CampusMotion.sheetSpring : CampusMotion.snappySpring,
      barrierColor: const Color(0x55050912),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      pageBuilder: (_, animation, _) => themes.wrap(
        SafeArea(
          top: useSafeArea,
          left: useSafeArea,
          right: useSafeArea,
          bottom: !sheet,
          child: Align(
            alignment: sheet ? Alignment.bottomCenter : Alignment.center,
            child: reduced
                ? child
                : AnimatedBuilder(
                    animation: animation,
                    builder: (_, content) => sheet
                        ? FractionalTranslation(
                            translation: Offset(0, 1 - animation.value),
                            child: content,
                          )
                        : Transform.scale(
                            scale: .92 + .08 * animation.value,
                            child: content,
                          ),
                    child: child,
                  ),
          ),
        ),
      ),
    ),
  );
}

class CampusDialog extends StatelessWidget {
  const CampusDialog({
    super.key,
    required this.title,
    this.content,
    this.contentWidget,
    this.destructive = false,
    this.confirm = '确定',
    this.cancel = '取消',
  });
  final String title, confirm, cancel;
  final String? content;
  final Widget? contentWidget;
  final bool destructive;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24) + MediaQuery.viewInsetsOf(context),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Material(
        color: CampusThemeData.of(context).card,
        borderRadius: BorderRadius.circular(CampusRadius.sheet),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: CampusTokens.section,
                textAlign: TextAlign.center,
              ),
              if (contentWidget != null || content != null) ...[
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child:
                        contentWidget ??
                        Text(
                          content!,
                          style: CampusTokens.body,
                          textAlign: TextAlign.center,
                        ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: CampusButton(
                      variant: CampusButtonVariant.secondary,
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(cancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CampusButton(
                      destructive: destructive,
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(confirm),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<bool?> showCampusDialog(
  BuildContext context, {
  required String title,
  String? content,
  Widget? contentWidget,
  bool destructive = false,
  bool useRootNavigator = false,
  String confirm = '确定',
  String cancel = '取消',
}) => _present<bool>(
  context,
  CampusDialog(
    title: title,
    content: content,
    contentWidget: contentWidget,
    destructive: destructive,
    confirm: confirm,
    cancel: cancel,
  ),
  useRootNavigator: useRootNavigator,
);

abstract final class CampusToast {
  static OverlayEntry? _current;
  static Timer? _timer;
  static void show(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    _dismiss();
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        left: 20,
        right: 20,
        bottom:
            104 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
        child: IgnorePointer(
          child: Center(
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.inverseSurface,
                  borderRadius: BorderRadius.circular(CampusRadius.pill),
                ),
                child: Text(
                  message,
                  style: CampusTokens.body.copyWith(
                    inherit: false,
                    color: colors.onInverseSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(entry);
    _current = entry;
    _timer = Timer(const Duration(seconds: 2), _dismiss);
  }

  static void _dismiss() {
    _timer?.cancel();
    _current
      ?..remove()
      ..dispose();
    _current = null;
  }
}

enum CampusState { loading, empty, error, unsynced, stale }

class CampusStateView extends StatelessWidget {
  const CampusStateView(
    this.state, {
    super.key,
    this.message,
    this.cacheTime,
    this.actionLabel,
    this.onAction,
  });
  final CampusState state;
  final String? message, cacheTime, actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (state) {
      CampusState.loading => (Icons.hourglass_top, '正在加载'),
      CampusState.empty => (Icons.inbox_outlined, '暂无内容'),
      CampusState.error => (Icons.error_outline, '加载失败'),
      CampusState.unsynced => (Icons.cloud_off_outlined, '尚未同步'),
      CampusState.stale => (Icons.history, '当前显示缓存，数据可能已过期'),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state == CampusState.loading)
          const CampusSpinner(size: 30)
        else
          Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: CampusSpace.md),
        Text(label, style: CampusTokens.section, textAlign: TextAlign.center),
        if (message != null) Text(message!, textAlign: TextAlign.center),
        if (cacheTime != null)
          Text(
            '缓存时间 $cacheTime',
            style: CampusTokens.tabular(CampusTokens.caption),
          ),
        if (onAction != null)
          Padding(
            padding: const EdgeInsets.only(top: CampusSpace.md),
            child: CampusButton(
              onPressed: onAction,
              child: Text(actionLabel ?? '重试'),
            ),
          ),
      ],
    );
  }
}
