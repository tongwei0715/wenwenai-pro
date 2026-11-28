import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/android_features.dart';
import '../../state/phone_state.dart';
import '../../state/sessions_state.dart';
import '../../state/system_actions_state.dart';
import '../common/feature_tile.dart';
import '../common/list_page_row.dart';
import '../common/overview_card.dart';
import '../common/status_dot.dart';
import '../common/tile_grid.dart';
import '../features/all_features_page.dart' show FeatureGroupLabel;
import '../features/permission_page.dart';
import '../features/schedules_page.dart';
import '../features/skills_page.dart';
import '../phone/phone_control_screen.dart';
import '../phone/phone_skills_page.dart';
import '../phone/system_actions_page.dart';
import '../settings/settings_widgets.dart';
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import 'wenwen_tab_state.dart';
import 'wenwen_treasure_box.dart';

/// 底部第二栏：控屏与技能中心。
///
/// 聚合屏幕自动化引擎开关、手机技能库、定时巡检与高频效率指令模板。
class WenWenSkillsTab extends ConsumerWidget {
  const WenWenSkillsTab({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final android = ref.watch(androidSystemFeaturesProvider);
    final ios = ref.watch(operatingSystemProvider) == 'ios';
    final sessionId = ref.watch(currentSessionProvider);

    final phone = (android || ios) ? ref.watch(phoneProvider) : null;
    final systemActionsOn = !android && !ios
        ? ref.watch(systemActionsProvider.select((s) => s.enabled))
        : false;

    final (StatusTone tone, String statusTitle, String statusSub, String footerText) =
        _resolvePhoneStatus(
          android: android,
          ios: ios,
          phone: phone,
          systemActionsOn: systemActionsOn,
        );

    return AppPage(
      title: '控屏与技能',
      subtitle: const Text('跨应用读屏执行、技能沉淀与周期自动化任务'),
      leading: GlassIconButton(
        icon: AppIcons.menu,
        tooltip: '历史会话',
        onPressed: onOpenDrawer,
      ),
      actions: [
        GlassIconButton(
          icon: AppIcons.newChat,
          tooltip: '新对话',
          onPressed: () {
            HapticFeedback.selectionClick();
            ref.read(currentSessionProvider.notifier).select(null);
            ref.read(wenwenTabProvider.notifier).select(WenWenRootTab.chat);
          },
        ),
      ],
      slivers: [
        SliverList.list(
          children: [
            OverviewCard(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              leading: const OverviewGlyph(AppIcons.phoneControl, tint: 4),
              title: Text(statusTitle),
              subtitle: Text(statusSub),
              onTap: () => _push(
                context,
                (android || ios) ? const PhoneControlScreen() : const SystemActionsPage(),
              ),
              footer: OverviewFooter(tone: tone, text: footerText),
              onFooterTap: () => _push(
                context,
                (android || ios) ? const PhoneControlScreen() : const SystemActionsPage(),
              ),
            ),
            const WenWenTreasureBanner(),
            const FeatureGroupLabel('自动化与能力矩阵'),
            TileGrid(
              children: [
                FeatureCard(
                  icon: AppIcons.operate,
                  tint: 4,
                  title: '手机技能库',
                  subtitle: '从历史操作自动提炼可复用的快捷流程',
                  onTap: () => _push(context, const PhoneSkillsPage()),
                ),
                FeatureCard(
                  icon: AppIcons.automation,
                  art: const FeatureTile(FeatureKind.automation, size: FeatureCard.glyph),
                  title: '定时自动化',
                  subtitle: '每日简报、定时巡检与周期性后台任务',
                  onTap: () => _push(context, const SchedulesPage()),
                ),
                FeatureCard(
                  icon: AppIcons.skill,
                  tint: 0,
                  title: '对话扩展技能',
                  subtitle: sessionId != null
                      ? '查看并在当前对话挂载 /skill 专项能力'
                      : '在对话页开启会话后即可挂载专属技能',
                  enabled: sessionId != null,
                  onTap: sessionId == null
                      ? null
                      : () => _push(context, SkillsPage(sessionId: sessionId)),
                ),
                FeatureCard(
                  icon: AppIcons.permissions,
                  tint: 5,
                  title: '执行权限护栏',
                  subtitle: '精细控制命令执行、文件读写与确认策略',
                  onTap: () => _push(context, PermissionPage(sessionId: sessionId)),
                ),
              ],
            ),
            const FeatureGroupLabel('一键效率与控屏指令'),
            ListPageCard(
              children: [
                _PromptTemplateRow(
                  icon: AppIcons.spreadsheet,
                  tint: 2,
                  title: '发票与账单自动核算出表',
                  subtitle: '读取截图或文档明细，按类目汇总生成表格',
                  onTap: () => composeInWenWenChat(
                    ref,
                    '请帮我整理接下来上传的发票或账单截图，提取日期、商户、品名与金额，按消费类别汇总并输出结构化表格。',
                  ),
                ),
                _PromptTemplateRow(
                  icon: AppIcons.phoneControl,
                  tint: 4,
                  title: '替我跨应用查价与核验',
                  subtitle: '调用手机控屏能力，自动检索并汇总对比结果',
                  onTap: () => composeInWenWenChat(
                    ref,
                    '请使用手机屏幕操控能力，帮我在常用生活或购物应用中搜索目标商品，并整理价格、规格与配送时效对比：',
                  ),
                ),
                _PromptTemplateRow(
                  icon: AppIcons.automation,
                  tint: 1,
                  title: '创建每日晨间资讯简报',
                  subtitle: '设定每天固定时间联网搜集行业动态并推送',
                  onTap: () => composeInWenWenChat(
                    ref,
                    '请帮我创建一个每天早上 8:30 运行的定时任务：联网搜集过去 24 小时 AI 与科技行业的重要动态，提炼成 5 条精简早报发给我。',
                  ),
                ),
                _PromptTemplateRow(
                  icon: AppIcons.todo,
                  tint: 0,
                  title: '会议纪要与长文提炼待办',
                  subtitle: '结构化拆解核心结论、风险点与负责人行动项',
                  onTap: () => composeInWenWenChat(
                    ref,
                    '请帮我深度提炼以下会议记录或长文档：1. 三句话核心结论；2. 关键争议与风险点；3. 按优先级排列的可执行待办清单。',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static (StatusTone, String, String, String) _resolvePhoneStatus({
    required bool android,
    required bool ios,
    required PhoneState? phone,
    required bool systemActionsOn,
  }) {
    if (!android && !ios) {
      return systemActionsOn
          ? (
              StatusTone.ok,
              '系统自动化已就绪',
              '支持跨应用意图唤起与系统操作联动',
              '已启用系统级自动化能力 · 点击管理规则',
            )
          : (
              StatusTone.idle,
              '系统自动化引擎',
              '开启后可由问问Ai协助执行常用系统动作',
              '当前未开启 · 点击进入配置向导',
            );
    }
    if (phone == null || !phone.loaded || !phone.status.ready) {
      return (
        StatusTone.idle,
        '手机屏幕操控引擎',
        '正在读取原生无障碍与虚拟屏组件状态…',
        '支持无障碍直控与 Shizuku 免打扰后台操控',
      );
    }
    if (!phone.status.enabled) {
      return (
        StatusTone.idle,
        '手机屏幕操控引擎',
        '开启后可替你跨应用点击、滑动与整理屏幕信息',
        '当前未开启 · 点击配置无障碍或后台虚拟屏',
      );
    }
    final ready = ios ? phone.status.bridgeListening : phone.status.a11y.ok;
    if (!ready) {
      return (
        StatusTone.warn,
        '手机操控待完成最后一步',
        '总开关已打开，请完成无障碍或桥接服务授权',
        '还差一步即可操控屏幕 · 点击立即修复',
      );
    }
    final bgReady = phone.status.background.effectiveReady;
    final privNote = bgReady
        ? '已连接高权限免打扰虚拟屏 · 关键操作受护栏保护'
        : '无障碍直控运行中 · 点击配置白名单与确认方式';
    return (
      StatusTone.ok,
      '手机屏幕操控已就绪',
      '问问Ai可随时读取屏幕元素并协助完成跨应用任务',
      privNote,
    );
  }
}

class _PromptTemplateRow extends StatelessWidget {
  const _PromptTemplateRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final int tint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListPageRow(
      leading: SettingsIcon(icon, tint: tint),
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }
}
