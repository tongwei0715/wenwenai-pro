import 'dart:async';

import 'package:dsh_client/dsh_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../state/connection_state.dart';
import '../../state/providers_state.dart';
import '../../state/read_list_cache.dart';
import '../../state/read_list_identity.dart';
import '../common/brief_notice.dart';
import '../common/pressable.dart';
import '../providers/provider_form_page.dart';
import '../settings/settings_widgets.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';

class _ProviderPreset {
  const _ProviderPreset({
    required this.badge,
    required this.name,
    required this.baseUrl,
    this.api = ProviderApi.openaiCompletions,
    this.featured = false,
  });

  final String badge;
  final String name;
  final String baseUrl;
  final ProviderApi api;
  final bool featured;
}

const _presets = <_ProviderPreset>[
  _ProviderPreset(
    badge: '问问官方聚合 (预留)',
    name: '问问Ai 聚合通道',
    baseUrl: 'https://api.wenwenai.cn/v1',
    featured: true,
  ),
  _ProviderPreset(
    badge: 'SiliconFlow 硅基流动',
    name: 'SiliconFlow',
    baseUrl: 'https://api.siliconflow.cn/v1',
  ),
  _ProviderPreset(
    badge: 'OpenRouter 全球路由',
    name: 'OpenRouter',
    baseUrl: 'https://openrouter.ai/api/v1',
  ),
  _ProviderPreset(
    badge: '火山方舟 Ark',
    name: '火山方舟',
    baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
  ),
];

/// 嵌入在「模型与渠道」顶部的问问Ai 极速接入引导卡：
/// 支持主流兼容端点一键预填表（免手敲 URL），并为 `api.wenwenai.cn` 官方中转预留快捷入口。
class WenWenProviderGuideCard extends ConsumerWidget {
  const WenWenProviderGuideCard({super.key});

  void _onTapPreset(BuildContext context, WidgetRef ref, _ProviderPreset preset) {
    HapticFeedback.selectionClick();
    final conn = ref.read(readListLiveConnectionProvider);
    final view = ref.read(providerListViewProvider);
    final snapshot = view.authoritative ? ref.read(customProvidersProvider).value : null;

    if (conn != null && !view.readOnly && snapshot != null && snapshot.supported) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProviderFormPage(
            presetName: preset.name,
            presetBaseUrl: preset.baseUrl,
            presetApi: preset.api,
          ),
        ),
      );
      return;
    }

    unawaited(Clipboard.setData(ClipboardData(text: preset.baseUrl)));
    showBriefNotice(context, '已复制 ${preset.name} 接口地址，引擎就绪后即可粘贴添加');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);
    final dark = theme.brightness == Brightness.dark;
    final rim = dark
        ? Colors.white.withValues(alpha: 0.10)
        : scheme.onSurface.withValues(alpha: 0.07);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: GlassSurface(
        tier: GlassTier.card,
        borderRadius: AppShape.radiusLg,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withValues(alpha: dark ? 0.12 : 0.06),
                Colors.transparent,
              ],
            ),
            shape: RoundedSuperellipseBorder(
              borderRadius: AppShape.radiusLg,
              side: BorderSide(color: rim, width: 0.5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SettingsIcon(AppIcons.providers, tint: 1),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '问问Ai 极速接入台',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '点选预设通道免手输接口地址，填入 API Key 即可拉取模型列表',
                            style: theme.textTheme.bodySmall?.copyWith(color: dsh.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in _presets)
                      Pressable(
                        haptic: false,
                        child: GestureDetector(
                          onTap: () => _onTapPreset(context, ref, preset),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: preset.featured
                                  ? scheme.primary.withValues(alpha: dark ? 0.22 : 0.10)
                                  : (dark
                                      ? Colors.white.withValues(alpha: 0.07)
                                      : scheme.onSurface.withValues(alpha: 0.05)),
                              shape: StadiumBorder(
                                side: preset.featured
                                    ? BorderSide(
                                        color: scheme.primary.withValues(alpha: dark ? 0.45 : 0.25),
                                        width: 0.6,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    preset.featured ? AppIcons.featured : AppIcons.add,
                                    size: 13.5,
                                    color: preset.featured ? scheme.primary : scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    preset.badge,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: preset.featured ? scheme.primary : scheme.onSurface,
                                      fontWeight: preset.featured ? FontWeight.w700 : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => unawaited(
                    launchUrl(
                      Uri.parse('https://wenwenai.cn'),
                      mode: LaunchMode.externalApplication,
                    ).catchError((_) => false),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.openExternal, size: 13, color: scheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        '访问问问官网查看完整模型配置教程 (wenwenai.cn)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
