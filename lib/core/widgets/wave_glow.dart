import 'package:flutter/material.dart';

/// Soft ambient halo with an optional travelling border beam.
/// The animated beam is reserved for the main blue Explore card.
class WaveGlow extends StatefulWidget {
  const WaveGlow({
    super.key,
    required this.child,
    required this.radius,
    this.spread = 11,
    this.borderBeam = false,
  });

  final Widget child;
  final double radius;
  final double spread;
  final bool borderBeam;

  @override
  State<WaveGlow> createState() => _WaveGlowState();
}

class _WaveGlowState extends State<WaveGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      controller
        ..stop()
        ..value = 0.18;
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _HaloPainter(widget.radius, widget.spread),
              ),
            ),
          ),
          RepaintBoundary(child: widget.child),
          if (widget.borderBeam)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BorderBeamPainter(
                      controller,
                      widget.radius,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.radius, this.spread);

  final double radius;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    final card = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(
      card.inflate(2),
      Paint()
        ..color = const Color(0x3375B8FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawRRect(
      card.inflate(spread * 0.12),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0x2275B8FF),
    );
  }

  @override
  bool shouldRepaint(covariant _HaloPainter old) =>
      old.radius != radius || old.spread != spread;
}

class _BorderBeamPainter extends CustomPainter {
  _BorderBeamPainter(this.animation, this.radius)
      : super(repaint: animation);

  final Animation<double> animation;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final border = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1.1),
      Radius.circular(radius - 1),
    );
    final path = Path()..addRRect(border);

    for (final metric in path.computeMetrics()) {
      final length = metric.length;
      final head = animation.value * length;
      const tailFraction = 0.16;
      final start = head - length * tailFraction;
      final segments = <Path>[];

      if (start < 0) {
        if (head > 0) segments.add(metric.extractPath(0, head));
        segments.add(
          metric.extractPath((length + start).clamp(0.0, length).toDouble(), length),
        );
      } else {
        segments.add(metric.extractPath(start, head));
      }

      for (final segment in segments) {
        canvas.drawPath(
          segment,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round
            ..color = const Color(0x667CCBFF)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
        canvas.drawPath(
          segment,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFBDE7FF),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BorderBeamPainter old) =>
      old.radius != radius;
}
