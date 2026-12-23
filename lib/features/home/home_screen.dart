import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/wave_glow.dart';
import '../../core/widgets/press_feedback.dart';
import '../common/feature_screen.dart';
import '../map/map_screen.dart';
import 'discover_card.dart';
import 'home_backdrop.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final search = TextEditingController();
  late final AnimationController animation;
  late final AnimationController _launchArrowController;
  @override
  void initState() {
    super.initState();
    animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
    _launchArrowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 460));
  }
  @override
  void dispose() {
    search.dispose();
    animation.dispose();
    _launchArrowController.dispose();
    super.dispose();
  }
  void open(String title, String subtitle, IconData icon) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FeatureScreen(title: title, subtitle: subtitle, icon: icon, showBack: true)));
  }

  void openMap() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MapScreen(showBack: true)));
  }

  Future<void> _startExploring() async {
    if (_launchArrowController.isAnimating) return;
    await _launchArrowController.forward(from: 0);
    if (!mounted) return;
    final size = MediaQuery.of(context).size;
    Navigator.of(context).push(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 760),
      reverseTransitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (_, __, ___) => const MapScreen(showBack: true),
      transitionsBuilder: (context, routeAnimation, secondaryAnimation, child) {
        final expansion = CurvedAnimation(parent: routeAnimation, curve: Curves.easeInOutCubic);
        return AnimatedBuilder(
          animation: expansion,
          child: child,
          builder: (context, mapPage) {
            final t = expansion.value;
            final start = Rect.fromLTWH(18, size.height * .57, 164, 52);
            final end = Offset.zero & size;
            final rect = Rect.lerp(start, end, t)!;
            return Stack(fit: StackFit.expand, children: [
              Opacity(opacity: ((t - .68) / .32).clamp(0.0, 1.0), child: mapPage),
              if (t < .999)
                Positioned.fromRect(
                  rect: rect,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC32C),
                      borderRadius: BorderRadius.circular(lerpDouble(15, 0, t)!),
                      boxShadow: [BoxShadow(color: const Color(0xFF003778).withOpacity(.24 * (1 - t)), blurRadius: 22 * (1 - t), spreadRadius: 2)],
                    ),
                    child: Center(child: Opacity(
                      opacity: (1 - (t * 1.35).clamp(0.0, 1.0)),
                      child: const Icon(Icons.arrow_forward_rounded, color: Color(0xFF19304E), size: 28),
                    )),
                  ),
                ),
            ]);
          },
        );
      },
    ));
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppTheme.background,
    child: CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(17, 9, 17, 0),
          sliver: SliverList(delegate: SliverChildListDelegate([
            Stack(clipBehavior: Clip.none, children: [
              const Positioned(left: -17, right: -17, top: -9, child: HeaderBackdrop()),
              Column(children: [
                header(),
                const SizedBox(height: 18),
                searchBox(),
                const SizedBox(height: 21),
                quickActions(),
              ]),
            ]),
            const SizedBox(height: 22),
            hero(),
            const SizedBox(height: 20),
          ])),
        ),
        SliverToBoxAdapter(
          child: CustomPaint(
            painter: const RiverSketchPainter(),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 17), child: discoverHeader()),
                discoverCards(),
              ]),
            ),
          ),
        ),
      ],
    ),
  );

  Widget header() => Row(children: [
    const _BrandMark(),
    const SizedBox(width: 11),
    const Expanded(child: Text('NABADWIP\nDARSHAN', style: TextStyle(fontFamily: 'serif', fontSize: 25, height: 1.02, fontWeight: FontWeight.w900, color: AppTheme.navy, letterSpacing: .25))),
    IconButton(
      tooltip: 'Notifications',
      onPressed: () => open('Notifications', 'Visitor notices and important updates will appear here.', Icons.notifications_none_rounded),
      icon: PressFeedback(radius: 24, child: const Icon(Icons.notifications_none_rounded, size: 30, color: AppTheme.navy)),
    ),
  ]);

  Widget searchBox() => Container(
    height: 57,
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.07), blurRadius: 14, offset: const Offset(0, 4))]),
    child: TextField(
      controller: search,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) => open('Search', value.trim().isEmpty ? 'Search Nabadwip & Mayapur.' : 'Search results for “${value.trim()}” will appear here.', Icons.search_rounded),
      decoration: const InputDecoration(
        hintText: 'Search Nabadwip & Mayapur...',
        hintStyle: TextStyle(color: Color(0xFF737B86), fontSize: 15),
        prefixIcon: Icon(Icons.search_rounded, size: 28, color: AppTheme.ink),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 17),
      ),
    ),
  );

  Widget quickActions() {
    const items = [
      _Action('Temples', Icons.temple_hindu_rounded, 'Browse temples and prepare a visit route.'),
      _Action('Sweet Shop', Icons.cake_rounded, 'Find sweet shops and famous local sweets.'),
      _Action('Ghats', Icons.waves_rounded, 'Explore river ghats and visitor access information.'),
      _Action('Tour Planner', Icons.calendar_month_rounded, 'Create and organise a day-wise tour plan.'),
      _Action('Hotels', Icons.hotel_rounded, 'Find hotels and guest houses around Nabadwip and Mayapur.'),
      _Action('Saved Places', Icons.bookmark_rounded, 'Open the places you have bookmarked.'),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth > 24 ? (constraints.maxWidth - 24) / 3 : 0.0;
      return Wrap(
        spacing: 12, runSpacing: 12,
        children: items.map((item) => SizedBox(
          width: width,
          child: PressFeedback(
            radius: 16,
            child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              if (const ['Temples', 'Sweet Shop', 'Ghats', 'Hotels'].contains(item.title)) {
                openMap();
              } else {
                open(item.title, item.description, item.icon);
              }
            },
            child: Column(children: [
              Container(
                height: 62, width: double.infinity,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 9, offset: const Offset(0, 3))]),
                child: Icon(item.icon, size: 33, color: item.title == 'Ghats' ? const Color(0xFF168BC5) : AppTheme.navy),
              ),
              const SizedBox(height: 6),
              Text(item.title, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 12, height: 1.08, fontWeight: FontWeight.w800, color: AppTheme.ink)),
            ]),
          )),
        )).toList(),
      );
    });
  }

  Widget hero() => AnimatedBuilder(
    animation: animation,
    builder: (context, child) => Transform.translate(offset: Offset(0, -1.5 * animation.value), child: child),
    child: WaveGlow(radius: 27, spread: 13, borderBeam: true, child: Container(
      height: 229, width: double.infinity, clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0754A0), Color(0xFF003778), Color(0xFF006B9A)]),
        boxShadow: [BoxShadow(color: AppTheme.blue.withOpacity(.2), blurRadius: 16, offset: const Offset(0, 7))],
      ),
      child: Stack(children: [
        const Positioned.fill(child: HeroTemplePhoto()),
        Positioned(right: -16, top: -23, child: Icon(Icons.eco_rounded, size: 125, color: Colors.lightGreenAccent.withOpacity(.16))),
        Positioned(left: 19, top: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Explore', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
          const Text('Nabadwip &', style: TextStyle(fontFamily: 'serif', fontSize: 32, height: 1.05, fontWeight: FontWeight.w800, color: Colors.white)),
          const Text('Mayapur', style: TextStyle(fontFamily: 'serif', fontSize: 35, height: 1, fontWeight: FontWeight.w900, color: AppTheme.gold)),
          const SizedBox(height: 8),
          const Text('A Journey of Faith & Heritage', style: TextStyle(fontSize: 13, color: Colors.white)),
          const SizedBox(height: 17),
          PressFeedback(
            radius: 14,
            child: ElevatedButton.icon(
              onPressed: _startExploring,
              icon: AnimatedBuilder(
                animation: _launchArrowController,
                builder: (_, icon) => Transform.translate(
                  offset: Offset(-12 + 24 * Curves.easeInOut.transform(_launchArrowController.value), 0),
                  child: icon,
                ),
                child: const Icon(Icons.arrow_forward_rounded, size: 19),
              ),
              label: const Text('Start Exploring'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: const Color(0xFF19304E), padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 11), textStyle: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ])),
        Positioned(left: 0, right: 0, bottom: 0, child: Container(height: 6, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFFC32C), Color(0xFF00A7B7), Color(0xFF0055A2)])))),
      ]),
    )),
  );

  void openDiscoverAll() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DiscoverAllScreen(onOpenMap: openMap),
    ));
  }

  Widget discoverHeader() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text('Discover More', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppTheme.navy)),
      PressFeedback(radius: 10, child: TextButton(onPressed: openDiscoverAll, child: const Text('See All  →', style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.navy)))),
    ],
  );

  Widget discoverCards() => SizedBox(
    height: 127,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      // Room around the cards so the glow is not clipped.
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (context, index) => SizedBox(
        width: 176,
        child: DiscoverCard(item: discoverItems[index], onTap: openMap),
      ),
    ),
  );
}

class DiscoverAllScreen extends StatelessWidget {
  const DiscoverAllScreen({super.key, required this.onOpenMap});

  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    appBar: AppBar(
      title: const Text('Discover More', style: TextStyle(fontWeight: FontWeight.w900)),
      backgroundColor: Colors.white,
      foregroundColor: AppTheme.navy,
      elevation: 0,
    ),
    body: ListView.separated(
      padding: const EdgeInsets.all(17),
      itemCount: discoverItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) => DiscoverCard(item: discoverItems[index], onTap: onOpenMap, large: true),
    ),
  );
}

class _Action {
  const _Action(this.title, this.icon, this.description);
  final String title;
  final IconData icon;
  final String description;
}
class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => SizedBox(width: 68, height: 68, child: CustomPaint(painter: _BrandPainter()));
}
class _BrandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .53);
    final gold = Paint()..color = const Color(0xFFEFB52D)..style = PaintingStyle.stroke..strokeWidth = 2;
    final blue = Paint()..color = AppTheme.navy;
    canvas.drawArc(Rect.fromCircle(center: c, radius: 26), 3.35, 2.45, false, gold);
    canvas.drawCircle(c, 21, gold..strokeWidth = 1.2);
    final spire = Path()..moveTo(c.dx, 3)..lineTo(c.dx - 4, 17)..lineTo(c.dx + 4, 17)..close();
    canvas.drawPath(spire, Paint()..color = const Color(0xFFFFC43D));
    final dome = Path()
      ..moveTo(c.dx - 19, c.dy + 9)
      ..quadraticBezierTo(c.dx - 16, c.dy - 13, c.dx, c.dy - 20)
      ..quadraticBezierTo(c.dx + 16, c.dy - 13, c.dx + 19, c.dy + 9)
      ..close();
    canvas.drawPath(dome, blue);
    final white = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2;
    canvas.drawLine(Offset(c.dx, c.dy - 9), Offset(c.dx, c.dy + 10), white);
    canvas.drawLine(Offset(c.dx - 9, c.dy + 2), Offset(c.dx + 9, c.dy + 2), white);
    final wave = Paint()..color = const Color(0xFF0795B6)..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(7, 57)..quadraticBezierTo(29, 49, 48, 58)..quadraticBezierTo(57, 62, 64, 57);
    canvas.drawPath(path, wave);
    final path2 = Path()..moveTo(10, 62)..quadraticBezierTo(31, 55, 49, 63)..quadraticBezierTo(57, 66, 63, 62);
    canvas.drawPath(path2, Paint()..color = AppTheme.blue..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
