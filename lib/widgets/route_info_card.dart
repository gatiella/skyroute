import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/airport.dart';
import '../models/app_settings.dart';
import '../utils/route_utils.dart';

class RouteInfoCard extends StatelessWidget {
  final Airport origin;
  final Airport destination;
  final double kmCovered;
  final String elapsedTime;
  final double progress;

  const RouteInfoCard({
    super.key,
    required this.origin,
    required this.destination,
    this.kmCovered = 0,
    this.elapsedTime = '00:00',
    this.progress = 0,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final accent = settings.accentColor;
    final textColor = settings.textColor;
    final totalKm = RouteUtils.distanceKm(origin, destination);
    final time = RouteUtils.estimatedFlightTime(totalKm);
    final bearing = RouteUtils.bearingDegrees(origin, destination);
    final dir = RouteUtils.compassDirection(bearing);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          // Airport badges
          Row(
            children: [
              _AptBadge(code: origin.code, city: origin.city, color: const Color(0xFFFF6B35), textColor: textColor),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward, color: textColor.withOpacity(0.3), size: 14),
              ),
              _AptBadge(code: destination.code, city: destination.city, color: const Color(0xFFFFE066), textColor: textColor),
            ],
          ),
          const SizedBox(height: 10),

          // Live counters (if flying)
          if (progress > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _LiveCounter(
                    label: 'KM COVERED',
                    value: kmCovered.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},'),
                    color: accent,
                  ),
                  Container(width: 1, height: 30, color: accent.withOpacity(0.2)),
                  _LiveCounter(
                    label: 'FLIGHT TIME',
                    value: elapsedTime,
                    color: const Color(0xFFFFE066),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: accent.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
                minHeight: 3,
              ),
            ),
            const SizedBox(height: 8),
          ],

          _InfoRow(label: 'TOTAL DIST', value: '${totalKm.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} km', valueColor: accent, textColor: textColor),
          const SizedBox(height: 4),
          _InfoRow(label: 'EST. TIME', value: time, textColor: textColor),
          const SizedBox(height: 4),
          _InfoRow(label: 'DIRECTION', value: '$dir (${bearing.round()}°)', textColor: textColor),
        ],
      ),
    );
  }
}

class _LiveCounter extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _LiveCounter({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color.withOpacity(0.6), fontSize: 9, letterSpacing: 1)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: color, fontSize: 15, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _AptBadge extends StatelessWidget {
  final String code, city;
  final Color color, textColor;
  const _AptBadge({required this.code, required this.city, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(code, style: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w900, fontFamily: 'monospace')),
            Text(city, style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  final Color textColor;
  const _InfoRow({required this.label, required this.value, required this.textColor, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 9, letterSpacing: 1)),
        Text(value, style: TextStyle(color: valueColor ?? textColor, fontSize: 11, fontFamily: 'monospace')),
      ],
    );
  }
}
