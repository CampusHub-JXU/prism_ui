import 'package:prism_ui/campus.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/navigation_bar.dart' as prism;
import 'package:prism_ui/switch.dart' as prism;
import 'package:prism_ui/slider.dart' as prism;

Widget host(Widget child, {bool reduced = false}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: CampusMotionScope(
        reduceMotion: reduced,
        child: SizedBox(width: 300, child: child),
      ),
    ),
  ),
);

void main() {
  testWidgets('segments size to their labels in an unbounded toolbar', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        Row(
          children: [
            CampusGlassSegmentedControl<int>(
              items: const {0: '周', 1: '日'},
              value: 0,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final shortWidth = t
        .getSize(find.byType(CampusGlassSegmentedControl<int>))
        .width;
    expect(shortWidth.isFinite, isTrue);
    await t.pumpWidget(
      host(
        Row(
          children: [
            CampusGlassSegmentedControl<int>(
              items: const {0: '课程成绩', 1: '学业进度'},
              value: 0,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    expect(
      t.getSize(find.byType(CampusGlassSegmentedControl<int>)).width,
      greaterThan(shortWidth),
    );
  });

  test('unit springs overshoot lightly and snap to rest', () {
    for (final spring in [
      CampusMotion.snappySpring,
      CampusMotion.sheetSpring,
      CampusMotion.pressSpring,
    ]) {
      final simulation = CampusMotion.simulation(spring, 0, 1, 0);
      var peak = 0.0;
      var ms = 0;
      while (!simulation.isDone(ms / 1000) && ms < 500) {
        final x = simulation.x(ms / 1000);
        if (x > peak) peak = x;
        ms++;
      }
      expect(peak, inInclusiveRange(1.03, 1.05));
      expect(
        ms,
        spring == CampusMotion.pressSpring
            ? lessThan(250)
            : inInclusiveRange(300, 360),
      );
      expect(simulation.x(ms / 1000), 1);
      expect(simulation.dx(ms / 1000), 0);
    }
  });

  testWidgets(
    'reversing Travel carries momentum and reducing motion stops it',
    (t) async {
      int selected = 0;
      Widget selector(bool reduced) => host(
        StatefulBuilder(
          builder: (_, update) => CampusGlassSegmentedControl(
            items: const {0: 'A', 1: 'B', 2: 'C'},
            value: selected,
            onChanged: (v) => update(() => selected = v),
          ),
        ),
        reduced: reduced,
      );
      await t.pumpWidget(selector(false));
      final lens = find.byKey(const ValueKey('campus.lens'));
      double x() => t.getCenter(lens).dx;
      final origin = x();
      await t.tap(find.text('C'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 35));
      final before = x();
      expect(before, greaterThan(origin));
      await t.tap(find.text('A'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 5));
      expect(x(), greaterThan(before));
      await t.pumpWidget(selector(true));
      await t.pump();
      expect(x(), origin);
      expect(t.binding.transientCallbackCount, 0);
    },
  );
  for (final reduced in [false, true]) {
    testWidgets('solid and glass press, recovery and idle reduced=$reduced', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final variant in CampusButtonVariant.values)
                CampusButton(
                  variant: variant,
                  onPressed: () {},
                  child: Text(variant.name),
                ),
              CampusCard(onTap: () {}, child: const Text('card')),
              CampusGlassFloatingPill(
                onPressed: () {},
                child: const Text('pill'),
              ),
              CampusGlassIconButton(
                icon: Icons.add,
                label: 'add',
                onPressed: () {},
              ),
            ],
          ),
          reduced: reduced,
        ),
      );
      for (final name in [
        'primary',
        'secondary',
        'ghost',
        'card',
        'glass',
        'pill',
        'add',
      ]) {
        final glass = ['glass', 'pill', 'add'].contains(name);
        final target = name == 'add' ? find.byIcon(Icons.add) : find.text(name);
        final scale = t
            .widget<ScaleTransition>(
              find
                  .ancestor(of: target, matching: find.byType(ScaleTransition))
                  .first,
            )
            .scale;
        final gesture = await t.startGesture(t.getCenter(target));
        await t.pump();
        await t.pump(const Duration(milliseconds: 100));
        expect(
          scale.value,
          closeTo(
            reduced
                ? 1
                : glass
                ? 1.06
                : .97,
            .005,
          ),
        );
        expect(
          t
              .widgetList<prism.LiquidGlass>(find.byType(prism.LiquidGlass))
              .any((pane) => pane.pressed),
          glass && !reduced,
        );
        await gesture.up();
        await t.pumpAndSettle();
        expect(scale.value, 1);
        expect(t.binding.transientCallbackCount, 0);
      }
    });

    testWidgets(
      'thumb physics and endpoint haptic deduplication reduced=$reduced',
      (t) async {
        final feedback = <Object?>[];
        final messenger = t.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            feedback.add(call.arguments);
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        bool value = false;
        double fraction = .5;
        await t.pumpWidget(
          host(
            StatefulBuilder(
              builder: (_, update) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CampusSwitch(
                    value: value,
                    onChanged: (v) => update(() => value = v),
                  ),
                  CampusSlider(
                    value: fraction,
                    onChanged: (v) => update(() => fraction = v),
                  ),
                ],
              ),
            ),
            reduced: reduced,
          ),
        );
        final toggle = find.byType(CampusSwitch);
        final slider = find.byType(prism.Slider);
        expect(find.byType(prism.Switch), findsOneWidget);
        expect(slider, findsOneWidget);
        final lens = find.descendant(
          of: toggle,
          matching: find.byType(prism.LiquidGlass),
        );
        await t.tap(toggle);
        await t.pump();
        await t.pump();
        await t.pump(const Duration(milliseconds: 45));
        expect(value, isTrue);
        expect(lens, reduced ? findsNothing : findsOneWidget);
        final width = reduced ? 0 : t.getSize(lens).width;
        await t.pump(const Duration(milliseconds: 105));
        if (!reduced) expect(t.getSize(lens).width, greaterThan(width));
        await t.pumpAndSettle();
        expect(lens, findsNothing);
        await t.drag(toggle, const Offset(-45, 0));
        await t.pumpAndSettle();
        final g = await t.startGesture(t.getCenter(slider));
        await g.moveBy(const Offset(180, 0));
        await t.pump();
        expect(fraction, 1);
        await g.moveBy(const Offset(30, 0));
        await g.moveBy(const Offset(-410, 0));
        await t.pump();
        expect(fraction, 0);
        await g.up();
        await t.pumpAndSettle();
        expect(t.binding.transientCallbackCount, 0);
        expect(value, isFalse);
        expect(
          feedback,
          reduced
              ? isEmpty
              : equals([
                  'HapticFeedbackType.selectionClick',
                  'HapticFeedbackType.selectionClick',
                  'HapticFeedbackType.lightImpact',
                  'HapticFeedbackType.lightImpact',
                ]),
        );
      },
    );
  }
  testWidgets('compact rows can grow with content', (t) async {
    await t.pumpWidget(
      host(
        const CampusListGroup(
          children: [
            CampusListTile(title: 'Single'),
            CampusListTile(title: 'Double', subtitle: 'Detail'),
            CampusListTile(title: 'Long\nTitle\nWraps\nHere'),
          ],
        ),
      ),
    );
    final tiles = find.byType(CampusListTile);
    expect(t.getSize(tiles.first).height, 50);
    expect(t.getSize(tiles.at(1)).height, 64);
    expect(t.getSize(tiles.last).height, greaterThan(64));
  });
  for (final dock in [false, true]) {
    for (final reduced in [false, true]) {
      testWidgets('Travel and edge rebound dock=$dock reduced=$reduced', (
        t,
      ) async {
        int index = 0;
        final changes = <int>[];
        const labels = {0: 'Left', 1: 'Center', 2: 'Right'};
        await t.pumpWidget(
          host(
            StatefulBuilder(
              builder: (_, update) {
                void choose(int i) => update(() {
                  index = i;
                  changes.add(i);
                });
                return dock
                    ? CampusGlassDock(
                        destinations: [
                          for (final label in labels.values)
                            prism.NavigationDestination(
                              icon: const Icon(Icons.star),
                              label: label,
                            ),
                        ],
                        index: index,
                        onChanged: choose,
                      )
                    : CampusGlassSegmentedControl(
                        items: labels,
                        value: index,
                        onChanged: choose,
                      );
              },
            ),
            reduced: reduced,
          ),
        );
        final selector = find.byType(
          dock ? CampusGlassDock : CampusGlassSegmentedControl<int>,
        );
        double lensX() => t
            .getCenter(
              find
                  .descendant(
                    of: selector,
                    matching: find.byType(PositionedDirectional),
                  )
                  .first,
            )
            .dx;
        await t.tap(find.text('Center'));
        await t.pumpAndSettle();
        expect(index, 1);
        final center = t.getCenter(selector);
        if (dock) {
          final start = lensX();
          final pointer = await t.startGesture(center);
          await t.pumpAndSettle();
          expect(
            find.byType(prism.LiquidGlass),
            reduced ? findsNothing : findsNWidgets(3),
          );
          await pointer.moveBy(const Offset(180, 0));
          await t.pumpAndSettle();
          expect(lensX(), greaterThan(start));
          expect(changes, [1]);
          await pointer.cancel();
          await t.pumpAndSettle();
          expect(lensX(), closeTo(start, .01));
          expect(changes, [1]);
          await t.drag(selector, const Offset(-180, 0));
          await t.pumpAndSettle();
          expect(changes, [1, 0]);
          return;
        }
        final pointer = await t.startGesture(center);
        await t.pump();
        await t.pump(const Duration(milliseconds: 250));
        double lensScale(int axis) => t
            .widget<Transform>(find.byKey(const ValueKey('campus.lens')))
            .transform
            .entry(axis, axis);
        expect(lensScale(0), closeTo(reduced ? 1 : 1.07, .005));
        expect(lensScale(1), closeTo(reduced ? 1 : 1.07, .005));
        await pointer.moveBy(const Offset(35, 0));
        await t.pump();
        await pointer.moveBy(const Offset(30, 0));
        await t.pump();
        expect(lensX(), closeTo(center.dx + 65, .5));
        expect(lensScale(0), reduced ? equals(1) : greaterThan(1.1));
        expect(lensScale(1), reduced ? equals(1) : lessThan(1.07));
        expect(changes, [1]);
        await pointer.up();
        await t.pumpAndSettle();
        expect(changes, [1, 2]);
        expect(lensX(), closeTo(center.dx + 100, .5));
        expect(lensScale(0), 1);
        expect(lensScale(1), 1);
        expect(t.binding.transientCallbackCount, 0);
        for (final direction in [1, -1]) {
          final drag = await t.startGesture(center);
          await drag.moveBy(Offset(direction * 250, 0));
          await t.pump();
          await drag.up();
          await t.pumpAndSettle();
          expect(lensScale(0), 1);
          expect(lensScale(1), 1);
        }
        expect(index, 0);
        final cancel = await t.startGesture(center);
        await cancel.moveBy(const Offset(80, 0));
        await t.pump();
        await cancel.cancel();
        await t.pumpAndSettle();
        expect(index, 0);
      });
    }
  }
  testWidgets('Share uses one pane, expands once and cancels safely', (
    t,
  ) async {
    int taps = 0;
    await t.pumpWidget(
      host(
        Center(
          child: CampusGlassButtonGroup(
            children: [
              CampusGlassIconButton(
                icon: Icons.add,
                label: 'Add',
                onPressed: () => taps++,
              ),
              CampusGlassIconButton(
                icon: Icons.remove,
                label: 'Remove',
                onPressed: () => taps--,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(prism.LiquidGlass), findsOneWidget);
    final button = find.byIcon(Icons.add);
    final scales = find.ancestor(
      of: button,
      matching: find.byType(ScaleTransition),
    );
    Iterable<double> values() =>
        t.widgetList<ScaleTransition>(scales).map((s) => s.scale.value);
    final gesture = await t.startGesture(t.getCenter(button));
    await t.pump(const Duration(milliseconds: 120));
    await t.pump(const Duration(milliseconds: 120));
    expect(values().where((v) => v > 1), hasLength(1));
    expect(
      t.widget<prism.LiquidGlass>(find.byType(prism.LiquidGlass)).pressed,
      isTrue,
    );
    await gesture.cancel();
    await t.pumpAndSettle();
    expect(taps, 0);
    await t.tap(button);
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect(values().where((v) => v > 1), hasLength(1));
    await t.pumpAndSettle();
    expect(values(), everyElement(1));
    expect(taps, 1);
    await t.tap(find.byIcon(Icons.remove));
    await t.pumpAndSettle();
    expect(taps, 0);
  });

  testWidgets(
    'switch drag and tap, slider range, focus ring and reduced spinner',
    (t) async {
      bool enabled = false;
      double value = 12;
      String text = '';
      await t.pumpWidget(
        host(
          StatefulBuilder(
            builder: (_, update) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CampusSwitch(
                  value: enabled,
                  onChanged: (v) => update(() => enabled = v),
                ),
                CampusSlider(
                  value: value,
                  min: 10,
                  max: 20,
                  onChanged: (v) => update(() => value = v),
                ),
                CampusTextField(onChanged: (v) => text = v),
                const CampusSpinner(),
              ],
            ),
          ),
          reduced: true,
        ),
      );
      await t.drag(find.byType(CampusSwitch), const Offset(35, 0));
      await t.pumpAndSettle();
      expect(enabled, isTrue);
      await t.tap(find.byType(CampusSwitch));
      await t.pumpAndSettle();
      expect(enabled, isFalse);
      await t.tap(find.byType(CampusSlider));
      await t.pumpAndSettle();
      expect(value, 15);
      await t.drag(find.byType(CampusSlider), const Offset(-200, 0));
      await t.pumpAndSettle();
      expect(value, 10);
      await t.enterText(find.byType(TextField), 'abc');
      await t.pump(const Duration(milliseconds: 120));
      expect(text, 'abc');
      final field = t.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.focusedBorder, InputBorder.none);
      final box = t.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(CampusTextField),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect((box.decoration! as BoxDecoration).boxShadow, isNotEmpty);
      expect(find.byType(prism.LiquidGlass), findsNothing);
    },
  );
}
