import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/widgets/press_feedback.dart';

const _sheetColor = Color(0xFFF8F4EF);
const _red = Color(0xFFD32F2F);
const _grey = Color(0xFF6F6F76);
const _tabHeight = 18.0;

class LoginSheet extends StatelessWidget {
  const LoginSheet({
    super.key,
    required this.busy,
    required this.onGoogle,
    required this.onTerms,
    required this.onPrivacy,
  });

  final bool busy;
  final VoidCallback onGoogle;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final reduce = MediaQuery.of(context).disableAnimations;
    const grey = TextStyle(fontSize: 13, color: _grey);
    return TweenAnimationBuilder<double>(
      key: const Key('login_sheet'),
      tween: Tween(begin: 0, end: 1),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: CustomPaint(
          painter: const _SheetPainter(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 166 + _tabHeight + bottom),
            child: Stack(
              children: [
                const Positioned(
                  top: 5,
                  left: 0,
                  right: 0,
                  child: Center(child: CustomPaint(size: Size(40, 26), painter: _LotusPainter())),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: bottom,
                  height: 52,
                  child: const IgnorePointer(child: CustomPaint(painter: _SkylinePainter())),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(24, _tabHeight + 24, 24, bottom + 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _GoogleButton(busy: busy, onTap: onGoogle),
                      const SizedBox(height: 10),
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('By continuing you agree to our', style: grey),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Link('Terms of Service', onTerms),
                            const Text(' & ', style: grey),
                            _Link('Privacy Policy', onPrivacy),
                          ],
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

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(label, style: const TextStyle(fontSize: 13, color: _red)),
          ),
        ),
      );
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.busy, required this.onTap});
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressFeedback(
        radius: 18,
        enabled: !busy,
        child: SizedBox(
          height: 56,
          child: Material(
            color: const Color(0xFFEEF0F3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFE2E5EA)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('google_button'),
              onTap: busy ? null : onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 24,
                      child: busy
                          ? const CircularProgressIndicator(strokeWidth: 2.5)
                          : SvgPicture.string(_googleG),
                    ),
                    const Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF202124),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFF5F6368)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

// Google's standard "G" mark.
const _googleG = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">
<path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/>
<path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/>
<path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/>
<path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/>
</svg>''';

/// Warm white sheet with 32dp corners and an arched tab on the top edge.
class _SheetPainter extends CustomPainter {
  const _SheetPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, c = w / 2;
    const top = _tabHeight, r = 32.0;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, top + r)
      ..arcToPoint(const Offset(r, top), radius: const Radius.circular(r))
      ..lineTo(c - 48, top)
      ..cubicTo(c - 32, top, c - 30, 0, c, 0)
      ..cubicTo(c + 30, 0, c + 32, top, c + 48, top)
      ..lineTo(w - r, top)
      ..arcToPoint(Offset(w, top + r), radius: const Radius.circular(r))
      ..lineTo(w, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = _sheetColor);
  }

  @override
  bool shouldRepaint(_SheetPainter old) => false;
}

class _LotusPainter extends CustomPainter {
  const _LotusPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset(size.width / 2, size.height - 6);
    final fill = Paint()..color = _red;
    // angle from vertical (radians), length
    const petals = [(-1.15, 13.0), (1.15, 13.0), (-.6, 16.0), (.6, 16.0), (0.0, 19.0)];
    for (final (angle, length) in petals) {
      canvas
        ..save()
        ..translate(base.dx, base.dy)
        ..rotate(angle);
      final petal = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-5.5, -length * .55, 0, -length)
        ..quadraticBezierTo(5.5, -length * .55, 0, 0);
      canvas
        ..drawPath(petal, fill)
        ..drawPath(
          petal,
          Paint()
            ..color = _sheetColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = .8,
        )
        ..restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - 18, base.dy - 3)
        ..quadraticBezierTo(base.dx, base.dy + 9, base.dx + 18, base.dy - 3),
      Paint()
        ..color = _red.withValues(alpha: .45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_LotusPainter old) => false;
}

/// Faint temple spires and ghat arches along the bottom of the sheet.
class _SkylinePainter extends CustomPainter {
  const _SkylinePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF7A3B12).withValues(alpha: .09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final base = size.height - 2;
    canvas.drawLine(Offset(0, base), Offset(size.width, base), line);
    for (var x = 0.0; x < size.width; x += 120) {
      // Temple: plinth, curved spire and finial.
      canvas.drawPath(
        Path()
          ..moveTo(x + 10, base)
          ..lineTo(x + 10, base - 18)
          ..lineTo(x + 46, base - 18)
          ..lineTo(x + 46, base)
          ..moveTo(x + 14, base - 18)
          ..quadraticBezierTo(x + 18, base - 40, x + 28, base - 44)
          ..quadraticBezierTo(x + 38, base - 40, x + 42, base - 18)
          ..moveTo(x + 28, base - 44)
          ..lineTo(x + 28, base - 51),
        line,
      );
      // Two ghat arches.
      for (final left in [x + 58, x + 86]) {
        canvas.drawPath(
          Path()
            ..moveTo(left, base)
            ..lineTo(left, base - 12)
            ..arcToPoint(Offset(left + 22, base - 12), radius: const Radius.circular(11))
            ..lineTo(left + 22, base),
          line,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SkylinePainter old) => false;
}
