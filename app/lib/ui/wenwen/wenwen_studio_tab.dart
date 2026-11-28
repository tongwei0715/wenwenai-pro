import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../runtime/runtime_state.dart';
import '../../state/connection_state.dart';
import '../../state/hosts_state.dart';
import '../../state/plugins_state.dart';
import '../../state/sessions_state.dart';
import '../../state/update_state.dart';
import '../common/feature_tile.dart';
import '../common/overview_card.dart';
import '../common/status_dot.dart';
import '../common/tile_grid.dart';
import '../engine/engine_screen.dart';
import '../engine/engine_status.dart';
import '../features/all_features_page.dart' show AllFeaturesPage, FeatureGroupLabel, openAllSettings;
import '../plugins/plugins_screen.dart';
import '../providers/providers_page.dart';
import '../remote/host_status.dart';
import '../remote/host_switcher.dart' show showHostSheet;
import '../remote/remote_screen.dart';
import '../settings/appearance/appearance_page.dart';
import '../settings/settings_screen.dart';
import '../settings/settings_widgets.dart';
import '../shell/page_frame.dart';
import '../terminal/terminal_page.dart';
import '../theme/app_icons.dart';
import '../update/update_tiles.dart' show UpdateBadge;
import '../web/dsh_web_launcher.dart';
import '../workspace/workspaces_page.dart';
import 'wenwen_skin_switcher.dart';

/// 底部第四栏：随身工作台与系统设置枢纽。
///
/// 聚合 Ubuntu 24.04 本地容器、交互式终端、插件中心、远程主机与品牌外观设置。
class WenWenStudioTab extends ConsumerWidget {
  const WenWenStudioTab({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final host = ref.watch(activeHostProvider);
    final runtime = ref.watch(localRuntimeProvider);
    final localView = EngineStatusView.of(runtime);
    final remoteStatus = host.isLocal ? null : watchHostStatus(ref, host, showRelayPath: true);
    final remoteName = host.isLocal ? null : ref.watch(hostNameProvider(host));

    final sessionId = ref.watch(currentSessionProvider);
    final pluginsCount = ref.watch(installedPluginsProvider.select((s) => s.value?.length));
    final update = ref.watch(appUpdateProvider);
    final hasNewVersion = update.hasUpdate && !update.isSkipped;

    final StatusTone hostTone = host.isLocal ? localView.tone : (remoteStatus?.tone ?? StatusTone.idle);
    final String hostTitle = host.isLocal
        ? '本机 Ubuntu 24.04 容器'
        : (remoteName ?? l10n.commonRemoteHost);
    final String hostSubtitle = host.isLocal
        ? '引擎状态：${localView.label} · 完整本地 Linux 环境'
        : '远程连接：${remoteStatus?.label ?? l10n.commonNotConnected}';

    return AppPage(
      title: '随身工作台',
      subtitle: const Text('本机 Linux 引擎、插件生态、远程电脑与全局设置'),
      leading: GlassIconButton(
        icon: AppIcons.menu,
        tooltip: '历史会话',
        onPressed: onOpenDrawer,
      ),
      actions: [
        GlassIconButton(
          icon: AppIcons.search,
          tooltip: '搜索设置',
          onPressed: () => openAllSettings(context),
        ),
        GlassIconButton(
          icon: AppIcons.settings,
          tooltip: l10n.commonSettings,
          badge: hasNewVersion ? const StatusDot(tone: StatusTone.ok, size: 7) : null,
          onPressed: () => _push(context, const SettingsScreen()),
        ),
      ],
      slivers: [
        SliverList.list(
          children: [
            OverviewCard(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              leading: EngineRing(tone: hostTone, size: 50),
              title: Text(hostTitle),
              subtitle: Text(hostSubtitle),
              onTap: () => _push(
                context,
                host.isLocal ? const EngineScreen() : const RemoteScreen(),
              ),
              footer: OverviewFooter(
                tone: hostTone,
                text: host.isLocal
                    ? '当前运行于本机沙箱 · 点击切换至远程电脑或 SSH 主机'
                    : '当前已挂载远程主机 · 点击切换回本机或管理主机',
              ),
              onFooterTap: () => showHostSheet(
                context,
                onManage: () => _push(context, const RemoteScreen()),
              ),
            ),
            const SizedBox(height: 12),
            const WenWenOfficialSkinStrip(),
            const FeatureGroupLabel('开发与生产力套件'),
            TileGrid(
              children: [
                FeatureCard(
                  icon: AppIcons.terminal,
                  art: const FeatureTile(FeatureKind.terminal, size: FeatureCard.glyph),
                  title: '内置终端',
                  subtitle: sessionId != null
                      ? '打开当前会话绑定的交互式命令行终端'
                      : '查看本地 Linux 容器环境与实时日志',
                  onTap: () => _push(
                    context,
                    sessionId != null ? TerminalPage(sessionId: sessionId) : const EngineScreen(),
                  ),
                ),
                FeatureCard(
                  icon: AppIcons.plugin,
                  art: const FeatureTile(FeatureKind.plugins, size: FeatureCard.glyph),
                  title: '插件中心',
                  subtitle: '安装、升级与管理 MCP 工具包与原生扩展面板',
                  badge: pluginsCount != null && pluginsCount > 0 ? '$pluginsCount 个' : null,
                  onTap: () => _push(context, const PluginsScreen()),
                ),
                FeatureCard(
                  icon: AppIcons.workspace,
                  art: const FeatureTile(FeatureKind.workspace, size: FeatureCard.glyph),
                  title: '工作区目录',
                  subtitle: '管理本地项目目录、下载目录与共享存储映射',
                  onTap: () => _push(context, const WorkspacesPage()),
                ),
                FeatureCard(
                  icon: AppIcons.remoteHosts,
                  tint: 6,
                  title: '远程电脑连接',
                  subtitle: '通过配对码或 SSH 隧道直连桌面端算力与目录',
                  onTap: () => _push(context, const RemoteScreen()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SettingsSection(
              title: '模型、外观与系统管理',
              children: [
                SettingsTile(
                  icon: AppIcons.providers,
                  tint: SettingsHues.ai,
                  title: '模型与 API 渠道',
                  subtitle: '配置 DeepSeek、OpenAI、Claude 等服务商密钥',
                  onTap: () => _push(context, const ProvidersPage()),
                ),
                const AppearanceEntryTile(tint: SettingsHues.appearance),
                SettingsTile(
                  icon: AppIcons.webConsole,
                  tint: SettingsHues.hosts,
                  title: '网页端工作台',
                  subtitle: '在内置浏览器打开完整 Web 控制台界面',
                  onTap: () => openDshWeb(context, ref),
                ),
                SettingsTile(
                  icon: AppIcons.allFeatures,
                  tint: SettingsHues.general,
                  title: '全部功能总览',
                  subtitle: '集中检索所有对话工具、插件面板与社区入口',
                  onTap: () => _push(context, const AllFeaturesPage()),
                ),
                SettingsTile(
                  icon: AppIcons.settings,
                  tint: SettingsHues.help,
                  title: '系统设置与关于',
                  subtitle: '语音合成、通知提醒、后台保活与 OTA 更新检查',
                  value: hasNewVersion ? const UpdateBadge('新版本') : null,
                  onTap: () => _push(context, const SettingsScreen()),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
