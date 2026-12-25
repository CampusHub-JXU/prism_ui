import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/campus.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/navigation_bar.dart' as prism;
import 'package:prism_ui/navigation_dock.dart' as prism;
import 'package:prism_ui/popup.dart' as prism;

void main() {
  testWidgets('glass levels update buttons, dock and menu together', (
    tester,
  ) async {
    final styles = <List<prism.LiquidGlassStyle>>[];
    for (final level in CampusGlassLevel.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: CampusGlassScope(
            level: level,
            child: Scaffold(
              body: Column(
                children: [
                  CampusGlassIconButton(
                    icon: Icons.search,
                    label: 'Search',
                    onPressed: () {},
                  ),
                  CampusGlassDock(
                    lowHaze: true,
                    destinations: [
                      for (final label in ['Home', 'Tools', 'Me'])
                        prism.NavigationDestination(
                          icon: const Icon(Icons.home),
                          label: label,
                        ),
                    ],
                    index: 0,
                    onChanged: (_) {},
                  ),
                  CampusGlassSegmentedControl<int>(
                    items: const {1: 'Week', 2: 'Day'},
                    value: 1,
                    onChanged: (_) {},
                  ),
                  CampusGlassPopoverMenu(
                    items: const {1: 'Week'},
                    onSelected: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      styles.add(
        tester
            .widgetList<prism.LiquidGlass>(find.byType(prism.LiquidGlass))
            .map((w) => w.style)
            .toList()
          ..add(
            tester
                .widget<prism.NavigationDock>(find.byType(prism.NavigationDock))
                .lensStyle!,
          )
          ..add(
            tester
                .widget<prism.PopupMenuCard>(find.byType(prism.PopupMenuCard))
                .glass!,
          ),
      );
    }
    final [clear, balanced, frosted] = styles;
    expect(balanced.length, 6);
    for (var i = 0; i < balanced.length; i++) {
      final preset = balanced[i];
      expect(clear[i].tint.a, lessThan(preset.tint.a));
      expect(frosted[i].tint.a, greaterThan(preset.tint.a));
      expect(frosted[i].haze, greaterThanOrEqualTo(preset.haze));
      expect(clear[i].blur, lessThanOrEqualTo(preset.blur));
      expect(frosted[i].blur, greaterThan(preset.blur));
      for (final style in [clear[i], preset, frosted[i]]) {
        if (style.haze > 0) expect(style.hazeBlur, greaterThan(0));
        expect(style.refraction, preset.refraction);
      }
    }
    for (final styles in [clear, balanced, frosted]) {
      expect(styles.last.blur, greaterThanOrEqualTo(14));
    }
  });
}
