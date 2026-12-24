import 'package:material_ui/material_ui.dart';

abstract final class CampusRadius {
  static const double dense = 10,
      sm = 12,
      md = sm,
      lg = 20,
      sheet = 24,
      pill = 999;
}

abstract final class CampusSpace {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 20, xxl = 24;
}

abstract final class CampusTokens {
  static const cardShadow = [
    BoxShadow(color: Color(0x0d152946), blurRadius: 12, offset: Offset(0, 3)),
  ];
  static const darkCardShadow = [
    BoxShadow(color: Color(0x47000000), blurRadius: 16, offset: Offset(0, 6)),
  ];
  static const accentWidth = 3.5;
  static const double row = 50, doubleRow = 64, control = 44;
  static const double stroke = 0.8, divider = 0.5;
  static const title = TextStyle(fontSize: 22, fontWeight: FontWeight.w700);
  static const section = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 15, height: 1.4);
  static const caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
  static TextStyle tabular([TextStyle style = body]) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
