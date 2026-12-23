import 'package:flutter/material.dart';

const _graphite = Color(0xFF53606E);

Paint _pencil(double opacity, [double width = .8]) => Paint()
  ..color = _graphite.withOpacity(opacity)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// Temple photo blended into the right side of the blue Explore card.
class HeroTemplePhoto extends StatelessWidget {
  const HeroTemplePhoto({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: FractionallySizedBox(
      widthFactor: .69,
      heightFactor: 1,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          colors: [Color(0x00000000), Color(0x40000000), Color(0xD9000000), Color(0xF2000000)],
          stops: [0, .25, .56, 1],
        ).createShader(bounds),
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/mayapur_temple.jpg', fit: BoxFit.cover, excludeFromSemantics: true),
          // Soft warm-yellow tint that also lowers the contrast.
          const ColoredBox(color: Color(0x24FFD98A)),
        ]),
      ),
    ),
  );
}

/// Pencil sketch behind the header, with a pale water tint below it.
class HeaderBackdrop extends StatelessWidget {
  const HeaderBackdrop({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Stack(children: [
        Container(
          height: 320,
          decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00DCEBFA), Color(0x00DCEBFA), Color(0x80DCEBFA), Color(0x00DCEBFA)],
            stops: [0, .4, .65, 1],
          )),
        ),
        Image.asset('assets/images/header_sketch.png', width: double.infinity, fit: BoxFit.fitWidth, opacity: const AlwaysStoppedAnimation(.85)),
      ]),
    ),
  );
}

/// Very faint river ripples behind the Discover More section.
class RiverSketchPainter extends CustomPainter {
  const RiverSketchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(-17, -8, size.width + 17, size.height + 20);
    canvas.save();
    canvas.clipRect(area);
    var row = 0;
    for (var y = area.top + 6; y < area.bottom; y += 9, row++) {
      // Lines get gently stronger towards the bottom.
      final paint = _pencil(.06 + .14 * (y - area.top) / area.height, .8);
      final path = Path()..moveTo(area.left - (row * 29) % 60, y);
      for (var x = area.left - (row * 29) % 60; x < area.right; x += 60) {
        path.relativeQuadraticBezierTo(15, -3.5, 30, 0);
        path.relativeQuadraticBezierTo(15, 3.5, 30, 0);
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
