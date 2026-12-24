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
      ? const Color(0xff101116)
      : Colors.white,
  surfaceContainerHighest: c.surfaceContainerHighest,
  surfaceBright: c.brightness == Brightness.dark
      ? const Color(0xff202127)
      : Colors.white,
);

class CampusPrismTheme extends StatelessWidget {
  const CampusPrismTheme({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = CampusMotion.reduced(context);
    return prism.Theme(
      data: prism.ThemeData(
        colorScheme: prismColors(Theme.of(context).colorScheme),
        tapTargetSize: prism.TapTargetSize.padded,
      ),
      child: prism.LiquidGlassScope(
        enabled: !reduced,
        quality: prism.LiquidGlassScope.qualityOf(context),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child,
        ),
      ),
    );
  }
}
