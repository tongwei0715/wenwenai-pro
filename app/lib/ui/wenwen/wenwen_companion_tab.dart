import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bots/bots_page.dart';
import '../common/feature_tile.dart';
import '../common/list_page_row.dart';
import '../common/pressable.dart';
import '../common/segmented_pill.dart';
import '../common/status_dot.dart';
import '../common/tile_grid.dart';
import '../companion/companion_page.dart';
import '../features/all_features_page.dart' show FeatureGroupLabel;
import '../features/feature_catalog.dart' show communityPage;
import '../pets/pet_settings_page.dart';
import '../settings/settings_widgets.dart';
import '../shell/page_frame.dart';
import '../tavern/tavern_home_page.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import '../workshop/workshop_screen.dart';
import 'wenwen_mecha_avatar.dart';
import 'wenwen_tab_state.dart';

/// 底部第三栏：伙伴与酒馆剧场。
///
/// 承载问问仔伴侣小屋、桌面悬浮宠、多角色酒馆与创意工坊。
class WenWenCompanionTab extends ConsumerWidget {
  const WenWenCompanionTab({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openCompanionRoom(BuildContext context) {
    HapticFeedback.selectionClick();
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const CompanionPage(sections: true)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workshopOn = ref.watch(workshopAvailableProvider);

    return AppPage(
      title: '伙伴与酒馆',
      subtitle: const Text('问问仔伴侣小屋、灵动悬浮宠与沉浸角色剧场'),
      leading: GlassIconButton(
        icon: AppIcons.menu,
        tooltip: '历史会话',
        onPressed: onOpenDrawer,
      ),
      actions: [
        GlassIconButton(
          icon: AppIcons.pet,
          tooltip: '桌宠设置',
          onPressed: () => unawaited(PetSettingsPage.open(context)),
        ),
      ],
      slivers: [
        SliverList.list(
          children: [
            _MascotStageHeroCard(
              onEnterRoom: () => _openCompanionRoom(context),
              onOpenPetSettings: () => unawaited(PetSettingsPage.open(context)),
            ),
            const FeatureGroupLabel('剧场与多智能体空间'),
            TileGrid(
              children: [
                FeatureCard(
                  icon: AppIcons.tavern,
                  tint: 3,
                  title: '酒馆角色剧场',
                  subtitle: '导入角色卡、世界书与预设，开启沉浸式互动故事',
                  onTap: () => _push(context, const TavernHomePage()),
                ),
                FeatureCard(
                  icon: AppIcons.workshop,
                  tint: 1,
                  title: '创意工坊',
                  subtitle: workshopOn
                      ? '浏览与下载社区创作的桌宠形象与伴侣扩展包'
                      : '当前环境未配置远端工坊源，支持本地导入伴侣包',
                  badge: workshopOn ? null : '本地',
                  enabled: workshopOn,
                  onTap: workshopOn ? () => _push(context, const WorkshopScreen()) : null,
                ),
                FeatureCard(
                  icon: AppIcons.bot,
                  tint: 6,
                  title: '智能体订阅号',
                  subtitle: '与常驻 Bot 单聊或拉入群聊，接收主动巡检动态',
                  onTap: () => _push(context, const BotsPage()),
                ),
                FeatureCard(
                  icon: AppIcons.community,
                  art: const FeatureTile(FeatureKind.community, size: FeatureCard.glyph),
                  title: '灵感交流社区',
                  subtitle: '探索角色设定、自动化工作流与高阶玩法分享',
                  onTap: () => _push(context, communityPage()),
                ),
              ],
            ),
            const FeatureGroupLabel('陪伴与对话互动'),
            ListPageCard(
              children: [
                ListPageRow(
                  leading: const SettingsIcon(AppIcons.companionInvite, tint: 7),
                  title: '开启伴侣语音陪聊',
                  subtitle: '进入全屏伴侣小屋，支持自然语音倾诉与长期记忆',
                  onTap: () => _openCompanionRoom(context),
                ),
                ListPageRow(
                  leading: const SettingsIcon(AppIcons.pet, tint: 0),
                  title: '桌面与对话框悬浮宠',
                  subtitle: '自定义问问仔在输入框上方或系统桌面的常驻形态',
                  onTap: () => unawaited(PetSettingsPage.open(context)),
                ),
                ListPageRow(
                  leading: const SettingsIcon(AppIcons.call, tint: 4),
                  title: '发起实时语音通话',
                  subtitle: '回到主对话开启低延迟双向语音交流',
                  onTap: () => composeInWenWenChat(
                    ref,
                    '',
                    voice: true,
                    note: '已开启语音听写，直接说话即可提问',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _MascotStageHeroCard extends ConsumerWidget {
  const _MascotStageHeroCard({
    required this.onEnterRoom,
    required this.onOpenPetSettings,
  });

  final VoidCallback onEnterRoom;
  final VoidCallback onOpenPetSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final variant = ref.watch(effectiveMechaVariantProvider);
    final isMarkW = variant == WenWenMechaVariant.crimsonMarkW;
    final rim = dark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.onSurface.withValues(alpha: 0.07);
    final pedestalFill = isMarkW
        ? const Color(0xFFB91C1C).withValues(alpha: dark ? 0.22 : 0.10)
        : (dark
            ? scheme.primary.withValues(alpha: 0.16)
            : scheme.primaryContainer.withValues(alpha: 0.65));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Pressable(
        haptic: false,
        child: GlassSurface(
          tier: GlassTier.card,
          borderRadius: AppShape.radiusXl,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (isMarkW ? const Color(0xFFDC2626) : scheme.primary)
                      .withValues(alpha: dark ? 0.15 : 0.08),
                  Colors.transparent,
                ],
              ),
              shape: RoundedSuperellipseBorder(
                borderRadius: AppShape.radiusXl,
                side: BorderSide(color: rim, width: 0.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DecoratedBox(
                              decoration: ShapeDecoration(
                                color: scheme.primary.withValues(alpha: dark ? 0.22 : 0.10),
                                shape: const StadiumBorder(),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const StatusDot(tone: StatusTone.ok, size: 6),
                                    const SizedBox(width: 6),
                                    Text(
                                      isMarkW ? '赤金战甲 Mark-W 执勤中' : '钛金电光机甲 · 常驻智脑',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '机甲智脑与伙伴舱',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '支持双形态机甲桌宠切换、全屏伴侣语音倾诉、长期记忆与日程守护。',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: dsh.textTertiary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      GestureDetector(
                        onTap: () => toggleWenWenMechaVariant(context, ref),
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: pedestalFill,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: AppShape.radiusLg,
                              side: BorderSide(
                                color: isMarkW
                                    ? const Color(0xFFF59E0B).withValues(alpha: dark ? 0.36 : 0.22)
                                    : scheme.primary.withValues(alpha: dark ? 0.28 : 0.16),
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: SizedBox.square(
                            dimension: 84,
                            child: Center(
                              child: WenWenMechaAvatar(size: 62, variant: variant),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedPill<WenWenMechaVariant>(
                    expand: true,
                    segments: const [
                      PillSegment(WenWenMechaVariant.cyberTitanium, '钛金电光机甲'),
                      PillSegment(WenWenMechaVariant.crimsonMarkW, '赤金战甲 Mark-W'),
                    ],
                    selected: variant,
                    onChanged: (next) => switchWenWenMechaVariant(context, ref, next),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: onEnterRoom,
                          icon: const Icon(AppIcons.companionInvite, size: 18),
                          label: const Text('进入伴侣小屋'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: onOpenPetSettings,
                        icon: const Icon(AppIcons.pet, size: 18),
                        label: const Text('桌宠与悬浮窗'),
                      ),
                    ],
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
