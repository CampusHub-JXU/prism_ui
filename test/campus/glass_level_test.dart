import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/campus.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;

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
                        NavigationDestination(
                          icon: const Icon(Icons.home),
                          label: label,
                        ),
                    ],
                    index: 0,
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
            .toList(),
      );
    }
    final [clear, balanced, frosted] = styles;
    expect(balanced.length, 4);
    for (var i = 0; i < balanced.length; i++) {
      expect(clear[i].tint.a, lessThan(balanced[i].tint.a));
      expect(balanced[i].tint.a, lessThan(frosted[i].tint.a));
      expect(clear[i].blur, lessThan(frosted[i].blur));
      expect(
        clear[i].refraction.abs(),
        greaterThan(frosted[i].refraction.abs()),
      );
    }
  });
}
