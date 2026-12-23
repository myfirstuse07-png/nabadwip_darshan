import 'package:flutter/material.dart';
import '../../core/widgets/wave_glow.dart';
import '../../core/widgets/press_feedback.dart';

/// One Discover More category. [key] is also the image filename.
class DiscoverItem {
  const DiscoverItem(this.key, this.title, this.subtitle);
  final String key;
  final String title;
  final String subtitle;
  String get asset => 'assets/images/$key.jpg';
}

/// Shared by the Home strip (first three) and the See All screen.
const discoverItems = [
  DiscoverItem('temples', 'Temples', 'Explore sacred temples & shrines'),
  DiscoverItem('ghats', 'Ghats', 'Discover serene holy riverfronts'),
  DiscoverItem('mayapur', 'Mayapur', 'Visit the grand spiritual monument'),
  DiscoverItem('sweet_shop', 'Sweet Shop', 'Taste authentic local sweets'),
  DiscoverItem('hotels', 'Hotels', 'Find comfortable places to stay'),
];

/// 16:9 photo card with a dark scrim and text on the image.
class DiscoverCard extends StatelessWidget {
  const DiscoverCard({super.key, required this.item, required this.onTap, this.large = false});
  final DiscoverItem item;
  final VoidCallback onTap;
  final bool large;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: PressFeedback(
      radius: 16,
      child: WaveGlow(
      radius: 16,
      spread: 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(
            item.asset,
            fit: BoxFit.cover,
            // Keeps the dome in view when the square Mayapur photo is cropped.
            alignment: item.key == 'mayapur' ? const Alignment(0, -.4) : Alignment.center,
            cacheWidth: 1080,
            excludeFromSemantics: true,
          ),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x1A000000), Color(0x66000000), Color(0xE6000000)],
            stops: [0, .48, 1],
          ))),
          Positioned(
            left: large ? 16 : 10,
            right: large ? 16 : 8,
            bottom: large ? 14 : 8,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: large ? 20 : 14, fontWeight: FontWeight.w800, color: Colors.white)),
              Text(item.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: large ? 13 : 10.5, height: 1.2, color: Colors.white)),
            ]),
          ),
          Material(color: Colors.transparent, child: InkWell(onTap: onTap)),
        ]),
      ),
    )),
  );
}
