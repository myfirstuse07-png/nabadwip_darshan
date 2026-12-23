import 'dart:math' as math;
import 'package:flutter/material.dart';

/// The hero artwork, sized so the logo and the four feature icons are never
/// cropped, stretched or covered. It may paint below its own box (under the
/// sheet), but only with the bottom wave band.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  static const asset = 'assets/images/login_hero.png';
  static const aspect = 941 / 1671;

  // Fractions of the artwork height, measured on the PNG.
  static const logoTop = .025;
  static const iconsTop = .85;
  static const iconsBottom = .95;

  static const bottomColor = Color(0xFF4D2001);

  /// Where the artwork goes inside [area]; [topInset] is the status bar height.
  static Rect artRect(Size area, double topInset) {
    final height = math.max(
      0.0,
      math.min(
        area.width / aspect,
        math.min(area.height / iconsBottom, (area.height - topInset) / (iconsBottom - logoTop)),
      ),
    );
    final width = height * aspect;
    final shift = math.max(0.0, topInset - logoTop * height);
    return Rect.fromLTWH((area.width - width) / 2, shift, width, height);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(builder: (context, constraints) {
      final art = artRect(constraints.biggest, topInset);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _BackdropPainter(art))),
          Positioned.fromRect(
            key: const Key('hero_art'),
            rect: art,
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              semanticLabel: 'Welcome to Nabadwip',
            ),
          ),
          Positioned(
            left: art.left,
            top: art.top + art.height * iconsTop,
            width: art.width,
            height: art.height * (iconsBottom - iconsTop),
            child: const SizedBox.expand(key: Key('hero_icon_row')),
          ),
        ],
      );
    });
  }
}

/// Fills the space around the artwork with colours sampled from its edges.
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.art);
  final Rect art;

  // The top edge, left to right.
  static const _top = [
    Color(0xFF31230A), Color(0xFF4B4730), Color(0xFF2674D4), Color(0xFF2573DA),
    Color(0xFF6F7E86), Color(0xFF645130), Color(0xFF513B0B), Color(0xFF2B240D),
    Color(0xFF261D0B),
  ];

  // Average of both side edges, top to bottom.
  static const _edge = [
    Color(0xFF2A1B05), Color(0xFF7A602F), Color(0xFF967143), Color(0xFFB77520),
    Color(0xFFDE9F65), Color(0xFFA5561F), Color(0xFF390B03), Color(0xFF180900),
    Color(0xFF4C1D00),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = LoginHero.bottomColor);
    if (art.top > 0) {
      // Column by column match with the artwork's top edge (dark leaves, blue sky).
      final strip = Rect.fromLTRB(art.left, 0, art.right, art.top + 1);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, art.top),
        Paint()..shader = const LinearGradient(colors: _top).createShader(strip),
      );
    }
    if (art.left < .5) return;
    final sides = Rect.fromLTRB(0, art.top, size.width, art.bottom);
    canvas.drawRect(
      sides,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _edge,
        ).createShader(sides),
    );
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.art != art;
}
