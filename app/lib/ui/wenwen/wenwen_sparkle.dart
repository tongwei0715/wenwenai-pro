import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/motion.dart';

/// Gemini 极简星芒渐变色板（Google Blue → Indigo Violet → Soft Coral）。
const wenwenSparkleColors = <Color>[
  Color(0xFF4285F4),
  Color(0xFF7C5CFA),
  Color(0xFFD96570),
];

/// 问问Ai 四芒星标 `✦`（用于首屏问候与 AI 回复流起首，生成中自带柔和流光脉动）。
class WenWenSparkle extends StatefulWidget {
  const WenWenSparkle({
    super.key,
    this.size = 20,
    this.spinning = false,
  });

  final double size;
  final bool spinning;

  @override
  State<WenWenSparkle> createState() => _WenWenSparkleState();
}

class _WenWenSparkleState extends State<WenWenSparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(WenWenSparkle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spinning != widget.spinning) _sync();
  }

  void _sync() {
    final active = widget.spinning && !AppMotion.reduced(context);
    if (active && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!active && _ctrl.isAnimating) {
      _ctrl
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _SparklePainter(progress: _ctrl, spinning: widget.spinning),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.progress, required this.spinning})
      : super(repaint: progress);

  final Animation<double> progress;
  final bool spinning;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final r = math.min(w, h) * 0.48;
    final pinch = r * 0.14;

    canvas.save();
    canvas.translate(cx, cy);
    if (spinning) {
      final t = progress.value * 2 * math.pi;
      final scale = 0.90 + 0.10 * math.sin(t);
      canvas.scale(scale, scale);
      canvas.rotate(math.sin(t) * 0.22);
    }

    final path = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(pinch, -pinch, r, 0)
      ..quadraticBezierTo(pinch, pinch, 0, r)
      ..quadraticBezierTo(-pinch, pinch, -r, 0)
      ..quadraticBezierTo(-pinch, -pinch, 0, -r)
      ..close();

    final angle = spinning ? progress.value * 2 * math.pi : 0.65;
    final dx = math.cos(angle) * r;
    final dy = math.sin(angle) * r;
    final paint = Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.linear(
        Offset(-dx, -dy),
        Offset(dx, dy),
        wenwenSparkleColors,
        const [0.0, 0.55, 1.0],
      );

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.spinning != spinning;
}

/// Gemini 标志性的丝滑蓝紫珊瑚渐变文字。
class WenWenGradientText extends StatelessWidget {
  const WenWenGradientText(
    this.text, {
    super.key,
    required this.style,
  });

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: wenwenSparkleColors,
        stops: [0.0, 0.56, 1.0],
      ).createShader(bounds),
      child: Text(text, style: style),
    );
  }
}
