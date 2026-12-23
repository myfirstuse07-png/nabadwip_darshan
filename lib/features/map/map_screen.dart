import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/press_feedback.dart';

/// Interactive Nabadwip–Mayapur map using MapLibre and OpenFreeMap tiles.
/// No place markers are added in this first map-only phase.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const String _styleUrl =
      'https://tiles.openfreemap.org/styles/liberty';

  MapLibreMapController? _controller;
  bool _styleLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        automaticallyImplyLeading: widget.showBack,
        title: const Text(
          'Explore Map',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset map view',
            onPressed: _resetCamera,
            icon: PressFeedback(radius: 22, child: const Icon(Icons.center_focus_strong_rounded)),
          ),
        ],
      ),
      body: Stack(
        children: [
          MapLibreMap(
            styleString: _styleUrl,
            initialCameraPosition: const CameraPosition(
              target: LatLng(23.4036, 88.3676),
              zoom: 12.2,
            ),
            compassEnabled: true,
            rotateGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            zoomGesturesEnabled: true,
            myLocationEnabled: false,
            onMapCreated: (controller) {
              _controller = controller;
            },
            onStyleLoadedCallback: () {
              if (mounted) {
                setState(() {
                  _styleLoaded = true;
                });
              }
            },
          ),
          if (!_styleLoaded)
            const Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Color(0xFFF6F8FB),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppTheme.blue),
                        SizedBox(height: 14),
                        Text(
                          'Loading Nabadwip & Mayapur map…',
                          style: TextStyle(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 12,
            bottom: 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.92),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Text(
                  '© OpenStreetMap contributors · © OpenFreeMap',
                  style: TextStyle(fontSize: 10, color: Color(0xFF354052)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _resetCamera() {
    _controller?.animateCamera(
      CameraUpdate.newCameraPosition(
        const CameraPosition(target: LatLng(23.4036, 88.3676), zoom: 12.2),
      ),
    );
  }
}
