import 'package:prism_ui/campus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('geometry and tabular type', () {
    expect(
      [
        CampusRadius.dense,
        CampusRadius.sm,
        CampusRadius.md,
        CampusRadius.lg,
        CampusRadius.sheet,
        CampusRadius.pill,
      ],
      [10, 12, 12, 20, 24, 999],
    );
    expect(
      [
        CampusSpace.xs,
        CampusSpace.sm,
        CampusSpace.md,
        CampusSpace.lg,
        CampusSpace.xl,
        CampusSpace.xxl,
      ],
      [4, 8, 12, 16, 20, 24],
    );
    expect(CampusTokens.divider, lessThan(CampusTokens.stroke));
    expect(
      CampusTokens.tabular(CampusTokens.title).fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(CampusTokens.tabular(CampusTokens.title).fontSize, 22);
  });
  test('seeded surface palettes and extension interpolation', () {
    const seed = Colors.orange;
    final light = CampusTheme.light(seedColor: seed),
        dark = CampusTheme.dark(seedColor: seed),
        black = CampusTheme.pureBlack(seedColor: seed);
    expect(light.cardColor, Colors.white);
    expect(light.scaffoldBackgroundColor, const Color(0xfff2f2f7));
    expect(dark.scaffoldBackgroundColor, const Color(0xff111216));
    expect(dark.cardColor, const Color(0xFF1C1C1E));
    expect(dark.brightness, Brightness.dark);
    expect(
      dark.cardColor.computeLuminance(),
      greaterThan(dark.scaffoldBackgroundColor.computeLuminance()),
    );
    expect(black.scaffoldBackgroundColor, Colors.black);
    expect(black.cardColor, const Color(0xFF121214));
    for (final theme in [light, dark, black]) {
      final tokens = theme.extension<CampusThemeData>()!;
      expect(tokens.card, theme.colorScheme.surface);
      expect(tokens.border, theme.dividerColor);
      expect(tokens.border, isNot(tokens.card));
      expect(
        tokens.lerp(tokens.copyWith(border: Colors.red), 1).border.toARGB32(),
        Colors.red.toARGB32(),
      );
    }
  });
  test('dark accents preserve hue and meet contrast on both surfaces', () {
    for (final seed in const [
      Color(0xff8b1a2d),
      Color(0xff000088),
      Colors.black,
      Colors.white,
      Colors.grey,
      Colors.green,
    ]) {
      for (final theme in [
        CampusTheme.dark(seedColor: seed),
        CampusTheme.pureBlack(seedColor: seed),
      ]) {
        final accent = theme.colorScheme.primary;
        for (final base in [
          theme.cardColor,
          theme.scaffoldBackgroundColor,
          theme.colorScheme.onPrimary,
        ]) {
          expect(
            (accent.computeLuminance() + .05) / (base.computeLuminance() + .05),
            greaterThanOrEqualTo(4.5),
          );
        }
        expect(
          HSLColor.fromColor(accent).hue,
          closeTo(HSLColor.fromColor(seed).hue, 1),
        );
      }
    }
  });
  testWidgets('system accessibility overrides local full motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: CampusMotionScope(reduceMotion: false, child: SizedBox()),
      ),
    );
    final context = tester.element(find.byType(SizedBox));
    expect(CampusMotion.reduced(context), isTrue);
    expect(CampusMotion.curve(context), Curves.linear);
    expect(CampusMotion.duration(context), CampusMotion.lightDuration);
  });
}
