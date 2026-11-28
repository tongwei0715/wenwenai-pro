import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../pets/pet_signals.dart' show petTakesWhaleProvider;
import '../chat/empty_actions.dart';
import '../chat/empty_state.dart';
import '../common/expand_reveal.dart';
import '../common/fade_in.dart';
import '../common/pressable.dart';
import '../common/status_dot.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'wenwen_mecha_avatar.dart';

/// 问问Ai Pro 新对话首屏：品牌问候横幅舱 + 2×2 连续超椭圆能力矩阵。
///
/// 摒弃上游居中单色鲸尾与散落胶囊的布局，采用更具辨识度的「双栏品牌欢迎卡 + 磁贴矩阵」，
/// 同时完整保留断线重连、环境安装引导、工作区切换与预设权限芯片。
class WenWenEmptyDeck extends StatelessWidget {
  const WenWenEmptyDeck({
    super.key,
    required this.connected,
    required this.connecting,
    required this.starting,
    required this.tidying,
    required this.onSuggestion,
    required this.suggestions,
    required this.tips,
    this.onReconnect,
    this.idle,
    this.now,
    this.workspace,
    this.onWorkspace,
    this.options,
    this.tipStart,
  });

  final bool connected;
  final bool connecting;
  final bool starting;
  final bool tidying;
  final VoidCallback? onReconnect;
  final ChatIdleAction? idle;
  final ValueChanged<ChatSuggestion> onSuggestion;
  final List<ChatSuggestion> suggestions;
  final List<String> tips;
  final DateTime? now;
  final String? workspace;
  final VoidCallback? onWorkspace;
  final Widget? options;
  final int? tipStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final retry = connected ? null : onReconnect;
    final idleAction = connected || retry != null ? null : idle;
    final greeting = greetingFor(now ?? chatClock());

    final (StatusTone badgeTone, String badgeLabel) = connected
        ? (
            StatusTone.ok,
            workspace != null ? '工作区 · $workspace' : '本机智能引擎就绪',
          )
        : retry != null
        ? (StatusTone.error, l10n.commonEngineUnreachable)
        : idleAction != null
        ? (StatusTone.idle, idleAction.message)
        : starting
        ? (
            StatusTone.busy,
            tidying ? l10n.phoneEngineTidyingFilesEllipsis : l10n.viewEmptyStarting,
          )
        : connecting
        ? (StatusTone.busy, l10n.viewEmptyConnecting)
        : (StatusTone.idle, l10n.viewEmptyDisconnected);

    final subtitle = connected
        ? '全能问答、跨应用屏幕操控与随身工作台随时待命'
        : retry != null
        ? '暂时无法连接到当前引擎，请检查运行状态后重试'
        : idleAction != null
        ? idleAction.message
        : badgeLabel;

    final Widget? recoveryPill = retry != null
        ? EmptyPrimaryPill(
            key: const ValueKey('reconnect'),
            label: l10n.viewEmptyReconnect,
            onTap: retry,
          )
        : idleAction != null
        ? EmptyPrimaryPill(
            key: ValueKey(idleAction.label),
            label: idleAction.label,
            onTap: idleAction.onTap,
          )
        : null;

    var order = 0;
    Widget enter(Widget child) => FadeSlideIn(index: order++, child: child);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ChatEmptyState.sideMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ChatEmptyState.maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              enter(
                _HeroBannerCard(
                  greeting: greeting,
                  subtitle: subtitle,
                  badgeTone: badgeTone,
                  badgeLabel: badgeLabel,
                  onWorkspaceTap: connected ? onWorkspace : null,
                  recoveryPill: recoveryPill,
                ),
              ),
              if (connected && options != null) ...[
                const SizedBox(height: 10),
                enter(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: options!,
                    ),
                  ),
                ),
              ],
              if (suggestions.isNotEmpty || tips.isNotEmpty)
                ExpandReveal(
                  open: retry == null && idleAction == null,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (suggestions.isNotEmpty)
                          _WenWenBentoGrid(
                            suggestions: suggestions,
                            enabled: connected,
                            onSuggestion: onSuggestion,
                            firstIndex: order,
                          ),
                        if (connected && tips.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          FadeSlideIn(
                            index: order + suggestions.length,
                            child: TipLine(tips: tips, start: tipStart),
                          ),
                        ],
                      ],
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

class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({
    required this.greeting,
    required this.subtitle,
    required this.badgeTone,
    required this.badgeLabel,
    this.onWorkspaceTap,
    this.recoveryPill,
  });

  final String greeting;
  final String subtitle;
  final StatusTone badgeTone;
  final String badgeLabel;
  final VoidCallback? onWorkspaceTap;
  final Widget? recoveryPill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final rim = dark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.onSurface.withValues(alpha: 0.07);
    final badgeFill = dark
        ? Colors.white.withValues(alpha: 0.08)
        : scheme.primary.withValues(alpha: 0.08);
    final pedestalFill = dark
        ? scheme.primary.withValues(alpha: 0.16)
        : scheme.primaryContainer.withValues(alpha: 0.62);

    Widget eyebrow = DecoratedBox(
      decoration: ShapeDecoration(
        color: badgeFill,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusDot(tone: badgeTone, size: 6),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                badgeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: dark ? scheme.onSurfaceVariant : scheme.primary,
                ),
              ),
            ),
            if (onWorkspaceTap != null) ...[
              const SizedBox(width: 2),
              Icon(
                AppIcons.expand,
                size: 13,
                color: dark ? dsh.textTertiary : scheme.primary,
              ),
            ],
          ],
        ),
      ),
    );

    if (onWorkspaceTap != null) {
      eyebrow = Semantics(
        key: const ValueKey('workspace'),
        button: true,
        label: badgeLabel,
        onTap: onWorkspaceTap,
        excludeSemantics: true,
        child: Pressable(
          child: GestureDetector(
            onTap: onWorkspaceTap,
            child: eyebrow,
          ),
        ),
      );
    }

    return GlassSurface(
      tier: GlassTier.card,
      borderRadius: AppShape.radiusXl,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primary.withValues(alpha: dark ? 0.13 : 0.07),
              Colors.transparent,
            ],
          ),
          shape: RoundedSuperellipseBorder(
            borderRadius: AppShape.radiusXl,
            side: BorderSide(color: rim, width: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 15, 15, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        eyebrow,
                        const SizedBox(height: 10),
                        Text(
                          '$greeting，遇事不决问问Ai',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 19.5,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.35,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: AppMotion.of(context, AppMotion.quick),
                          layoutBuilder: (current, previous) => Stack(
                            alignment: AlignmentDirectional.centerStart,
                            children: [...previous, ?current],
                          ),
                          child: Text(
                            subtitle,
                            key: ValueKey(subtitle),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12.5,
                              height: 1.4,
                              color: dsh.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Consumer(
                    builder: (context, ref, _) {
                      final hideForPet = ref.watch(petTakesWhaleProvider);
                      final variant = ref.watch(effectiveMechaVariantProvider);
                      final isMarkW = variant == WenWenMechaVariant.crimsonMarkW;
                      return AnimatedOpacity(
                        opacity: hideForPet ? 0 : 1,
                        duration: AppMotion.of(context, AppMotion.standard),
                        curve: AppMotion.std,
                        child: Pressable(
                          haptic: false,
                          child: GestureDetector(
                            onTap: hideForPet ? null : () => toggleWenWenMechaVariant(context, ref),
                            child: Tooltip(
                              message: '点按切换机甲形态（钛金电光 / 赤金战甲）',
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: isMarkW
                                      ? const Color(0xFFB91C1C).withValues(alpha: dark ? 0.22 : 0.10)
                                      : pedestalFill,
                                  shape: RoundedSuperellipseBorder(
                                    borderRadius: AppShape.radiusLg,
                                    side: BorderSide(
                                      color: isMarkW
                                          ? const Color(0xFFF59E0B).withValues(alpha: dark ? 0.36 : 0.24)
                                          : scheme.primary.withValues(alpha: dark ? 0.24 : 0.14),
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                child: SizedBox.square(
                                  dimension: 72,
                                  child: Center(
                                    child: WenWenMechaAvatar(size: 54, variant: variant),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              if (recoveryPill != null) ...[
                const SizedBox(height: 12),
                recoveryPill!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WenWenBentoGrid extends StatelessWidget {
  const _WenWenBentoGrid({
    required this.suggestions,
    required this.enabled,
    required this.onSuggestion,
    required this.firstIndex,
  });

  final List<ChatSuggestion> suggestions;
  final bool enabled;
  final ValueChanged<ChatSuggestion> onSuggestion;
  final int firstIndex;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - _gap) / 2;
        final columns = cell >= 142.0 ? 2 : 1;

        Widget tile(int i) {
          final s = suggestions[i];
          return FadeSlideIn(
            index: firstIndex + i,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.48,
              duration: AppMotion.of(context, AppMotion.quick),
              child: _WenWenBentoTile(
                suggestion: s,
                enabled: enabled,
                compact: columns == 2,
                onTap: () => onSuggestion(s),
              ),
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < suggestions.length; i += columns) ...[
              if (i > 0) const SizedBox(height: _gap),
              if (columns == 1)
                tile(i)
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tile(i)),
                      const SizedBox(width: _gap),
                      Expanded(
                        child: i + 1 < suggestions.length
                            ? tile(i + 1)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _WenWenBentoTile extends StatelessWidget {
  const _WenWenBentoTile({
    required this.suggestion,
    required this.enabled,
    required this.compact,
    required this.onTap,
  });

  final ChatSuggestion suggestion;
  final bool enabled;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final tint = suggestionTintColor(context, suggestion.tint);
    final detail = suggestion.detail;
    final shape = RoundedSuperellipseBorder(
      borderRadius: AppShape.radiusLg,
      side: BorderSide(color: quietCardRim(theme), width: 0.5),
    );
    final tap = enabled ? onTap : null;

    return Semantics(
      button: true,
      enabled: tap != null,
      label: detail == null ? suggestion.label : '${suggestion.label}, $detail',
      onTap: tap,
      excludeSemantics: true,
      child: Pressable(
        enabled: tap != null,
        child: GlassSurface(
          tier: GlassTier.card,
          borderRadius: AppShape.radiusLg,
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: tap,
              customBorder: shape,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                child: compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _BadgeDisc(icon: suggestion.icon, tint: tint),
                              const Spacer(),
                              Icon(
                                AppIcons.openLink,
                                size: 13.5,
                                color: dsh.textTertiary.withValues(alpha: 0.65),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                suggestion.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.15,
                                  color: scheme.onSurface,
                                ),
                              ),
                              if (detail != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  detail,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11.5,
                                    height: 1.35,
                                    color: dsh.textTertiary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          _BadgeDisc(icon: suggestion.icon, tint: tint),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  suggestion.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                if (detail != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    detail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 12,
                                      color: dsh.textTertiary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            AppIcons.openLink,
                            size: 14,
                            color: dsh.textTertiary.withValues(alpha: 0.65),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgeDisc extends StatelessWidget {
  const _BadgeDisc({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tint.withValues(alpha: 0.14),
        shape: const SquircleBorder(borderRadius: AppShape.radiusSm),
      ),
      child: SizedBox.square(
        dimension: 34,
        child: Icon(icon, size: 18, color: tint),
      ),
    );
  }
}
