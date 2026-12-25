import 'dart:ui' as ui;

import 'package:prism_ui/campus.dart';
import 'package:prism_ui/popup.dart' show AnchoredPopupRoute, PopupMenuCard;
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (enabled, quality, reduced, open, close) in [
    (false, prism.LiquidGlassQuality.standard, false, 0, 0),
    (true, prism.LiquidGlassQuality.standard, false, 170, 110),
    (true, prism.LiquidGlassQuality.ultra, false, 450, 290),
    (true, prism.LiquidGlassQuality.ultra, true, 0, 0),
  ]) {
    testWidgets('menu $quality enabled=$enabled reduced=$reduced', (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CampusMotionScope(
              reduceMotion: reduced,
              child: prism.LiquidGlassScope(
                enabled: enabled,
                quality: quality,
                child: const Align(
                  alignment: Alignment.topRight,
                  child: SizedBox.square(dimension: 48, child: Text('anchor')),
                ),
              ),
            ),
          ),
        ),
      );
      final result = showCampusGlassMenu(
        t.element(find.text('anchor')),
        items: const {1: 'pick'},
      );
      await t.pump();
      final menu = find.byType(CampusGlassPopoverMenu<int>);
      final route = ModalRoute.of(t.element(menu))! as AnchoredPopupRoute<int>;
      expect(route.transitionDuration.inMilliseconds, open);
      expect(route.reverseTransitionDuration.inMilliseconds, close);
      expect(route.expressive, open == 450);
      if (route.expressive) {
        expect(route.morphFromAnchor, isTrue);
        await t.pump(const Duration(milliseconds: 70));
        expect(
          t.widget<PopupMenuCard>(find.byType(PopupMenuCard)).bare,
          isTrue,
        );
        expect(find.byType(BackdropFilter), findsNothing);
      }
      await t.pumpAndSettle();
      expect(
        find.byType(PopupMenuCard),
        open == 0 ? findsNothing : findsOneWidget,
      );
      if (open == 0) expect(find.byType(BackdropFilter), findsNothing);
      await t.tap(find.text('pick'));
      if (route.expressive) {
        await t.pump();
        await t.pump(const Duration(milliseconds: 150));
        expect(menu, findsOneWidget);
        await t.pump(const Duration(milliseconds: 150));
        await t.pump();
        expect(menu, findsNothing);
        expect(find.text('anchor'), findsOneWidget);
      }
      await t.pumpAndSettle();
      expect(await result, 1);
    });
  }
  for (final (reduced, dark) in [
    (false, false),
    (false, true),
    (true, false),
  ]) {
    testWidgets(
      'popup blurs detail but transmits broad bands, reduced=$reduced dark=$dark',
      (t) async {
        final frame = GlobalKey();
        int? picked;
        await t.pumpWidget(
          RepaintBoundary(
            key: frame,
            child: MaterialApp(
              theme: dark ? ThemeData.dark() : ThemeData.light(),
              home: Scaffold(
                body: CampusMotionScope(
                  reduceMotion: reduced,
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(painter: _Bands()),
                      ),
                      Positioned(
                        left: 80,
                        top: 30,
                        child: Builder(
                          builder: (context) => TextButton(
                            onPressed: () async {
                              picked = await showCampusGlassMenu(
                                context,
                                items: {for (int i = 0; i < 24; i++) i: 'W$i'},
                                selected: 2,
                                icons: const {2: Icons.today},
                              );
                            },
                            child: const Text('open'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pump();
        if (!reduced) {
          expect(
            find.descendant(
              of: find.byType(CampusGlassPopoverMenu<int>),
              matching: find.byType(BackdropFilter),
            ),
            findsNothing,
          );
          expect(
            t.widget<PopupMenuCard>(find.byType(PopupMenuCard)).bare,
            isTrue,
          );
        }
        await t.pumpAndSettle();
        if (!reduced) {
          final card = t.widget<PopupMenuCard>(find.byType(PopupMenuCard));
          expect(card.bare, isFalse);
          expect(card.shadows, isNotEmpty);
          expect(card.rim, isNotNull);
        }
        final panel = find.byType(CampusGlassPopoverMenu<int>);
        final bounds = t.getRect(panel);
        expect(bounds.height, 400);
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(find.byIcon(Icons.today), findsOneWidget);
        final scheme = Theme.of(t.element(panel)).colorScheme;
        final ink = t.widget<Icon>(find.byIcon(Icons.today)).color!;
        expect(t.widget<Text>(find.text('W2')).style!.color, ink);
        if (dark) {
          expect(
            (ink.computeLuminance() + .05) /
                (scheme.surface.computeLuminance() + .05),
            greaterThan(4.5),
          );
        } else {
          final selected = Color.alphaBlend(
            scheme.primary.withValues(alpha: .14),
            scheme.surfaceContainerHigh,
          );
          expect(ink, Color.lerp(scheme.primary, scheme.onSurface, .18));
          expect(
            (selected.computeLuminance() + .05) /
                (ink.computeLuminance() + .05),
            greaterThan(4.5),
          );
        }
        expect(
          find.descendant(of: panel, matching: find.byType(BackdropFilter)),
          reduced ? findsNothing : findsOneWidget,
        );
        final pixels = await t.runAsync(() async {
          final boundary =
              frame.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          try {
            return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          } finally {
            image.dispose();
          }
        });
        final stride = t.getSize(find.byKey(frame)).width.toInt();
        int red(int x, int y) => pixels!.getUint8((y * stride + x) * 4);
        // Same four-pixel stripes inside and outside the menu, away from text.
        expect((red(401, 301) - red(401, 305)).abs(), greaterThan(240));
        expect((red(250, 301) - red(250, 305)).abs(), lessThan(8));
        expect(
          red(250, 410) - red(250, 120),
          reduced ? equals(0) : greaterThan(10),
        );
        await t.ensureVisible(find.text('W23'));
        await t.pumpAndSettle();
        await t.tap(find.text('W23'));
        await t.pumpAndSettle();
        expect(picked, 23);
      },
    );
  }
}

class _Bands extends CustomPainter {
  const _Bands();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.white, BlendMode.src);
    final black = Paint()..color = Colors.black;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 260), black);
    for (double y = 260; y < 360; y += 8) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 4), black);
    }
  }

  @override
  bool shouldRepaint(_Bands oldDelegate) => false;
}
