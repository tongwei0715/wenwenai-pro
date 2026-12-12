import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../chat/chat_header.dart' show HeaderStatus;
import '../common/typing_indicator.dart';
import '../shell/brand_mark.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';

/// 问问Ai Pro 品牌视觉签名、人格分派与上游 UI 单行挂载总控。
abstract final class WenWenBrand {
  static const electricBlue = Color(0xFF2F5BFF);
  static const electricDeep = Color(0xFF1E40AF);
  static const warmGold = Color(0xFFF5B118);

  /// 思考过程图标与边框的问问电光蓝（深色底上适当提亮保持对比度）。
  static Color thinkingColor(Brightness brightness) =>
      brightness == Brightness.dark ? Color.lerp(electricBlue, Colors.white, 0.30)! : electricBlue;

  /// 仅当激活机甲系皮肤或显式传入机甲桌宠时，才启用热血机甲语态；
  /// 默认极简与温润宣纸主题保持笃定、利落的专业幕僚语态。
  static bool isMechaPersona(BuildContext context, {String? petPackId}) {
    if (petPackId == 'wenwen-mecha' || petPackId == 'wenwen-markw') return true;
    final packId = Theme.of(context).extension<DshThemeStyle>()?.pack?.id;
    return packId == 'wenwen-crimson-markw' || packId == 'wenwen-obsidian-gold';
  }

  /// 顶栏状态词人格化映射：非机甲人格原样保留清晰状态。
  static HeaderStatus headerStatus(BuildContext context, HeaderStatus raw) {
    if (!isMechaPersona(context)) return raw;
    final mapped = switch (raw.label) {
      '生成中' => '机甲推演中',
      '正在启动…' || '正在启动' => '引擎唤醒中…',
      '正在连接…' || '正在连接' => '链路握手中…',
      '正在同步…' || '正在同步' => '神经同步中…',
      _ => null,
    };
    if (mapped == null) return raw;
    return HeaderStatus(raw.tone, mapped, spoken: raw.spoken ?? raw.label);
  }
}

/// 等待首字时的问问Ai 呼吸脉冲标 + 思考光球（脉冲动画仅包裹 BrandMark，不干扰 TypingIndicator 交接动效）。
class WenWenWaitingIndicator extends StatefulWidget {
  const WenWenWaitingIndicator({super.key});

  @override
  State<WenWenWaitingIndicator> createState() => _WenWenWaitingIndicatorState();
}

class _WenWenWaitingIndicatorState extends State<WenWenWaitingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.94, end: 1.04).animate(
    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = !AppMotion.reduced(context) && TickerMode.valuesOf(context).enabled;
    if (active && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!active && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0.5;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final thinkingTint = WenWenBrand.thinkingColor(Theme.of(context).brightness);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _scale,
          child: const BrandMark(size: 20),
        ),
        const SizedBox(width: 8),
        TypingIndicator(color: thinkingTint),
      ],
    );
  }
}

/// AI 回复起首的问问Ai 签章抬头。
class WenWenReplyHeader extends StatelessWidget {
  const WenWenReplyHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BrandMark(size: 20),
          const SizedBox(width: 7),
          Text(
            context.l10n.wenwenBrandShort,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// 抽屉顶部的问问Ai 专属高频能力快捷入口。
class WenWenDrawerGems extends StatelessWidget {
  const WenWenDrawerGems({
    super.key,
    required this.onTreasureBox,
    required this.onPhoneControl,
    required this.onAllFeatures,
    this.horizontalEdge = 10.0,
  });

  final VoidCallback onTreasureBox;
  final VoidCallback onPhoneControl;
  final VoidCallback onAllFeatures;
  final double horizontalEdge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalEdge, 4, horizontalEdge, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GemRow(
            icon: AppIcons.featured,
            iconColor: scheme.primary,
            label: l10n.wenwenTreasureBox,
            onTap: onTreasureBox,
          ),
          _GemRow(
            icon: AppIcons.phoneControl,
            iconColor: scheme.onSurfaceVariant,
            label: l10n.wenwenDrawerPhoneControl,
            onTap: onPhoneControl,
          ),
          _GemRow(
            icon: AppIcons.allFeatures,
            iconColor: scheme.onSurfaceVariant,
            label: l10n.wenwenDrawerAllFeatures,
            onTap: onAllFeatures,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _GemRow extends StatelessWidget {
  const _GemRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 首次本地运行环境解压期间的问问Ai 核心能力轮播提示。
class WenWenSetupSpotlight extends StatefulWidget {
  const WenWenSetupSpotlight({super.key});

  @override
  State<WenWenSetupSpotlight> createState() => _WenWenSetupSpotlightState();
}

class _WenWenSetupSpotlightState extends State<WenWenSetupSpotlight> {
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer == null && !AppMotion.reduced(context)) {
      _timer = Timer.periodic(const Duration(milliseconds: 4200), (_) {
        if (mounted) setState(() => _index = (_index + 1) % 3);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    final tips = [l10n.wenwenSetupTip1, l10n.wenwenSetupTip2, l10n.wenwenSetupTip3];
    final current = tips[_index % tips.length];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.standard),
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        child: Row(
          key: ValueKey(current),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              AppIcons.featured,
              size: 15,
              color: WenWenBrand.thinkingColor(theme.brightness),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                current,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
