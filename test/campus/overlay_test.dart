import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/campus.dart';

void main() {
  Future<BuildContext> host(WidgetTester t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: Text('open'))));
    return t.element(find.text('open'));
  }

  testWidgets(
    'subtle menu keeps glass, disables actions and highlights danger',
    (t) async {
      final anchor = await host(t);
      final result = showCampusGlassMenu(
        anchor,
        expressive: false,
        items: const {1: 'refresh', 2: 'delete'},
        enabled: const {1: false},
        destructive: const {2},
        icons: const {2: Icons.delete},
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      final menu = find.byType(CampusGlassPopoverMenu<int>);
      final scale = find
          .ancestor(of: menu, matching: find.byType(ScaleTransition))
          .first;
      expect(
        t.widget<ScaleTransition>(scale).scale.value,
        inInclusiveRange(.96, 1.01),
      );
      await t.pump(const Duration(milliseconds: 130));
      expect(t.widget<ScaleTransition>(scale).scale.value, 1);
      expect(
        find.descendant(of: menu, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      final error = Theme.of(anchor).colorScheme.error;
      expect(t.widget<Text>(find.text('delete')).style!.color, error);
      expect(t.widget<Icon>(find.byIcon(Icons.delete)).color, error);
      await t.tap(find.text('refresh'));
      await t.pumpAndSettle();
      expect(menu, findsOneWidget);
      await t.tap(find.text('delete'));
      await t.pumpAndSettle();
      expect(await result, 2);
    },
  );

  testWidgets('dialog supports selectable content and error confirmation', (
    t,
  ) async {
    final context = await host(t);
    final result = showCampusDialog(
      context,
      title: 'delete',
      destructive: true,
      contentWidget: const SelectableText('data'),
    );
    await t.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    final button = find.widgetWithText(CampusButton, '确定');
    final decoration =
        t
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: button,
                        matching: find.byType(DecoratedBox),
                      )
                      .last,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, Theme.of(context).colorScheme.error);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(await result, true);
  });

  testWidgets('bounded sheet lets Expanded list own scrolling', (t) async {
    final context = await host(t);
    final closed = showCampusBottomSheet<void>(
      context,
      scrollable: false,
      constraints: const BoxConstraints(maxWidth: 300, maxHeight: 240),
      builder: (_) => Column(
        children: [
          const Text('title'),
          Expanded(
            child: ListView.builder(
              itemCount: 50,
              itemExtent: 48,
              itemBuilder: (_, i) => Text('item $i'),
            ),
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byType(CampusBottomSheet)), const Size(300, 240));
    await t.drag(find.byType(ListView), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(find.text('item 0').hitTestable(), findsNothing);
    expect(find.text('title').hitTestable(), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await closed;
    expect(find.byType(CampusBottomSheet), findsNothing);
    expect(t.takeException(), isNull);
  });
}
