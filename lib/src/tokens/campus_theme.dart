import 'package:material_ui/material_ui.dart';

@immutable
class CampusThemeData extends ThemeExtension<CampusThemeData> {
  const CampusThemeData({
    required this.canvas,
    required this.card,
    required this.border,
  });
  final Color canvas, card, border;
  static CampusThemeData of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<CampusThemeData>() ??
        (theme.brightness == Brightness.dark
            ? CampusTheme.darkSurfaces
            : CampusTheme.lightSurfaces);
  }

  @override
  CampusThemeData copyWith({Color? canvas, Color? card, Color? border}) =>
      CampusThemeData(
        canvas: canvas ?? this.canvas,
        card: card ?? this.card,
        border: border ?? this.border,
      );
  @override
  CampusThemeData lerp(CampusThemeData? other, double t) => other == null
      ? this
      : CampusThemeData(
          canvas: Color.lerp(canvas, other.canvas, t)!,
          card: Color.lerp(card, other.card, t)!,
          border: Color.lerp(border, other.border, t)!,
        );
}

abstract final class CampusTheme {
  static const lightSurfaces = CampusThemeData(
    canvas: Color(0xfff2f2f7),
    card: Colors.white,
    border: Color(0x243c3c43),
  );
  static const darkSurfaces = CampusThemeData(
    canvas: Color(0xff111216),
    card: Color(0xff1c1c1e),
    border: Color(0x20ffffff),
  );
  static const blackSurfaces = CampusThemeData(
    canvas: Colors.black,
    card: Color(0xff121214),
    border: Color(0x20ffffff),
  );
  static ThemeData light({required Color seedColor}) =>
      _build(seedColor, lightSurfaces, Brightness.light);
  static ThemeData dark({required Color seedColor}) =>
      _build(seedColor, darkSurfaces, Brightness.dark);
  static ThemeData pureBlack({required Color seedColor}) =>
      _build(seedColor, blackSurfaces, Brightness.dark);
  static Color _accent(Color seed, Color card) {
    final source = HSLColor.fromColor(seed.withValues(alpha: 1));
    final hsl = source.withSaturation(
      source.saturation == 0 ? 0 : source.saturation.clamp(.68, 1),
    );
    final threshold = 4.5 * (card.computeLuminance() + .05) - .05;
    var accent = hsl.withLightness(source.lightness.clamp(.68, 1)).toColor();
    for (var step = 69; accent.computeLuminance() < threshold; step++) {
      accent = hsl.withLightness(step / 100).toColor();
    }
    return accent;
  }

  static ThemeData _build(
    Color seed,
    CampusThemeData surfaces,
    Brightness brightness,
  ) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: brightness == Brightness.dark
          ? _accent(seed, surfaces.card)
          : null,
      onPrimary: brightness == Brightness.dark ? Colors.black : null,
      onSurface: brightness == Brightness.dark
          ? const Color(0xfff4f5fa)
          : const Color(0xff191a20),
      onSurfaceVariant: brightness == Brightness.dark
          ? const Color(0xffbfc1cb)
          : const Color(0xff575963),
      surface: surfaces.card,
      outlineVariant: surfaces.border,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaces.canvas,
      cardColor: surfaces.card,
      dividerColor: surfaces.border,
      extensions: [surfaces],
      inputDecorationTheme: const InputDecorationThemeData(
        border: InputBorder.none,
      ),
    );
  }
}
