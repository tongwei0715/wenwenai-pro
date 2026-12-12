import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../pets/pet_prefs.dart';
import '../../state/appearance_state.dart';
import '../common/brief_notice.dart';
import '../common/pressable.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import 'wenwen_brand_hooks.dart';

class _SkinOption {
  const _SkinOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.bgTop,
    required this.bgBottom,
    required this.accent,
    this.linkedPetId,
  });

  /// null 表示恢复「问问电光」默认旗舰玻璃主题。
  final String? id;
  final String title;
  final String subtitle;
  final Color bgTop;
  final Color bgBottom;
  final Color accent;
  final String? linkedPetId;
}

List<_SkinOption> _buildOfficialSkins(L10n l10n) => <_SkinOption>[
  _SkinOption(
    id: null,
    title: l10n.wenwenSkinDefaultTitle,
    subtitle: l10n.wenwenSkinDefaultSub,
    bgTop: const Color(0xFFFFFFFF),
    bgBottom: const Color(0xFFF0F4F9),
    accent: WenWenBrand.electricBlue,
  ),
  const _SkinOption(
    id: 'wenwen-crimson-markw',
    title: '赤金战甲',
    subtitle: 'Mark-W 机甲联动',
    bgTop: Color(0xFF991B1B),
    bgBottom: Color(0xFF1C1012),
    accent: Color(0xFFFBBF24),
    linkedPetId: 'wenwen-markw',
  ),
  const _SkinOption(
    id: 'wenwen-obsidian-gold',
    title: '黑金指挥舱',
    subtitle: 'OLED 纯黑 · 流金',
    bgTop: Color(0xFF18181B),
    bgBottom: Color(0xFF09090B),
    accent: Color(0xFFEAB308),
  ),
  const _SkinOption(
    id: 'wenwen-oriental-paper',
    title: '温润宣纸',
    subtitle: '人文衬线 · 护眼阅读',
    bgTop: Color(0xFFF7F1E5),
    bgBottom: Color(0xFFEDE2CE),
    accent: Color(0xFFB83B2A),
  ),
];

/// 四套「问问Ai 签名级官方皮肤」一键换装卡片条（切换赤金战甲时自动同步切换 Mark-W 机甲形态）。
class WenWenOfficialSkinStrip extends ConsumerWidget {
  const WenWenOfficialSkinStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final skins = _buildOfficialSkins(l10n);
    final currentPackId = ref.watch(appearanceProvider.select((s) => s.themePackId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dsh = DshColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Row(
              children: [
                Text(l10n.wenwenSkinSectionTitle, style: SettingsHeaderStyle.of(context)),
                const Spacer(),
                Text(
                  l10n.wenwenSkinSectionSub,
                  style: theme.textTheme.labelSmall?.copyWith(color: dsh.textTertiary),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 94,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: skins.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = skins[index];
                final selected = currentPackId == item.id;
                return _SkinCard(
                  option: item,
                  selected: selected,
                  scheme: scheme,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    final appearance = ref.read(appearanceProvider.notifier);
                    unawaited(() async {
                      await ThemeRevealHost.run(context, () async {
                        if (item.id == null) {
                          await appearance.selectPreset('mist');
                        } else {
                          await appearance.selectThemePack(item.id);
                        }
                      });
                      if (item.linkedPetId case final petId?) {
                        final curPet = ref.read(petPrefsProvider).packId;
                        if (curPet == 'wenwen-mecha' || curPet == 'wenwen-markw') {
                          await ref.read(petPrefsProvider.notifier).setPack(petId);
                        }
                      }
                      if (!context.mounted) return;
                      showBriefNotice(
                        context,
                        AppLocale.isEnglish ? 'Applied "${item.title}" theme' : '已换装「${item.title}」官方主题',
                      );
                    }());
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class SettingsHeaderStyle {
  static TextStyle? of(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          );
}

class _SkinCard extends StatelessWidget {
  const _SkinCard({
    required this.option,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final _SkinOption option;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLightSwatch = option.bgTop.computeLuminance() > 0.55;
    final titleColor = isLightSwatch ? const Color(0xFF231B15) : Colors.white;
    final subColor = isLightSwatch
        ? const Color(0xFF6B5B4D)
        : Colors.white.withValues(alpha: 0.74);

    return Pressable(
      haptic: false,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.quick),
          width: 138,
          padding: const EdgeInsets.all(12),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [option.bgTop, option.bgBottom],
            ),
            shape: RoundedSuperellipseBorder(
              borderRadius: AppShape.radiusLg,
              side: BorderSide(
                color: selected
                    ? option.accent
                    : (isLightSwatch
                        ? const Color(0xFFD6C7B2)
                        : Colors.white.withValues(alpha: 0.14)),
                width: selected ? 1.8 : 0.6,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: option.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Spacer(),
                  if (selected)
                    Icon(AppIcons.selected, size: 16, color: option.accent),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: titleColor,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    option.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: subColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
