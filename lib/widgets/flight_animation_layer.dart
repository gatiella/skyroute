import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/airport.dart';
import '../models/app_settings.dart';
import '../utils/route_utils.dart';
import '../utils/sound_engine.dart';
import 'plane_painter.dart';

class FlightAnimationLayer extends StatefulWidget {
  final Airport origin;
  final Airport destination;
  final Duration duration;
  final void Function(double progress, double kmCovered, String elapsedTime) onProgress;
  final void Function() onComplete;

  const FlightAnimationLayer({
    super.key,
    required this.origin,
    required this.destination,
    required this.duration,
    required this.onProgress,
    required this.onComplete,
  });

  @override
  State<FlightAnimationLayer> createState() => _FlightAnimationLayerState();
}

class _FlightAnimationLayerState extends State<FlightAnimationLayer>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<LatLng> _routePoints;
  late double _totalKm;
  late double _totalRealHours;
  int _planeIndex = 0;
  double _planeRotation = 0;
  bool _completed = false;

  // 1000 steps = smooth curve even on Mercator flat projection
  static const int _steps = 1000;
  static const int _contrailLength = 60;

  @override
  void initState() {
    super.initState();
    _routePoints = RouteUtils.greatCirclePoints(
      widget.origin,
      widget.destination,
      steps: _steps,
    );
    _totalKm = RouteUtils.distanceKm(widget.origin, widget.destination);
    _totalRealHours = _totalKm / 900;

    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addListener(_onTick)
      ..addStatusListener(_onStatus)
      ..forward();

    SoundEngine().playTakeoff();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) SoundEngine().playEngineLoop(widget.duration);
    });
  }

  void _onTick() {
    final idx = (_controller.value * (_routePoints.length - 1))
        .round()
        .clamp(0, _routePoints.length - 1);

    // Look 5 points ahead for smoother rotation
    double rotation = 0;
    final lookAhead = min(idx + 5, _routePoints.length - 1);
    if (idx < _routePoints.length - 1) {
      final cur = _routePoints[idx];
      final nxt = _routePoints[lookAhead];
      final dx = nxt.longitude - cur.longitude;
      final dy = nxt.latitude - cur.latitude;
      rotation = atan2(dx, dy);
    }

    final kmCovered = _totalKm * _controller.value;
    final elapsed = RouteUtils.formatCompressedTime(_totalRealHours, _controller.value);

    setState(() {
      _planeIndex = idx;
      _planeRotation = rotation;
    });

    widget.onProgress(_controller.value, kmCovered, elapsed);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_completed) {
      _completed = true;
      SoundEngine().playLanding();
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    SoundEngine().stopEngine();
    super.dispose();
  }

  PlaneStyle _mapPlaneStyle(PlaneType t) {
    switch (t) {
      case PlaneType.commercial: return PlaneStyle.commercial;
      case PlaneType.concorde:   return PlaneStyle.concorde;
      case PlaneType.fighter:    return PlaneStyle.fighter;
      case PlaneType.propeller:  return PlaneStyle.propeller;
      case PlaneType.shuttle:    return PlaneStyle.shuttle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final routeColor = settings.routeColor;
    final planeStyle = _mapPlaneStyle(settings.planeType);

    final contrailStart = max(0, _planeIndex - _contrailLength);
    final contrailPoints = _routePoints.sublist(contrailStart, _planeIndex + 1);
    final drawnPoints = _routePoints.sublist(0, _planeIndex + 1);
    final planePos = _routePoints[_planeIndex];

    return Stack(
      children: [
        // Ghost full route dotted
        PolylineLayer(
          polylines: [
            Polyline(
              points: _routePoints,
              strokeWidth: 1.0,
              color: routeColor.withOpacity(0.15),
              pattern: StrokePattern.dotted(),
            ),
          ],
        ),

        // Drawn arc up to plane
        if (drawnPoints.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: drawnPoints,
                strokeWidth: 2.5,
                color: routeColor.withOpacity(0.9),
                gradientColors: [
                  routeColor.withOpacity(0.05),
                  routeColor.withOpacity(0.9),
                ],
              ),
            ],
          ),

        // White contrail fading behind plane
        if (contrailPoints.length > 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: contrailPoints,
                strokeWidth: 4.0,
                color: Colors.white,
                gradientColors: [
                  Colors.white.withOpacity(0.0),
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.45),
                  Colors.white.withOpacity(0.85),
                ],
              ),
            ],
          ),

        // Plane
        MarkerLayer(
          markers: [
            Marker(
              point: planePos,
              width: 52,
              height: 52,
              child: PlaneWidget(
                style: planeStyle,
                rotation: _planeRotation,
                size: 52,
                color: Colors.white,
                glowColor: routeColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
