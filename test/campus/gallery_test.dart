import 'package:prism_ui/icons/icons.dart' as prism;
import 'package:prism_ui/search_field.dart' as prism;
import 'package:prism_ui/src/prism/theme.dart';
import 'dart:async';
import 'package:prism_ui/campus.dart';
import 'package:prism_ui/campus_gallery.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/popup.dart' as prism;

// Full motion includes a repeating spinner, so advance finite transitions only.
Future<void> advance(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 550));
  await t.pump();
}

Future<void> tap(WidgetTester t, String label) async {
  final target = find.text(label);
  if (target.hitTestable().evaluate().isEmpty) {
    await Scrollable.ensureVisible(t.element(target), alignment: .5);
    await t.pump();
  }
  expect(target.hitTestable(), findsOneWidget);
  await t.tap(target);
  await advance(t);
}

void main() {
  for (final reduced in [false, true]) {
    testWidgets(
      'popover pivot, reverse, sheet rebound and fling reduced=$reduced',
      (t) async {
        final trigger = GlobalKey();
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CampusMotionScope(
                reduceMotion: reduced,
                child: Align(
                  alignment: const Alignment(.82, .8),
                  child: Builder(
                    key: trigger,
                    builder: (context) => CampusButton(
                      onPressed: () => showCampusGlassMenu(
                        context,
                        items: const {1: 'Choose', 2: 'Other'},
                      ),
                      child: const Text('Menu'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final anchor = t.getCenter(find.byKey(trigger));
        await t.tap(find.text('Menu'));
        await t.pump();
        final panel = find.byKey(const ValueKey('campus.popover'));
        final route = ModalRoute.of(t.element(panel))!;
        expect(route, isA<prism.AnchoredPopupRoute<int>>());
        expect(route.animation!.value, reduced ? 1 : 0);
        await t.pump(const Duration(milliseconds: 150));
        expect(
          route.animation!.value,
          reduced ? equals(1) : closeTo(1 / 3, .001),
        );
        await t.pumpAndSettle();
        final bounds = t.getRect(panel);
        expect(bounds.bottom, lessThan(anchor.dy));
        expect(anchor.dx, inInclusiveRange(bounds.left, bounds.right));
        await t.tapAt(const Offset(10, 10));
        await t.pump();
        await t.pump(const Duration(milliseconds: 45));
        if (!reduced) {
          expect(
            route.reverseTransitionDuration,
            const Duration(milliseconds: 290),
          );
          expect(route.animation!.value, closeTo(1 - 45 / 290, .001));
        }
        await t.pumpAndSettle();
        expect(panel, findsNothing);
        unawaited(
          showCampusBottomSheet<void>(
            trigger.currentContext!,
            builder: (_) => const SizedBox(height: 220),
          ),
        );
        await t.pump();
        final sheet = find.byType(CampusBottomSheet);
        final entering = t.getTopLeft(sheet).dy;
        await t.pumpAndSettle();
        final rest = t.getTopLeft(sheet).dy;
        expect(entering, reduced ? equals(rest) : greaterThan(rest));
        final handle = Offset(400, rest + 24);
        final finger = await t.startGesture(handle);
        await finger.moveBy(const Offset(0, 22));
        await finger.moveBy(const Offset(0, 36));
        await t.pump();
        expect(
          t.getTopLeft(sheet).dy - rest,
          reduced ? equals(0) : inExclusiveRange(0, 58),
        );
        await finger.up();
        await t.pumpAndSettle();
        expect(t.getTopLeft(sheet).dy, rest);
        await t.flingFrom(handle, const Offset(0, 85), 1400);
        await t.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(t.binding.transientCallbackCount, 0);
      },
    );
  }
  for (final (mode, black, canvas) in const [
    (ThemeMode.light, false, Color(0xfff2f2f7)),
    (ThemeMode.dark, false, Color(0xff111216)),
    (ThemeMode.dark, true, Colors.black),
  ]) {
    for (final reduced in [false, true]) {
      testWidgets('gallery $mode black=$black reduced=$reduced', (t) async {
        await t.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(
          MaterialApp(
            home: CampusUiGalleryPage(
              seedColor: const Color(0xff8b1a2d),
              themeMode: mode,
              pureBlack: black,
              reduceMotion: reduced,
            ),
          ),
        );
        await advance(t);
        final bar = find.byType(CampusAppBar),
            dock = find.byType(CampusGlassDock),
            glass = find.byType(prism.LiquidGlass);
        final before = t.getRect(dock);
        expect(Theme.of(t.element(bar)).scaffoldBackgroundColor, canvas);
        expect(t.widget<CampusGlassDock>(dock).destinations, hasLength(3));
        expect(
          find.descendant(
            of: find.byType(SingleChildScrollView).first,
            matching: dock,
          ),
          findsNothing,
        );
        expect(glass, reduced ? findsNothing : findsWidgets);
        expect(prism.LiquidGlassScope.of(t.element(dock)), !reduced);
        final search = find.byType(CampusGlassSearchBar);
        final searchBox = t.getRect(search);
        final bell = find.widgetWithIcon(
          CampusGlassIconButton,
          Icons.notifications_none,
        );
        expect(searchBox.height, 48);
        expect(t.getRect(bell).height, 48);
        expect(t.getCenter(bell).dy, searchBox.center.dy);
        final icon = t.getRect(find.byType(prism.GlyphIcon).first);
        expect(icon.center.dy, searchBox.center.dy);
        expect(icon.left - searchBox.left, 12);
        final hint = t.getRect(find.text('搜索样例'));
        expect(hint.left - icon.right, 4);
        expect(hint.center.dy, closeTo(searchBox.center.dy, .5));
        if (!reduced) {
          final searchStyle = t
              .widget<prism.LiquidGlass>(
                find.descendant(of: search, matching: glass),
              )
              .style;
          final colors = prismColors(Theme.of(t.element(search)).colorScheme);
          expect(find.byType(prism.SearchField), findsOneWidget);
          expect(searchStyle, prism.LiquidGlassStyle.pill(colors));
          expect(
            t
                .widget<prism.LiquidGlass>(
                  find.descendant(of: bell, matching: glass),
                )
                .style,
            prism.LiquidGlassStyle.regular(colors),
          );
          expect(
            t.widgetList<prism.LiquidGlass>(glass).map((p) => p.style),
            contains(prism.LiquidGlassStyle.lens(colors)),
          );
        }
        for (final type in [
          Switch,
          FilledButton,
          OutlinedButton,
          FilterChip,
          Slider,
          CircularProgressIndicator,
          LinearProgressIndicator,
          AlertDialog,
        ]) {
          expect(find.byType(type), findsNothing);
        }
        await t.tap(find.byIcon(Icons.more_horiz));
        await advance(t);
        final menu = find.byType(CampusGlassPopoverMenu<bool>);
        expect(Theme.of(t.element(menu)).scaffoldBackgroundColor, canvas);
        expect(
          find.descendant(of: menu, matching: find.byType(prism.PopupMenuCard)),
          reduced ? findsNothing : findsOneWidget,
        );
        await tap(t, '全部已读');
        expect(
          t
              .widget<CampusGlassIconButton>(
                find.widgetWithIcon(
                  CampusGlassIconButton,
                  Icons.notifications_none,
                ),
              )
              .unread,
          isFalse,
        );
        await t.drag(find.text('今天'), const Offset(162, 0));
        await advance(t);
        expect(find.text('本月 · 概览'), findsOneWidget);
        await t.tapAt(t.getTopLeft(search) + const Offset(24, 8));
        await advance(t);
        expect(t.testTextInput.isVisible, isTrue);
        expect(t.getSize(search), searchBox.size);
        await t.enterText(
          find.descendant(
            of: find.byType(CampusGlassSearchBar),
            matching: find.byType(EditableText),
          ),
          '设计',
        );
        await t.pump();
        expect(find.text('搜索 · 设计'), findsOneWidget);
        final input = find.descendant(
          of: search,
          matching: find.byType(EditableText),
        );
        expect(t.getCenter(input).dy, closeTo(t.getCenter(search).dy, .5));
        expect(t.getRect(search).right - t.getRect(input).right, 53);
        expect(
          find.descendant(
            of: search,
            matching: find.byWidgetPredicate(
              (w) => w is prism.GlyphIcon && w.glyph == prism.Glyphs.clearField,
            ),
          ),
          findsOneWidget,
        );
        await t.testTextInput.receiveAction(TextInputAction.search);
        await advance(t);
        await tap(t, '组件');
        expect(t.getRect(dock), before);
        expect(t.widget<CampusAppBar>(bar).titleOpacity!.value, 0);
        expect(find.text('课前提醒').hitTestable(), findsOneWidget);
        await t.tap(find.byType(CampusSwitch).last);
        await advance(t);
        expect(
          t.widget<CampusSwitch>(find.byType(CampusSwitch).last).value,
          isFalse,
        );
        await t.drag(find.byType(CampusSlider), const Offset(105, 0));
        await advance(t);
        expect(
          t.widget<CampusProgressBar>(find.byType(CampusProgressBar)).value,
          greaterThan(.85),
        );
        expect(t.getSize(find.byType(CampusProgressBar)).height, 3);
        expect(find.byType(CampusSpinner), findsOneWidget);
        await t.enterText(
          find.descendant(
            of: find.byType(CampusTextField),
            matching: find.byType(TextField),
          ),
          '数学',
        );
        await advance(t);
        expect(find.text('数学'), findsOneWidget);
        final field = find.byType(CampusTextField);
        expect(
          t
              .getCenter(
                find.descendant(of: field, matching: find.byType(EditableText)),
              )
              .dy,
          closeTo(t.getCenter(field).dy, .5),
        );
        for (final label in ['主要', '次要', '文字', '玻璃']) {
          await tap(t, label);
          expect(find.textContaining('已选择 '), findsOneWidget);
        }
        await tap(t, '状态');
        expect(t.getRect(dock), before);
        await tap(t, '底部面板');
        expect(find.byType(CampusBottomSheet), findsOneWidget);
        await tap(t, '完成');
        expect(find.byType(CampusBottomSheet), findsNothing);
        await tap(t, '强调色');
        bool selected() => t
            .widget<CampusChip>(find.widgetWithText(CampusChip, '强调色'))
            .selected;
        await tap(t, '确认弹窗');
        expect(find.byType(CampusDialog), findsOneWidget);
        await tap(t, '取消');
        expect(selected(), isTrue);
        await tap(t, '确认弹窗');
        await tap(t, '确定');
        expect(selected(), isFalse);
        await tap(t, '轻提示');
        expect(find.text('这是轻提示'), findsOneWidget);
        for (final (label, description) in [
          ('加载', '正在加载'),
          ('空白', '暂无内容'),
          ('错误', '加载失败'),
          ('未同步', '尚未同步'),
          ('缓存', '当前显示缓存，数据可能已过期'),
        ]) {
          await tap(t, label);
          expect(find.text(description), findsOneWidget);
          expect(
            find.textContaining('缓存时间'),
            label == '缓存' ? findsOneWidget : findsNothing,
          );
        }
        final scroll = t
            .widget<SingleChildScrollView>(
              find.byType(SingleChildScrollView).first,
            )
            .controller!;
        scroll.jumpTo(scroll.position.maxScrollExtent);
        await t.pump();
        final refresh = find.widgetWithText(CampusButton, '模拟刷新');
        expect(t.getRect(refresh).bottom, lessThan(t.getRect(dock).top));
        expect(refresh.hitTestable(), findsOneWidget);
        await tap(t, '模拟刷新');
        expect(find.text('正在加载'), findsOneWidget);
        await tap(t, '概览');
        expect(t.widget<CampusAppBar>(bar).titleOpacity!.value, 1);
        await t.tap(find.byIcon(Icons.brightness_6_outlined));
        await advance(t);
        expect(Theme.of(t.element(bar)).scaffoldBackgroundColor, isNot(canvas));
        await tap(t, '纯黑');
        expect(Theme.of(t.element(bar)).scaffoldBackgroundColor, Colors.black);
        await tap(t, '减弱动态效果');
        expect(glass, reduced ? findsWidgets : findsNothing);
        expect(t.takeException(), isNull);
      });
    }
  }
  testWidgets('dismiss anchored menu and return via glass back button', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => CampusButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const CampusUiGalleryPage(),
              ),
            ),
            child: const Text('打开'),
          ),
        ),
      ),
    );
    await tap(t, '打开');
    await t.tap(find.byIcon(Icons.more_horiz));
    await advance(t);
    await t.tapAt(const Offset(8, 100));
    await advance(t);
    expect(find.text('全部已读'), findsNothing);
    await t.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await advance(t);
    expect(find.text('打开'), findsOneWidget);
  });
}
