import 'package:material_ui/material_ui.dart';

import '../tokens/campus_tokens.dart';
import 'progress.dart';

/// 页面数据卡下方的统一刷新状态行：「更新于 HH:mm」+ 行尾紧凑刷新图标。
///
/// 正常状态不挂打勾图标、不放大号「刷新」文字按钮；仅刷新中显示 12px 小圈，
/// 失败时显示错误图标并把原因放进同一行文案。
class CampusRefreshStatus extends StatelessWidget {
  const CampusRefreshStatus({
    super.key,
    required this.updatedAt,
    this.refreshing = false,
    this.failed = false,
    this.failureMessage,
    this.loadingLabel = '正在获取…',
    this.onRefresh,
    this.refreshTooltip = '刷新',
    this.color,
    this.prefix,
    this.now,
  });

  final DateTime? updatedAt;
  final bool refreshing;
  final bool failed;
  final String? failureMessage;
  final String loadingLabel;
  final VoidCallback? onRefresh;
  final String refreshTooltip;
  final Color? color;
  final String? prefix;
  final DateTime? now;

  static String formatUpdatedAt(DateTime time, [DateTime? now]) {
    final local = time.toLocal();
    final reference = (now ?? DateTime.now()).toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    final hm = '${two(local.hour)}:${two(local.minute)}';
    final sameDay =
        local.year == reference.year &&
        local.month == reference.month &&
        local.day == reference.day;
    return sameDay ? hm : '${local.month}月${local.day}日 $hm';
  }

  String _statusText(DateTime clockNow) {
    final lead = prefix?.trim() ?? '';
    final String body;
    final time = updatedAt;
    if (time == null) {
      if (refreshing) {
        body = loadingLabel;
      } else if (failed) {
        final message = failureMessage?.trim() ?? '';
        body = message.isEmpty ? '获取失败' : '获取失败：$message';
      } else {
        body = '尚未更新';
      }
    } else {
      final base = '更新于 ${formatUpdatedAt(time, clockNow)}';
      if (refreshing) {
        body = '$base  正在刷新';
      } else if (failed) {
        final message = failureMessage?.trim() ?? '';
        body = message.isEmpty ? '$base  刷新失败' : '$base  $message';
      } else {
        body = base;
      }
    }
    return lead.isEmpty ? body : '$lead  $body';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final clockNow = now ?? DateTime.now();
    final statusText = _statusText(clockNow);
    final foreground = failed ? cs.error : color ?? cs.onSurfaceVariant;
    final iconColor = failed ? cs.error : (color ?? cs.primary);

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        liveRegion: true,
        label: statusText,
        child: Row(
          children: [
            if (refreshing)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: CampusSpinner(size: 12, color: iconColor),
              )
            else if (failed)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 4),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 14,
                  color: foreground,
                ),
              ),
            Flexible(
              child: ExcludeSemantics(
                child: Text(
                  statusText,
                  style: CampusTokens.tabular(
                    CampusTokens.caption,
                  ).copyWith(color: foreground),
                ),
              ),
            ),
            if (onRefresh != null)
              Tooltip(
                message: refreshTooltip,
                child: Semantics(
                  button: true,
                  label: refreshTooltip,
                  excludeSemantics: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: refreshing ? null : onRefresh,
                      customBorder: RoundedSuperellipseBorder(
                        borderRadius: BorderRadius.circular(CampusRadius.sm),
                      ),
                      child: SizedBox(
                        width: CampusTokens.control,
                        height: CampusTokens.control,
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: iconColor.withValues(
                            alpha: refreshing ? 0.45 : 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum CampusScanChannel { wechat, alipay }

/// 品牌扫码入口图标：品牌色圆角底 + 白色扫码框 + 右下角微信/支付宝角标，
/// 与用户日常见到的微信/支付宝扫一扫图标一致。
class CampusScanIcon extends StatelessWidget {
  const CampusScanIcon({super.key, required this.channel, this.size = 52});

  final CampusScanChannel channel;
  final double size;

  static const Color wechatGreen = Color(0xFF07C160);
  static const Color alipayBlue = Color(0xFF1677FF);

  @override
  Widget build(BuildContext context) {
    final brandColor = channel == CampusScanChannel.wechat
        ? wechatGreen
        : alipayBlue;
    return Semantics(
      image: true,
      label: channel == CampusScanChannel.wechat ? '微信扫码图标' : '支付宝扫码图标',
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: brandColor,
            borderRadius: BorderRadius.circular(size * 0.24),
          ),
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _ScanFramePainter())),
              Positioned(
                right: size * 0.07,
                bottom: size * 0.07,
                child: channel == CampusScanChannel.wechat
                    ? CustomPaint(
                        size: Size.square(size * 0.31),
                        painter: const _WeChatBadgePainter(wechatGreen),
                      )
                    : SizedBox.square(
                        dimension: size * 0.32,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(size * 0.08),
                          ),
                          child: Center(
                            child: Text(
                              '支',
                              style: TextStyle(
                                color: alipayBlue,
                                fontSize: size * 0.21,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.052;
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const left = 0.24;
    const right = 0.76;
    const top = 0.23;
    const bottom = 0.77;
    const arm = 0.12;

    void corner(double x, double y, double dx, double dy) {
      final path = Path()
        ..moveTo(x + dx * arm * size.width, y)
        ..lineTo(x, y)
        ..lineTo(x, y + dy * arm * size.height);
      canvas.drawPath(path, paint);
    }

    corner(left * size.width, top * size.height, 1, 1);
    corner(right * size.width, top * size.height, -1, 1);
    corner(left * size.width, bottom * size.height, 1, -1);
    corner(right * size.width, bottom * size.height, -1, -1);

    canvas.drawLine(
      Offset(0.19 * size.width, 0.5 * size.height),
      Offset(0.81 * size.width, 0.5 * size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) => false;
}

class _WeChatBadgePainter extends CustomPainter {
  const _WeChatBadgePainter(this.background);

  final Color background;

  Path _bubble(Rect rect, double tailDir) {
    final path = Path()
      ..addOval(rect)
      ..close();
    final tail = Path()
      ..moveTo(
        rect.left + rect.width * (tailDir < 0 ? 0.28 : 0.56),
        rect.bottom - 1,
      )
      ..lineTo(
        rect.left + rect.width * (tailDir < 0 ? 0.18 : 0.72),
        rect.bottom + rect.height * 0.24,
      )
      ..lineTo(
        rect.left + rect.width * (tailDir < 0 ? 0.52 : 0.78),
        rect.bottom - 1,
      )
      ..close();
    return Path.combine(PathOperation.union, path, tail);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final white = Paint()..color = Colors.white;
    final knockout = Paint()
      ..color = background
      ..strokeWidth = w * 0.065
      ..style = PaintingStyle.stroke;

    final back = _bubble(
      Rect.fromLTWH(w * 0.04, w * 0.04, w * 0.66, w * 0.54),
      1,
    );
    canvas.drawPath(back, white);

    final front = _bubble(
      Rect.fromLTWH(w * 0.28, w * 0.34, w * 0.68, w * 0.56),
      -1,
    );
    canvas.drawPath(front, knockout);
    canvas.drawPath(front, white);

    final dot = Paint()..color = background;
    canvas.drawCircle(Offset(w * 0.53, w * 0.58), w * 0.048, dot);
    canvas.drawCircle(Offset(w * 0.72, w * 0.58), w * 0.048, dot);
  }

  @override
  bool shouldRepaint(covariant _WeChatBadgePainter oldDelegate) =>
      oldDelegate.background != background;
}
