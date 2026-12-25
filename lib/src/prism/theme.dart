import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/theme_data.dart' as prism;

import '../tokens/campus_motion.dart';

prism.ColorScheme prismColors(ColorScheme c) => prism.ColorScheme(
  brightness: c.brightness,
  primary: c.primary,
  onPrimary: c.onPrimary,
  primaryContainer: c.primaryContainer,
  onPrimaryContainer: c.onPrimaryContainer,
  secondary: c.secondary,
  onSecondary: c.onSecondary,
  error: c.error,
  onError: c.onError,
  surface: c.surface,
  onSurface: c.onSurface,
  onSurfaceVariant: c.onSurfaceVariant,
  surfaceContainer: c.brightness == Brightness.dark
      ? c.surfaceContainer
      : Colors.white,
  surfaceContainerHighest: c.surfaceContainerHighest,
  surfaceBright: c.brightness == Brightness.dark
      ? c.surfaceBright
      : Colors.white,
);

class CampusPrismTheme extends StatelessWidget {
  const CampusPrismTheme({super.key, required this.child});
  final Widget child;

  static bool ultra(BuildContext context) =>
      glassEnabled(context) &&
      prism.LiquidGlassScope.qualityOf(context) ==
          prism.LiquidGlassQuality.ultra;

  static bool glassEnabled(BuildContext context) =>
      !CampusMotion.reduced(context) &&
      (context
              .dependOnInheritedWidgetOfExactType<prism.LiquidGlassScope>()
              ?.enabled ??
          true);

  @override
  Widget build(BuildContext context) {
    final reduced = CampusMotion.reduced(context);
    return prism.Theme(
      data: prism.ThemeData(
        colorScheme: prismColors(Theme.of(context).colorScheme),
        tapTargetSize: prism.TapTargetSize.padded,
      ),
      child: prism.LiquidGlassScope(
        enabled: glassEnabled(context),
        quality: prism.LiquidGlassScope.qualityOf(context),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child,
        ),
      ),
    );
  }
}
