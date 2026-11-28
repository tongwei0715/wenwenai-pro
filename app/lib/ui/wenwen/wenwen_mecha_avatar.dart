import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../pets/pet_prefs.dart';
import '../../state/appearance_state.dart';
import '../common/brief_notice.dart';
import '../theme/theme.dart';

/// 问问Ai Pro 原创双机甲形态。
enum WenWenMechaVariant {
  /// 默认旗舰：深空钛黑 + 电光蓝护目镜 + 暖金聚变核芯
  cyberTitanium,

  /// 热血限定：赤焰红 + 流光钛金面甲 + 冰蓝五边形聚变核
  crimsonMarkW,
}

/// 当前生效的机甲视觉形态：自动联动「赤金战甲」官方皮肤与当前选中的桌宠包。
final effectiveMechaVariantProvider = Provider<WenWenMechaVariant>((ref) {
  final packId = ref.watch(petPrefsProvider.select((p) => p.packId));
  if (packId == 'wenwen-markw') return WenWenMechaVariant.crimsonMarkW;
  if (packId == 'wenwen-mecha') {
    final themeId = ref.watch(appearanceProvider.select((s) => s.themePackId));
    if (themeId == 'wenwen-crimson-markw') return WenWenMechaVariant.crimsonMarkW;
    return WenWenMechaVariant.cyberTitanium;
  }
  final themeId = ref.watch(appearanceProvider.select((s) => s.themePackId));
  return themeId == 'wenwen-crimson-markw'
      ? WenWenMechaVariant.crimsonMarkW
      : WenWenMechaVariant.cyberTitanium;
});

/// 一键切换「钛金电光机甲」与「赤金战甲 Mark-W」（同步更新悬浮桌宠与首屏机甲）。
void switchWenWenMechaVariant(
  BuildContext context,
  WidgetRef ref,
  WenWenMechaVariant target,
) {
  HapticFeedback.selectionClick();
  final nextPack = target == WenWenMechaVariant.crimsonMarkW
      ? 'wenwen-markw'
      : 'wenwen-mecha';
  unawaited(ref.read(petPrefsProvider.notifier).setPack(nextPack));
  final label = target == WenWenMechaVariant.crimsonMarkW
      ? '已切换至「赤金战甲 Mark-W」形态'
      : '已切换至「钛金电光机甲」形态';
  showBriefNotice(context, label);
}

void toggleWenWenMechaVariant(BuildContext context, WidgetRef ref) {
  final current = ref.read(effectiveMechaVariantProvider);
  final next = current == WenWenMechaVariant.cyberTitanium
      ? WenWenMechaVariant.crimsonMarkW
      : WenWenMechaVariant.cyberTitanium;
  switchWenWenMechaVariant(context, ref, next);
}

/// 矢量高精度原创机甲形象组件（支持悬浮呼吸、护目镜流光与胸口聚变核脉动）。
class WenWenMechaAvatar extends ConsumerStatefulWidget {
  const WenWenMechaAvatar({
    super.key,
    this.size = 58,
    this.variant,
    this.animate = true,
  });

  final double size;

  /// 指定形态；为 null 时自动跟随 [effectiveMechaVariantProvider]。
  final WenWenMechaVariant? variant;
  final bool animate;

  @override
  ConsumerState<WenWenMechaAvatar> createState() => _WenWenMechaAvatarState();
}

class _WenWenMechaAvatarState extends ConsumerState<WenWenMechaAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(WenWenMechaAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) _syncAnimation();
  }

  void _syncAnimation() {
    final shouldRun = widget.animate && !AppMotion.reduced(context);
    if (shouldRun && !_breath.isAnimating) {
      _breath.repeat();
    } else if (!shouldRun && _breath.isAnimating) {
      _breath
        ..stop()
        ..value = 0.25;
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final WenWenMechaVariant resolved =
        widget.variant ?? ref.watch<WenWenMechaVariant>(effectiveMechaVariantProvider);
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.size,
        height: widget.size * 1.08,
        child: CustomPaint(
          painter: _MechaVectorPainter(
            variant: resolved,
            phase: _breath,
          ),
        ),
      ),
    );
  }
}

class _MechaVectorPainter extends CustomPainter {
  _MechaVectorPainter({
    required this.variant,
    required this.phase,
  }) : super(repaint: phase);

  final WenWenMechaVariant variant;
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value * 2 * math.pi;
    final bob = math.sin(t) * 2.4;
    final pulse = 0.80 + 0.20 * math.sin(t * 2);
    final isMarkW = variant == WenWenMechaVariant.crimsonMarkW;

    canvas.save();
    canvas.scale(size.width / 120.0, size.height / 130.0);
    canvas.translate(0, bob);

    final armorGrad = ui.Gradient.linear(
      const Offset(24, 14),
      const Offset(96, 114),
      isMarkW
          ? const [Color(0xFFEF4444), Color(0xFF881313)]
          : const [Color(0xFF3B66FF), Color(0xFF1E293B)],
    );
    final goldGrad = ui.Gradient.linear(
      const Offset(34, 20),
      const Offset(86, 86),
      isMarkW
          ? const [Color(0xFFFDE68A), Color(0xFFD97706)]
          : const [Color(0xFFFFE074), Color(0xFFF59E0B)],
    );
    final eyeGlowColor = isMarkW ? const Color(0xFF7DD3FC) : const Color(0xFF38BDF8);
    final rimColor = isMarkW ? const Color(0xFFF87171) : const Color(0xFF60A5FA);

    // 1. 推进器微光
    final thrustPaint = Paint()
      ..color = eyeGlowColor.withValues(alpha: 0.32 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(const Rect.fromLTWH(42, 115, 12, 9), thrustPaint);
    canvas.drawOval(const Rect.fromLTWH(66, 115, 12, 9), thrustPaint);

    // 2. 头盔侧翼天线 / 冠饰
    if (!isMarkW) {
      final finL = Path()
        ..moveTo(26, 36)
        ..lineTo(17, 19)
        ..lineTo(31, 28)
        ..close();
      final finR = Path()
        ..moveTo(94, 36)
        ..lineTo(103, 19)
        ..lineTo(89, 28)
        ..close();
      canvas.drawPath(finL, Paint()..shader = goldGrad);
      canvas.drawPath(finR, Paint()..shader = goldGrad);
    } else {
      final crest = Path()
        ..moveTo(54, 10)
        ..lineTo(66, 10)
        ..lineTo(63, 24)
        ..lineTo(57, 24)
        ..close();
      canvas.drawPath(crest, Paint()..shader = goldGrad);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(20, 40, 8, 19), const Radius.circular(4)),
        Paint()..shader = goldGrad,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(92, 40, 8, 19), const Radius.circular(4)),
        Paint()..shader = goldGrad,
      );
    }

    // 3. 机甲外层头盔装甲
    final helmet = Path()
      ..moveTo(31, 23)
      ..cubicTo(45, 12, 75, 12, 89, 23)
      ..lineTo(95, 45)
      ..lineTo(90, 69)
      ..lineTo(73, 82)
      ..lineTo(47, 82)
      ..lineTo(30, 69)
      ..lineTo(25, 45)
      ..close();
    canvas.drawPath(helmet, Paint()..shader = armorGrad);
    canvas.drawPath(
      helmet,
      Paint()
        ..color = rimColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 4. 面甲（钛金深空内舱 vs 赤金流光面甲）
    final faceplate = Path()
      ..moveTo(39, 25)
      ..lineTo(60, 34)
      ..lineTo(81, 25)
      ..lineTo(86, 46)
      ..lineTo(81, 66)
      ..lineTo(67, 76)
      ..lineTo(53, 76)
      ..lineTo(39, 66)
      ..lineTo(34, 46)
      ..close();
    if (isMarkW) {
      canvas.drawPath(faceplate, Paint()..shader = goldGrad);
      final visorBand = Path()
        ..moveTo(38, 44)
        ..lineTo(82, 44)
        ..lineTo(79, 55)
        ..lineTo(64, 57)
        ..lineTo(60, 53)
        ..lineTo(56, 57)
        ..lineTo(41, 55)
        ..close();
      canvas.drawPath(visorBand, Paint()..color = const Color(0xFF1C1917));
    } else {
      canvas.drawPath(faceplate, Paint()..color = const Color(0xFF0F172A));
      canvas.drawPath(
        faceplate,
        Paint()
          ..shader = goldGrad
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1,
      );
    }

    // 5. 发光全息护目镜双眸
    final eyeL = Path()
      ..moveTo(40, 46.5)
      ..lineTo(55, 49)
      ..lineTo(53.5, 54.5)
      ..lineTo(39.5, 52)
      ..close();
    final eyeR = Path()
      ..moveTo(80, 46.5)
      ..lineTo(65, 49)
      ..lineTo(66.5, 54.5)
      ..lineTo(80.5, 52)
      ..close();
    final eyeBlur = Paint()
      ..color = eyeGlowColor.withValues(alpha: 0.78 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    canvas.drawPath(eyeL, eyeBlur);
    canvas.drawPath(eyeR, eyeBlur);
    canvas.drawPath(eyeL, Paint()..color = const Color(0xFFE0F2FE));
    canvas.drawPath(eyeR, Paint()..color = const Color(0xFFE0F2FE));

    // 6. 胸甲与方舟聚变反应核
    final torso = Path()
      ..moveTo(35, 84)
      ..lineTo(85, 84)
      ..lineTo(92, 108)
      ..lineTo(76, 119)
      ..lineTo(44, 119)
      ..lineTo(28, 108)
      ..close();
    canvas.drawPath(torso, Paint()..shader = armorGrad);
    canvas.drawPath(
      torso,
      Paint()
        ..shader = goldGrad
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7,
    );

    if (isMarkW) {
      final pentCore = Path()
        ..moveTo(60, 89)
        ..lineTo(71, 98)
        ..lineTo(67, 111)
        ..lineTo(53, 111)
        ..lineTo(49, 98)
        ..close();
      canvas.drawPath(pentCore, Paint()..color = const Color(0xFF0F172A));
      canvas.drawPath(
        pentCore,
        Paint()
          ..shader = goldGrad
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    } else {
      canvas.drawCircle(const Offset(60, 101), 11, Paint()..color = const Color(0xFF0F172A));
      canvas.drawCircle(
        const Offset(60, 101),
        11,
        Paint()
          ..shader = goldGrad
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.3,
      );
    }

    canvas.drawCircle(
      const Offset(60, 101),
      7.2 * pulse,
      Paint()
        ..color = eyeGlowColor.withValues(alpha: 0.72)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(const Offset(60, 101), 4.2, Paint()..color = eyeGlowColor);
    canvas.drawCircle(const Offset(60, 101), 2.1, Paint()..color = Colors.white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MechaVectorPainter old) => old.variant != variant;
}
