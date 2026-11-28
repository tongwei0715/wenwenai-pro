import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/pressable.dart';
import '../common/smooth_size.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';

/// 输入框上方的轻量快捷胶囊舱（新对话未输入文字时展示，开始打字后自动平滑收起）。
class WenWenQuickStrip extends StatelessWidget {
  const WenWenQuickStrip({
    super.key,
    required this.controller,
    required this.visible,
    required this.onTreasureBox,
    required this.onGenerateMedia,
    required this.onCamera,
    required this.onFiles,
    this.onCall,
    this.onPhoneControl,
  });

  final ValueListenable<TextEditingValue> controller;
  final bool visible;
  final VoidCallback onTreasureBox;
  final VoidCallback onGenerateMedia;
  final VoidCallback onCamera;
  final VoidCallback onFiles;
  final VoidCallback? onCall;
  final VoidCallback? onPhoneControl;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final show = visible && value.text.trim().isEmpty;
        return SmoothSize(
          duration: AppMotion.of(context, AppMotion.quick),
          curve: AppMotion.std,
          alignment: Alignment.bottomLeft,
          child: !show
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _QuickChip(
                          icon: AppIcons.featured,
                          label: '百宝箱',
                          accent: true,
                          onTap: onTreasureBox,
                        ),
                        const SizedBox(width: 7),
                        _QuickChip(
                          icon: AppIcons.generateMedia,
                          label: '图像生成',
                          onTap: onGenerateMedia,
                        ),
                        const SizedBox(width: 7),
                        _QuickChip(
                          icon: AppIcons.camera,
                          label: '拍照识图',
                          onTap: onCamera,
                        ),
                        const SizedBox(width: 7),
                        _QuickChip(
                          icon: AppIcons.files,
                          label: '上传文档',
                          onTap: onFiles,
                        ),
                        if (onCall != null) ...[
                          const SizedBox(width: 7),
                          _QuickChip(
                            icon: AppIcons.call,
                            label: '语音通话',
                            onTap: onCall!,
                          ),
                        ],
                        if (onPhoneControl != null) ...[
                          const SizedBox(width: 7),
                          _QuickChip(
                            icon: AppIcons.phoneControl,
                            label: '屏幕操控',
                            onTap: onPhoneControl!,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;

  static const _radius = BorderRadius.all(Radius.circular(11));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final rim = accent
        ? scheme.primary.withValues(alpha: dark ? 0.30 : 0.18)
        : (dark
            ? Colors.white.withValues(alpha: 0.09)
            : scheme.onSurface.withValues(alpha: 0.07));
    final fill = accent
        ? scheme.primary.withValues(alpha: dark ? 0.16 : 0.08)
        : (dark
            ? Colors.white.withValues(alpha: 0.06)
            : scheme.surfaceContainerLow.withValues(alpha: 0.88));
    final fg = accent ? scheme.primary : scheme.onSurfaceVariant;
    final shape = SquircleBorder(
      borderRadius: _radius,
      side: BorderSide(color: rim, width: 0.5),
    );

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        haptic: false,
        child: Material(
          color: fill,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            customBorder: shape,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 31),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: fg),
                    const SizedBox(width: 5.5),
                    Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12.5,
                        height: 1.2,
                        fontWeight: accent ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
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
