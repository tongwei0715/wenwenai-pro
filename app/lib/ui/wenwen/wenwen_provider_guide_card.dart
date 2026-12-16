import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../state/providers_state.dart';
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
    this.featured = false,
  });

  final String badge;
  final String name;
  final String baseUrl;
  final bool featured;
}

List<_ProviderPreset> _buildPresets(L10n l10n) => <_ProviderPreset>[
  _ProviderPreset(
    badge: l10n.wenwenProviderPresetOfficialBadge,
    name: l10n.wenwenProviderPresetOfficialName,
    baseUrl: 'https://api.wenwenai.cn/v1',
    featured: true,
  ),
  _ProviderPreset(
    badge: l10n.wenwenProviderPresetSiliconBadge,
    name: 'SiliconFlow',
    baseUrl: 'https://api.siliconflow.cn/v1',
  ),
  _ProviderPreset(
    badge: l10n.wenwenProviderPresetOpenRouterBadge,
    name: 'OpenRouter',
    baseUrl: 'https://openrouter.ai/api/v1',
  ),
  _ProviderPreset(
    badge: l10n.wenwenProviderPresetVolcBadge,
    name: l10n.wenwenProviderPresetVolcName,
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
            presetApi: ProviderApi.openaiCompletions,
          ),
        ),
      );
      return;
    }

    unawaited(Clipboard.setData(ClipboardData(text: preset.baseUrl)));
    final l10n = context.l10n;
    final msg = conn != null && view.readOnly
        ? l10n.wenwenProviderCopiedReadOnly(preset.name)
        : l10n.wenwenProviderCopiedReady(preset.name);
    showBriefNotice(context, msg);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final presets = _buildPresets(l10n);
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
                            l10n.wenwenProviderGuideTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            l10n.wenwenProviderGuideSub,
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
                    for (final preset in presets)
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
                        l10n.wenwenProviderWebsiteHint,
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
