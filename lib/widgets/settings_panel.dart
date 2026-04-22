import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import 'plane_painter.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final accent = settings.accentColor;
    final textColor = settings.textColor;
    final isDark = settings.mapTheme != MapTheme.light;
    final borderColor = isDark ? const Color(0xFF1A2D4A) : const Color(0xFFCCDDEE);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D1E35) : const Color(0xFFF0F5FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── MAP THEME ──────────────────────────────────────────────────
          _SectionLabel('MAP THEME', textColor),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: MapTheme.values.map((t) {
              final active = settings.mapTheme == t;
              return GestureDetector(
                onTap: () => settings.setMapTheme(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? accent.withOpacity(0.18) : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: active ? accent : borderColor, width: active ? 1.5 : 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ThemeIcon(t),
                      const SizedBox(width: 5),
                      Text(_themeName(t),
                        style: TextStyle(
                          color: active ? accent : textColor.withOpacity(0.5),
                          fontSize: 10,
                          letterSpacing: 1,
                          fontWeight: active ? FontWeight.bold : FontWeight.normal,
                        )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // ── PLANE TYPE ─────────────────────────────────────────────────
          _SectionLabel('PLANE TYPE', textColor),
          const SizedBox(height: 8),
          SizedBox(
            height: 70,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: PlaneType.values.map((p) {
                final active = settings.planeType == p;
                final planeStyle = _toStyle(p);
                return GestureDetector(
                  onTap: () => settings.setPlaneType(p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: active ? accent.withOpacity(0.12) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: active ? accent : borderColor, width: active ? 1.5 : 1),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 34,
                          height: 34,
                          child: CustomPaint(
                            painter: PlanePainter(
                              style: planeStyle,
                              color: active ? Colors.white : textColor.withOpacity(0.3),
                              glowColor: active ? accent : textColor.withOpacity(0.2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(_planeName(p),
                          style: TextStyle(
                            color: active ? accent : textColor.withOpacity(0.4),
                            fontSize: 8,
                            letterSpacing: 0.5,
                          )),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          // ── ANIMATION SPEED ────────────────────────────────────────────
          _SectionLabel('FLIGHT DURATION', textColor),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final entry in {30: '30s', 60: '1m', 90: '90s', 120: '2m', 180: '3m'}.entries)
                Expanded(
                  child: GestureDetector(
                    onTap: () => settings.setAnimationSeconds(entry.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: settings.animationSeconds == entry.key
                          ? accent.withOpacity(0.18) : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: settings.animationSeconds == entry.key ? accent : borderColor,
                          width: settings.animationSeconds == entry.key ? 1.5 : 1,
                        ),
                      ),
                      child: Text(entry.value,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: settings.animationSeconds == entry.key ? accent : textColor.withOpacity(0.4),
                          fontSize: 10,
                          fontFamily: 'monospace',
                        )),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // ── SOUND TOGGLE ───────────────────────────────────────────────
          GestureDetector(
            onTap: settings.toggleSound,
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36,
                  height: 20,
                  decoration: BoxDecoration(
                    color: settings.soundEnabled ? accent : borderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 200),
                    alignment: settings.soundEnabled ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(settings.soundEnabled ? Icons.volume_up : Icons.volume_off,
                  color: settings.soundEnabled ? accent : textColor.withOpacity(0.3),
                  size: 15),
                const SizedBox(width: 5),
                Text('SOUND ${settings.soundEnabled ? 'ON' : 'OFF'}',
                  style: TextStyle(
                    color: settings.soundEnabled ? accent : textColor.withOpacity(0.3),
                    fontSize: 10, letterSpacing: 1,
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static PlaneStyle _toStyle(PlaneType p) {
    switch (p) {
      case PlaneType.commercial: return PlaneStyle.commercial;
      case PlaneType.concorde:   return PlaneStyle.concorde;
      case PlaneType.fighter:    return PlaneStyle.fighter;
      case PlaneType.propeller:  return PlaneStyle.propeller;
      case PlaneType.shuttle:    return PlaneStyle.shuttle;
    }
  }

  static String _themeName(MapTheme t) {
    switch (t) {
      case MapTheme.dark:      return 'DARK';
      case MapTheme.light:     return 'LIGHT';
      case MapTheme.ocean:     return 'OCEAN';
      case MapTheme.satellite: return 'SAT';
      case MapTheme.military:  return 'MIL';
    }
  }

  static String _planeName(PlaneType p) {
    switch (p) {
      case PlaneType.commercial: return 'BOEING';
      case PlaneType.concorde:   return 'CONCORDE';
      case PlaneType.fighter:    return 'FIGHTER';
      case PlaneType.propeller:  return 'PROP';
      case PlaneType.shuttle:    return 'SHUTTLE';
    }
  }
}

Widget _ThemeIcon(MapTheme t) {
  switch (t) {
    case MapTheme.dark:      return const Icon(Icons.nights_stay, size: 12, color: Colors.white54);
    case MapTheme.light:     return const Icon(Icons.wb_sunny, size: 12, color: Colors.amber);
    case MapTheme.ocean:     return const Icon(Icons.water, size: 12, color: Color(0xFF00AAFF));
    case MapTheme.satellite: return const Icon(Icons.satellite_alt, size: 12, color: Color(0xFF00FF88));
    case MapTheme.military:  return const Icon(Icons.shield, size: 12, color: Color(0xFF44FF44));
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color textColor;
  const _SectionLabel(this.text, this.textColor);

  @override
  Widget build(BuildContext context) {
    return Text(text,
      style: TextStyle(
        color: textColor.withOpacity(0.35),
        fontSize: 9,
        letterSpacing: 2,
        fontWeight: FontWeight.bold,
      ));
  }
}
