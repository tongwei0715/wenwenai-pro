import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../state/app_info.dart';
import '../../state/star_prompt.dart' show starLinkOpenerProvider;
import '../../state/update_state.dart';
import '../shell/brand_mark.dart';
import '../shell/page_frame.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import '../update/update_tiles.dart';
import '../wenwen/wenwen_update_dialog.dart';
import 'settings_widgets.dart';

String installedVersionLabel(WidgetRef ref) {
  final installed = ref.watch(appUpdateProvider.select((s) => s.current));
  return installed.build == null ? installed.name : '${installed.name} (${installed.build})';
}

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  static final Uri _officialSite = Uri.parse('https://wenwenai.cn');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    final version = installedVersionLabel(ref);
    return AppPage.list(
      title: l10n.hubAbout,
      children: [
        SettingsSection(
          children: [
            SettingsTile(
              spot: Spots.version,
              value: Text(version, style: AppType.tabular(theme.textTheme.bodyMedium!)),
            ),
            const AppUpdateTiles(),
            SettingsTile(
              key: const ValueKey('about-preview-update-dialog'),
              title: l10n.wenwenUpdatePreviewTitle,
              subtitle: l10n.wenwenUpdatePreviewSub,
              trailing: Icon(AppIcons.featured, size: 18, color: theme.colorScheme.primary),
              onTap: () => unawaited(showWenWenUpdateDialog(context, preview: true)),
            ),
            SettingsTile(
              key: const ValueKey('about-official-website'),
              title: l10n.wenwenOfficialWebsite,
              subtitle: 'https://wenwenai.cn',
              trailing: Icon(AppIcons.openExternal, size: 18, color: colors.textTertiary),
              onTap: () => unawaited(_openLink(context, ref, _officialSite)),
            ),
            SettingsTile(
              spot: Spots.licenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: AppInfo.name,
                applicationVersion: version,
                applicationIcon: const Padding(padding: EdgeInsets.all(12), child: BrandMark(size: 56, tile: true)),
                applicationLegalese: AppInfo.disclaimer,
              ),
            ),
            _link(
              context,
              ref,
              'about-project-license',
              l10n.hubAboutProjectLicense,
              l10n.hubAboutProjectLicenseHint,
              AppInfo.projectLicenseUrl(Localizations.localeOf(context).languageCode),
              spot: Spots.projectLicense,
            ),
            _link(
              context,
              ref,
              'about-contributors',
              l10n.hubAboutContributors,
              AppInfo.officialRepoHost,
              AppInfo.contributorsUrl,
              spot: Spots.contributors,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            children: [
              const BrandMark(size: 32, tile: true),
              const SizedBox(height: 12),
              Text(
                AppInfo.slogan,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(color: colors.textTertiary),
              ),
              const SizedBox(height: 8),
              Text(
                AppInfo.disclaimer,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _link(
    BuildContext context,
    WidgetRef ref,
    String key,
    String title,
    String subtitle,
    String url, {
    SettingSpot? spot,
    VoidCallback? onVisited,
  }) => Semantics(
    link: true,
    child: SettingsTile(
      key: ValueKey(key),
      title: title,
      spot: spot,
      subtitle: subtitle,
      trailing: Icon(AppIcons.openExternal, size: 18, color: DshColors.of(context).textTertiary),
      onTap: () {
        onVisited?.call();
        unawaited(_openLink(context, ref, Uri.parse(url)));
      },
    ),
  );

  Future<void> _openLink(BuildContext context, WidgetRef ref, Uri url) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      if (await ref.read(starLinkOpenerProvider)(url)) return;
    } catch (_) {}
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: url.toString()));
    } catch (_) {
      copied = false;
    }
    if (messenger?.mounted ?? false) {
      messenger!.showSnackBar(
        SnackBar(content: Text(copied ? l10n.shellBrowserUrlCopied : url.toString())),
      );
    }
  }
}
