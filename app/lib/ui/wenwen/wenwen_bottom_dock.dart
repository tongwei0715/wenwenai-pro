import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/android_features.dart';
import '../../state/phone_state.dart';
import '../common/pressable.dart';
import '../common/status_dot.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'wenwen_tab_state.dart';

/// 问问Ai Pro 旗舰级底部四栏毛玻璃导航坞。
///
/// 采用连续曲率胶囊指示器、Phosphor 图标体系与 0.5px 顶部分隔细线，
/// 自动贴合系统手势导航条安全区，并在软键盘弹起时平滑让位。
class WenWenBottomDock extends ConsumerWidget {
  const WenWenBottomDock({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final WenWenRootTab current;
  final ValueChanged<WenWenRootTab> onSelect;

  static const barHeight = 58.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final hairline = dark
        ? Colors.white.withValues(alpha: 0.09)
        : scheme.onSurface.withValues(alpha: 0.08);

    final android = ref.watch(androidSystemFeaturesProvider);
    final ios = ref.watch(operatingSystemProvider) == 'ios';
    final phoneActive = (android || ios) &&
        ref.watch(
          phoneProvider.select(
            (p) => p.loaded && p.status.ready && p.status.enabled,
          ),
        );

    return GlassSurface(
      tier: GlassTier.chrome,
      borderRadius: BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: hairline, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            key: const ValueKey('wenwen-bottom-dock'),
            height: barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _DockItem(
                      tab: WenWenRootTab.chat,
                      selected: current == WenWenRootTab.chat,
                      icon: AppIcons.chat,
                      activeIcon: AppIcons.tabChatActive,
                      label: '对话',
                      scheme: scheme,
                      dsh: dsh,
                      dark: dark,
                      onTap: () => onSelect(WenWenRootTab.chat),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      tab: WenWenRootTab.skills,
                      selected: current == WenWenRootTab.skills,
                      icon: AppIcons.phoneControl,
                      activeIcon: AppIcons.phoneControl,
                      label: '控屏',
                      liveDot: phoneActive,
                      scheme: scheme,
                      dsh: dsh,
                      dark: dark,
                      onTap: () => onSelect(WenWenRootTab.skills),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      tab: WenWenRootTab.companion,
                      selected: current == WenWenRootTab.companion,
                      icon: AppIcons.pet,
                      activeIcon: AppIcons.pet,
                      label: '伙伴',
                      scheme: scheme,
                      dsh: dsh,
                      dark: dark,
                      onTap: () => onSelect(WenWenRootTab.companion),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      tab: WenWenRootTab.studio,
                      selected: current == WenWenRootTab.studio,
                      icon: AppIcons.cordis,
                      activeIcon: AppIcons.cordis,
                      label: '工作台',
                      scheme: scheme,
                      dsh: dsh,
                      dark: dark,
                      onTap: () => onSelect(WenWenRootTab.studio),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.tab,
    required this.selected,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.scheme,
    required this.dsh,
    required this.dark,
    required this.onTap,
    this.liveDot = false,
  });

  final WenWenRootTab tab;
  final bool selected;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final ColorScheme scheme;
  final DshColors dsh;
  final bool dark;
  final VoidCallback onTap;
  final bool liveDot;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.quick);
    final pillColor = selected
        ? scheme.primary.withValues(alpha: dark ? 0.20 : 0.12)
        : Colors.transparent;
    final fg = selected ? scheme.primary : dsh.textTertiary;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        haptic: false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!selected) HapticFeedback.selectionClick();
            onTap();
          },
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.std,
                  width: 44,
                  height: 27,
                  decoration: ShapeDecoration(
                    color: pillColor,
                    shape: const StadiumBorder(),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? activeIcon : icon,
                        size: 20.5,
                        color: fg,
                      ),
                      if (liveDot)
                        const Positioned(
                          right: 7,
                          top: 4,
                          child: StatusDot(tone: StatusTone.ok, size: 5.5),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: AppMotion.std,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        fontSize: 11,
                        height: 1.2,
                        letterSpacing: -0.1,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
