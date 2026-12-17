import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../state/update_state.dart';
import '../../update/release.dart' show ReleaseInfo, releaseNotesFor;
import '../common/app_dialog.dart';
import '../common/brief_notice.dart';
import '../fx/metal/metal_badge.dart';
import '../shell/brand_mark.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import '../update/update_sheet.dart' show formatUpdateSize, showUpdateSheet;
import 'wenwen_sparkle.dart';

/// Choice returned by [showWenWenUpdateDialog].
enum WenWenUpdateChoice { upgrade, later, skip, details }

/// Extracts up to [maxItems] concise highlight lines from [release]'s markdown notes.
List<String> extractReleaseHighlights(
  ReleaseInfo release,
  String languageCode, {
  int maxItems = 3,
}) {
  final raw = releaseNotesFor(release, languageCode);
  if (raw.trim().isEmpty || maxItems <= 0) return const [];
  final bullets = <String>[];
  final plain = <String>[];
  final bulletPrefix = RegExp(r'^(?:[-*•]+|\d+[.)])\s+');
  final divider = RegExp(r'^(?:[-*_]){3,}$');
  final linkPattern = RegExp(r'\[([^\]]+)\]\([^)]+\)');
  final edgeStarPattern = RegExp(r'(?<!\w)\*|\*(?!\w)');

  String cleanMarkdown(String input) {
    var text = input.trim();
    text = text.replaceAllMapped(linkPattern, (m) => m.group(1)!);
    return text
        .replaceAll('**', '')
        .replaceAll('__', '')
        .replaceAll('`', '')
        .replaceAll(edgeStarPattern, '')
        .trim();
  }

  for (final line in raw.split(RegExp(r'\r?\n'))) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#') || divider.hasMatch(trimmed)) continue;
    final bulletMatch = bulletPrefix.firstMatch(trimmed);
    if (bulletMatch != null) {
      final cleaned = cleanMarkdown(trimmed.substring(bulletMatch.end));
      if (cleaned.isNotEmpty) {
        bullets.add(cleaned);
        if (bullets.length >= maxItems) return bullets;
      }
      continue;
    }
    final cleaned = cleanMarkdown(trimmed.startsWith('>') ? trimmed.substring(1) : trimmed);
    if (cleaned.isNotEmpty && plain.length < maxItems) plain.add(cleaned);
  }
  return bullets.isNotEmpty ? bullets : plain;
}

String _formatReleaseDate(DateTime time) {
  final local = time.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}

/// Shows the centered frosted-glass new-version popup card and handles the user's choice.
///
/// When [preview] is true and no update is pending, renders sample highlights for the
/// currently installed version and shows a brief confirmation if "立即升级" is tapped.
Future<WenWenUpdateChoice?> showWenWenUpdateDialog(BuildContext context, {bool preview = false}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final choice = await showAppDialog<WenWenUpdateChoice>(
    context: context,
    builder: (_) => WenWenUpdateDialog(preview: preview),
  );
  if (!context.mounted) return choice;
  switch (choice) {
    case WenWenUpdateChoice.details:
      await showUpdateSheet(context);
    case WenWenUpdateChoice.skip:
      await container.read(appUpdateProvider.notifier).skipLatest();
    case WenWenUpdateChoice.upgrade:
      final update = container.read(appUpdateProvider);
      if (preview && !update.hasUpdate) {
        ScaffoldMessenger.maybeOf(context)?.showBriefNotice(context.l10n.wenwenUpdatePreviewToast);
        return choice;
      }
      if (update.noticeOnly) {
        final uri = update.noticePage;
        if (uri != null) {
          final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
          if (!ok && context.mounted) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(content: Text(appL10n.updateBrowserOpenFailed(uri.host, uri.path))),
            );
          }
        } else {
          await showUpdateSheet(context);
        }
        return choice;
      }
      if (!update.busy && update.asset != null && update.task == UpdateTaskPhase.idle) {
        unawaited(container.read(appUpdateProvider.notifier).startDownload());
      }
      await showUpdateSheet(context);
    case WenWenUpdateChoice.later || null:
      break;
  }
  return choice;
}

/// Centered frosted-glass update offer dialog styled with the WenWen Electric visual grammar.
class WenWenUpdateDialog extends ConsumerWidget {
  const WenWenUpdateDialog({super.key, this.preview = false});

  final bool preview;

  static const _maxWidth = 368.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = DshColors.of(context);
    final update = ref.watch(appUpdateProvider);
    final latest = update.latest;
    if (latest == null && !preview) return const SizedBox.shrink();

    final isSyntheticPreview = preview && latest == null;
    final targetVersionName = isSyntheticPreview ? update.current.name : latest!.version.name;
    final size = isSyntheticPreview ? null : update.downloadSize;
    final publishedAt = isSyntheticPreview ? null : latest!.publishedAt;
    final facts = [
      l10n.updateCurrentVersion(update.current.name),
      ?(size == null ? null : formatUpdateSize(size)),
      ?(publishedAt == null ? null : _formatReleaseDate(publishedAt)),
      if (isSyntheticPreview) l10n.wenwenUpdatePreviewBadge,
    ].join(' · ');

    final List<String> highlights;
    if (isSyntheticPreview) {
      highlights = [
        l10n.wenwenUpdatePreviewNote1,
        l10n.wenwenUpdatePreviewNote2,
        l10n.wenwenUpdatePreviewNote3,
      ];
    } else {
      final extracted = extractReleaseHighlights(latest!, Localizations.localeOf(context).languageCode);
      highlights = extracted.isEmpty ? [l10n.wenwenUpdateDefaultHighlight] : extracted;
    }

    const buttonHeight = Size.fromHeight(46);

    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: _maxWidth),
      child: GlassSurface(
        tier: GlassTier.sheet,
        borderRadius: AppShape.radiusXl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    width: 54,
                    height: 52,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(left: 0, top: 2, child: BrandMark(size: 48, tile: true)),
                        Positioned(
                          right: -2,
                          top: -2,
                          child: RepaintBoundary(child: WenWenSparkle(size: 18, spinning: true)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.updateNewVersionFound,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            MetalBadge(text: 'v$targetVersionName', scale: 0.9),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.wenwenBrandShort} $targetVersionName',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          facts,
                          style: AppType.tabular(
                            theme.textTheme.bodySmall!.copyWith(color: colors.textTertiary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    key: const ValueKey('wenwen-update-close'),
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(WenWenUpdateChoice.later),
                    constraints: const BoxConstraints.tightFor(width: 36, height: 36),
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    color: colors.textTertiary,
                    icon: const Icon(AppIcons.close),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GlassSurface(
                tier: GlassTier.card,
                borderRadius: AppShape.radiusLg,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, item) in highlights.indexed) ...[
                      if (index > 0) const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Icon(AppIcons.featured, size: 13, color: scheme.primary),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (!isSyntheticPreview) ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          key: const ValueKey('wenwen-update-details'),
                          borderRadius: AppShape.radiusSm,
                          onTap: () => Navigator.of(context).pop(WenWenUpdateChoice.details),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    l10n.wenwenUpdateMoreDetails,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(AppIcons.disclosure, size: 14, color: scheme.primary),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!update.noticeOnly) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(AppIcons.completed, size: 14, color: colors.textTertiary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.updateInstallKeepsData,
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('wenwen-update-later'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: buttonHeight,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () => Navigator.of(context).pop(WenWenUpdateChoice.later),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.commonLater, maxLines: 1, softWrap: false),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('wenwen-update-now'),
                      style: FilledButton.styleFrom(
                        minimumSize: buttonHeight,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () => Navigator.of(context).pop(WenWenUpdateChoice.upgrade),
                      icon: const Icon(AppIcons.running, size: 16),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.wenwenUpdateNowCta, maxLines: 1, softWrap: false),
                      ),
                    ),
                  ),
                ],
              ),
              if (!isSyntheticPreview && !update.isSkipped) ...[
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    key: const ValueKey('wenwen-update-skip'),
                    onPressed: () => Navigator.of(context).pop(WenWenUpdateChoice.skip),
                    child: Text(
                      l10n.updateSkipVersion,
                      style: theme.textTheme.labelMedium?.copyWith(color: colors.textTertiary),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
