// 调试用 CampusUI 样板页入口：仅 `/ui-gallery` 路由与画廊测试按需引入，
// 不混入正式 `package:prism_ui/campus.dart` 出口。
export 'src/components/content.dart' show CampusAppBar, CampusChip;
export 'src/components/feedback.dart'
    show
        CampusDialog,
        showCampusDialog,
        CampusToast,
        CampusState,
        CampusStateView;
export 'src/components/progress.dart' show CampusProgressBar;
export 'src/gallery/campus_ui_gallery_page.dart';
