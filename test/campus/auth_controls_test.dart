import 'dart:typed_data';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/campus.dart';
import 'package:prism_ui/checkbox.dart' as prism;

Uint8List _tinyPng() => Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  testWidgets('CampusTextField supports prefix icon and helper text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const CampusTextField(
          hint: '学号',
          helperText: '请输入学号',
          prefixIcon: Icon(Icons.person_outline),
        ),
      ),
    );
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.text('学号'), findsOneWidget);
    expect(find.text('请输入学号'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CampusPasswordField toggles obscureText cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const CampusPasswordField(hint: '密码')));

    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('显示密码'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );
    await tester.tap(find.byTooltip('隐藏密码'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
  });

  testWidgets('CampusCheckboxTile toggles from row and checkbox', (
    tester,
  ) async {
    var value = true;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => CampusCheckboxTile(
            label: '记住账号',
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );

    expect(
      tester.widget<prism.Checkbox>(find.byType(prism.Checkbox)).value,
      isTrue,
    );
    await tester.tap(find.text('记住账号'));
    await tester.pump();
    expect(
      tester.widget<prism.Checkbox>(find.byType(prism.Checkbox)).value,
      isFalse,
    );
    await tester.tap(find.byType(prism.Checkbox));
    await tester.pump();
    expect(
      tester.widget<prism.Checkbox>(find.byType(prism.Checkbox)).value,
      isTrue,
    );
  });

  testWidgets('CampusCaptchaField refreshes image and mirrors semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var refreshes = 0;
    await tester.pumpWidget(
      _host(
        CampusCaptchaField(
          hint: '验证码',
          imageBytes: _tinyPng(),
          onRefresh: () => refreshes++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    final node = find.semantics.byLabel('刷新验证码');
    expect(
      node.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap),
      isTrue,
    );
    tester.semantics.tap(node);
    expect(refreshes, 1);

    await tester.pumpWidget(
      _host(
        CampusCaptchaField(
          hint: '验证码',
          imageBytes: null,
          loading: true,
          onRefresh: () => refreshes++,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CampusSpinner), findsOneWidget);
    expect(
      find.semantics
          .byLabel('刷新验证码')
          .evaluate()
          .single
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
    handle.dispose();
  });
}
