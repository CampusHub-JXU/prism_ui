import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/liquid_glass.dart' as prism;
import 'package:prism_ui/navigation_bar.dart' as prism;

import '../components/content.dart';
import '../components/controls.dart';
import '../components/progress.dart';
import '../components/feedback.dart';
import '../prism/glass.dart';
import '../tokens/campus_motion.dart';
import '../tokens/campus_theme.dart';
import '../tokens/campus_tokens.dart';

enum _Mode { light, dark, black }

class CampusUiGalleryPage extends StatefulWidget {
  const CampusUiGalleryPage({
    super.key,
    this.seedColor = const Color(0xff2856df),
    this.themeMode = ThemeMode.system,
    this.pureBlack = false,
    this.reduceMotion = false,
  });
  final Color seedColor;
  final ThemeMode themeMode;
  final bool pureBlack, reduceMotion;
  @override
  State<CampusUiGalleryPage> createState() => _GalleryState();
}

class _GalleryState extends State<CampusUiGalleryPage>
    with SingleTickerProviderStateMixin {
  _Mode? overrideMode;
  late bool reduced = widget.reduceMotion;
  bool unread = true, filtered = false;
  int tab = 0, period = 0;
  String query = '';
  CampusState state = CampusState.stale;
  static const tabs = ['概览', '组件', '状态'];
  final anchors = List.generate(3, (_) => GlobalKey());
  final menuAnchor = GlobalKey();
  late final titleOpacity = AnimationController(vsync: this, value: 1);
  late final scroll = ScrollController()..addListener(_updateTitle);
  void _updateTitle() {
    final opacity = (1 - scroll.offset / 26).clamp(0.0, 1.0);
    if (titleOpacity.value != opacity) titleOpacity.value = opacity;
  }

  @override
  void dispose() {
    scroll.dispose();
    titleOpacity.dispose();
    super.dispose();
  }

  double progress = .65;
  bool reminders = true;

  void navigate(BuildContext context, int index) {
    FocusScope.of(context).unfocus();
    setState(() => tab = index);
    Scrollable.ensureVisible(
      anchors[index].currentContext!,
      alignment: index == 0 ? 0 : .14,
      duration: CampusMotion.duration(context),
      curve: Curves.easeOutCubic,
    );
  }

  static const periods = {0: '今天', 1: '本周', 2: '本月'};
  static const states = {
    CampusState.loading: '加载',
    CampusState.empty: '空白',
    CampusState.error: '错误',
    CampusState.unsynced: '未同步',
    CampusState.stale: '缓存',
  };

  @override
  Widget build(BuildContext context) {
    final dark =
        widget.themeMode == ThemeMode.dark ||
        (widget.themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final mode =
        overrideMode ??
        (!dark
            ? _Mode.light
            : widget.pureBlack
            ? _Mode.black
            : _Mode.dark);
    final factory = switch (mode) {
      _Mode.light => CampusTheme.light,
      _Mode.dark => CampusTheme.dark,
      _Mode.black => CampusTheme.pureBlack,
    };
    return Theme(
      data: factory(seedColor: widget.seedColor),
      child: CampusMotionScope(
        reduceMotion: reduced,
        child: prism.LiquidGlassScope(
          enabled: !reduced && !MediaQuery.disableAnimationsOf(context),
          quality: prism.LiquidGlassQuality.ultra,
          child: _page(mode),
        ),
      ),
    );
  }

  Widget _page(_Mode mode) => Builder(
    builder: (context) => Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Stack(
              fit: StackFit.expand,
              children: [
                SingleChildScrollView(
                  controller: scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    128 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: _samples(context, mode),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: MediaQuery.paddingOf(context).top + 60,
                  child: IgnorePointer(
                    child: DecoratedBox(decoration: _topFade(context)),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: prism.LiquidGlassGroup(
                    child: CampusAppBar(
                      title: 'CampusUI',
                      titleOpacity: titleOpacity,
                      onBack: () => Navigator.maybePop(context),
                      actions: [
                        CampusGlassButtonGroup(
                          children: [
                            CampusGlassIconButton(
                              icon: Icons.brightness_6_outlined,
                              label: '主题速切',
                              onPressed: () => setState(
                                () => overrideMode =
                                    _Mode.values[(mode.index + 1) % 3],
                              ),
                            ),
                            CampusGlassIconButton(
                              key: menuAnchor,
                              icon: Icons.more_horiz,
                              label: '更多操作',
                              onPressed: () async {
                                final choice = await showCampusGlassMenu(
                                  menuAnchor.currentContext!,
                                  items: const {true: '标为未读', false: '全部已读'},
                                );
                                if (choice != null && mounted) {
                                  setState(() => unread = choice);
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 12 + MediaQuery.paddingOf(context).bottom,
                  child: CampusGlassDock(
                    index: tab,
                    onChanged: (i) => navigate(context, i),
                    destinations: [
                      for (final (i, icon) in [
                        Icons.dashboard_outlined,
                        Icons.widgets_outlined,
                        Icons.layers_outlined,
                      ].indexed)
                        prism.NavigationDestination(
                          icon: Icon(icon),
                          label: tabs[i],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  BoxDecoration _topFade(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final background = Theme.of(context).scaffoldBackgroundColor;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [background, background, background.withValues(alpha: 0)],
        stops: [0, top / (top + 60), 1],
      ),
    );
  }

  Widget _samples(BuildContext context, _Mode mode) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _anchor(context, 0),
      CampusGlassSegmentedControl(
        items: const {_Mode.light: '浅色', _Mode.dark: '深色', _Mode.black: '纯黑'},
        value: mode,
        onChanged: (v) => setState(() => overrideMode = v),
      ),
      const SizedBox(height: CampusSpace.sm),
      CampusListGroup(
        children: [
          CampusSwitchTile(
            title: '减弱动态效果',
            subtitle: MediaQuery.disableAnimationsOf(context)
                ? '系统已要求减弱动效'
                : reduced
                ? '轻量过渡'
                : '满血动效',
            value: CampusMotion.reduced(context),
            onChanged: MediaQuery.disableAnimationsOf(context)
                ? null
                : (v) => setState(() => reduced = v),
          ),
        ],
      ),
      const CampusSectionHeader('悬浮玻璃', action: CampusBadge('Prism')),
      _glassDemo(context),
      _anchor(context, 1),
      _controls(context),
      _anchor(context, 2),
      CampusSectionHeader(
        '内容与反馈',
        action: CampusChip(
          '强调色',
          selected: filtered,
          onSelected: (v) => setState(() => filtered = v),
        ),
      ),
      CampusCard(
        accentBarColor: filtered
            ? Theme.of(context).colorScheme.tertiary
            : Theme.of(context).colorScheme.primary,
        child: Row(
          children: [
            const Expanded(child: Text('本周专注时长', style: CampusTokens.body)),
            Text('12:48', style: CampusTokens.tabular(CampusTokens.title)),
          ],
        ),
      ),
      const SizedBox(height: CampusSpace.md),
      _feedback(context),
      _states(),
    ],
  );

  Widget _anchor(BuildContext context, int index) => SizedBox(
    key: anchors[index],
    height: index == 0 ? MediaQuery.paddingOf(context).top + 72 : 4,
  );

  Widget _controls(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const CampusSectionHeader('基础控件', action: CampusBadge('v2')),
      CampusCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: Text('课前提醒', style: CampusTokens.body)),
                CampusSwitch(
                  value: reminders,
                  onChanged: (v) => setState(() => reminders = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const CampusTextField(hint: '输入课程名称'),
            const SizedBox(height: 16),
            Row(
              children: [
                const CampusSpinner(size: 18),
                const SizedBox(width: 10),
                const Expanded(child: Text('同步进度')),
                Text(
                  '${(progress * 100).round()}%',
                  style: CampusTokens.tabular(),
                ),
              ],
            ),
            CampusSlider(
              value: progress,
              onChanged: (v) => setState(() => progress = v),
            ),
            CampusProgressBar(value: progress),
            const SizedBox(height: 8),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _glassDemo(
        context,
        buttons: Padding(
          padding: const EdgeInsets.only(top: 54),
          child: CampusCard(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final variant in CampusButtonVariant.values)
                  CampusButton(
                    variant: variant,
                    onPressed: () =>
                        CampusToast.show(context, '已选择 ${variant.name}'),
                    child: Text(['主要', '次要', '文字', '玻璃'][variant.index]),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _feedback(BuildContext context) => CampusListGroup(
    children: [
      CampusListTile(
        title: '底部面板',
        leading: const Icon(Icons.vertical_align_bottom),
        onTap: () => showCampusBottomSheet<void>(
          context,
          builder: (sheet) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('面板预览', style: CampusTokens.section),
              const SizedBox(height: CampusSpace.lg),
              CampusButton(
                onPressed: () => Navigator.pop(sheet),
                child: const Text('完成'),
              ),
            ],
          ),
        ),
      ),
      CampusListTile(
        title: '确认弹窗',
        leading: const Icon(Icons.chat_bubble_outline),
        onTap: () async {
          final result = await showCampusDialog(
            context,
            title: '恢复默认筛选？',
            content: '仅重置样板页的强调色。',
          );
          if (result == true && mounted) {
            setState(() => filtered = false);
          }
        },
      ),
      CampusListTile(
        title: '轻提示',
        leading: const Icon(Icons.notifications_none),
        onTap: () => CampusToast.show(context, '这是轻提示'),
      ),
    ],
  );

  Widget _states() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const CampusSectionHeader('数据状态'),
      Wrap(
        spacing: CampusSpace.xs,
        children: [
          for (final e in states.entries)
            CampusChip(
              e.value,
              selected: state == e.key,
              onSelected: (_) => setState(() => state = e.key),
            ),
        ],
      ),
      const SizedBox(height: CampusSpace.md),
      CampusCard(
        child: CampusStateView(
          state,
          cacheTime: state == CampusState.stale ? '昨天 18:30' : null,
          actionLabel: '模拟刷新',
          onAction: state == CampusState.loading
              ? null
              : () => setState(() => state = CampusState.loading),
        ),
      ),
    ],
  );

  Widget _glassDemo(BuildContext context, {Widget? buttons}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(CampusRadius.sheet),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [
                    Color(0xff184059),
                    Color(0xff302064),
                    Color(0xff752e54),
                  ]
                : const [
                    Color(0xff72e7ec),
                    Color(0xffc5beff),
                    Color(0xffffb898),
                  ],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _RefractionPattern(dark)),
            ),
            Padding(
              padding: const EdgeInsets.all(CampusSpace.lg),
              child: prism.LiquidGlassGroup(
                child:
                    buttons ??
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CampusGlassSearchBar(
                                hint: '搜索样例',
                                onChanged: (v) => setState(() => query = v),
                              ),
                            ),
                            const SizedBox(width: CampusSpace.sm),
                            CampusGlassIconButton(
                              icon: Icons.notifications_none,
                              label: '未读提醒',
                              unread: unread,
                              onPressed: () => setState(() => unread = !unread),
                            ),
                          ],
                        ),
                        const SizedBox(height: CampusSpace.xl),
                        CampusGlassSegmentedControl(
                          items: periods,
                          value: period,
                          onChanged: (v) => setState(() => period = v),
                        ),
                        const SizedBox(height: 52),
                        CampusGlassFloatingPill(
                          onPressed: () =>
                              CampusToast.show(context, '已选择${tabs[tab]}'),
                          child: Text(
                            query.isEmpty
                                ? '${periods[period]} · ${tabs[tab]}'
                                : '搜索 · $query',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: CampusTokens.body,
                          ),
                        ),
                      ],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefractionPattern extends CustomPainter {
  const _RefractionPattern(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dark ? const Color(0xff124f68) : const Color(0xff60d7cf);
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.8),
      size.width * 0.31,
      paint,
    );
    paint.color = dark ? const Color(0xff843c70) : const Color(0xffffa99e);
    canvas.drawCircle(Offset(size.width * 0.88, 52), 88, paint);
    paint
      ..color = Colors.white.withValues(alpha: dark ? 0.18 : 0.54)
      ..strokeWidth = 2;
    for (double x = 0; x < size.width + size.height; x += 22) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - size.height, size.height),
        paint,
      );
    }
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.58),
      size.height * 0.36,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RefractionPattern oldDelegate) =>
      dark != oldDelegate.dark;
}
