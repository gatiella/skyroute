import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/airport.dart';
import '../models/app_settings.dart';
import '../data/airports.dart';
import '../data/cities.dart';
import '../utils/route_utils.dart';
import '../utils/sound_engine.dart';
import '../widgets/airport_search_field.dart';
import '../widgets/route_info_card.dart';
import '../widgets/flight_animation_layer.dart';
import '../widgets/settings_panel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final _mapController = MapController();
  Airport? _origin;
  Airport? _destination;
  bool _isAnimating = false;
  bool _routeDrawn = false;
  bool _completed = false;
  Key _animKey = UniqueKey();

  double _kmCovered = 0;
  String _elapsedTime = '00:00';
  double _flightProgress = 0;

  // HUD pulse animation
  late AnimationController _hudPulse;
  late Animation<double> _hudPulseAnim;

  static Color _continentColor(String country) {
    const africa    = {'Kenya','Tanzania','Uganda','Ethiopia','Egypt','South Africa','Nigeria','Ghana','Morocco','Rwanda','Zimbabwe','Zambia','Malawi','Mozambique','Madagascar','Mauritius','Seychelles','Liberia','Sierra Leone','Burkina Faso','Benin','Niger','Equatorial Guinea','Gabon','Congo','DR Congo','Eritrea','Djibouti','Somalia','Namibia','Botswana','Eswatini','Lesotho','Cape Verde','Gambia','Guinea-Bissau','Guinea','Togo','Chad','Central African Republic','Cameroon','Senegal','Ivory Coast','Mali','Sudan','South Sudan'};
    const europe    = {'United Kingdom','France','Germany','Spain','Italy','Netherlands','Switzerland','Austria','Belgium','Denmark','Sweden','Norway','Finland','Poland','Czech Republic','Hungary','Romania','Bulgaria','Greece','Turkey','Portugal','Ireland','Russia','Ukraine','Latvia','Estonia','Lithuania','Serbia','Croatia','Slovenia','North Macedonia','Albania','Bosnia','Montenegro','Kosovo','Cyprus','Belarus','Moldova','Georgia','Armenia','Azerbaijan','Iceland','Luxembourg'};
    const namerica  = {'USA','Canada','Mexico','Cuba','Costa Rica','Panama','Honduras','Nicaragua','El Salvador','Guatemala','Dominican Republic','Jamaica','Bahamas','Sint Maarten','Antigua','Barbados','Trinidad & Tobago','Guyana','Suriname'};
    const samerica  = {'Brazil','Argentina','Chile','Colombia','Peru','Ecuador','Venezuela','Paraguay','Uruguay','Bolivia'};
    const middleeast= {'UAE','Qatar','Saudi Arabia','Kuwait','Bahrain','Oman','Jordan','Lebanon','Israel','Iran','Iraq','Syria','Yemen'};
    const asia      = {'Japan','South Korea','China','Hong Kong','Macau','Taiwan','Singapore','Malaysia','Thailand','Indonesia','Philippines','Vietnam','Myanmar','Cambodia','Laos','Sri Lanka','Bangladesh','India','Nepal','Pakistan','Afghanistan','Uzbekistan','Kazakhstan','Kyrgyzstan','Tajikistan','Turkmenistan','Mongolia'};
    const oceania   = {'Australia','New Zealand','Fiji','Samoa','Tonga','Nauru','Palau','Micronesia','Marshall Islands','Kiribati','Tuvalu','Solomon Islands','Vanuatu','New Caledonia','French Polynesia'};

    if (africa.contains(country))     return const Color(0xFFFF9500);
    if (europe.contains(country))     return const Color(0xFF4488FF);
    if (namerica.contains(country))   return const Color(0xFF44DD88);
    if (samerica.contains(country))   return const Color(0xFF88FF44);
    if (middleeast.contains(country)) return const Color(0xFFFFDD00);
    if (asia.contains(country))       return const Color(0xFFFF44AA);
    if (oceania.contains(country))    return const Color(0xFF44FFEE);
    return const Color(0xFFAAAAAA);
  }

  @override
  void initState() {
    super.initState();
    _hudPulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _hudPulseAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _hudPulse, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hudPulse.dispose();
    super.dispose();
  }

  void _plotRoute() {
    if (_origin == null || _destination == null) return;
    SoundEngine().playSwoosh();
    setState(() {
      _routeDrawn = true;
      _isAnimating = true;
      _completed = false;
      _kmCovered = 0;
      _elapsedTime = '00:00';
      _flightProgress = 0;
      _animKey = UniqueKey();
    });
    _fitMap();
    Navigator.of(context).pop(); // close bottom sheet
  }

  void _replayRoute() {
    if (_origin == null || _destination == null) return;
    SoundEngine().playSwoosh();
    setState(() {
      _isAnimating = true;
      _completed = false;
      _kmCovered = 0;
      _elapsedTime = '00:00';
      _flightProgress = 0;
      _animKey = UniqueKey();
    });
  }

  void _clearRoute() {
    SoundEngine().stopEngine();
    setState(() {
      _origin = null;
      _destination = null;
      _routeDrawn = false;
      _isAnimating = false;
      _completed = false;
      _kmCovered = 0;
      _elapsedTime = '00:00';
      _flightProgress = 0;
    });
  }

  void _fitMap() {
    if (_origin == null || _destination == null) return;
    try {
      final bounds = LatLngBounds.fromPoints([_origin!.latLng, _destination!.latLng]);
      _mapController.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)),
      );
    } catch (_) {}
  }

  void _onAirportTap(Airport ap) {
    setState(() {
      if (_origin == null) {
        _origin = ap;
      } else if (_destination == null && ap.code != _origin!.code) {
        _destination = ap;
      } else if (_origin != null && _destination != null) {
        _origin = ap;
        _destination = null;
        _routeDrawn = false;
        _isAnimating = false;
        _completed = false;
      } else {
        _origin = ap;
      }
    });
  }

  void _openPanel() {
    final settings = context.read<AppSettings>();
    final isDark = settings.mapTheme != MapTheme.light;
    final panelColor = settings.panelColor;
    final accent = settings.accentColor;
    final textColor = settings.textColor;
    final borderColor = isDark ? const Color(0xFF1A2D4A) : const Color(0xFFCCDDEE);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          bool showSettings = false;
          return DraggableScrollableSheet(
            initialChildSize: 0.75,
            minChildSize: 0.4,
            maxChildSize: 0.95,
            builder: (_, controller) => Container(
              decoration: BoxDecoration(
                color: panelColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  // drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 6),
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: Row(
                      children: [
                        Text('✈', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text('SkyRoute', style: TextStyle(color: accent, fontSize: 18, fontWeight: FontWeight.w900, fontFamily: 'monospace')),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: accent.withOpacity(0.2)),
                          ),
                          child: Text('${kAirports.length} airports',
                            style: TextStyle(color: accent, fontSize: 11, fontFamily: 'monospace')),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                      children: [
                        // Search fields
                        ChangeNotifierProvider.value(
                          value: settings,
                          child: AirportSearchField(
                            label: 'ORIGIN AIRPORT',
                            selected: _origin,
                            accentColor: const Color(0xFFFF6B35),
                            onSelected: (ap) {
                              setState(() { _origin = ap; _routeDrawn = false; _isAnimating = false; _completed = false; });
                              setSheetState(() {});
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        ChangeNotifierProvider.value(
                          value: settings,
                          child: AirportSearchField(
                            label: 'DESTINATION AIRPORT',
                            selected: _destination,
                            accentColor: const Color(0xFFFFE066),
                            onSelected: (ap) {
                              setState(() { _destination = ap; _routeDrawn = false; _isAnimating = false; _completed = false; });
                              setSheetState(() {});
                            },
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: GestureDetector(
                                onTap: _origin != null && _destination != null ? _plotRoute : null,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    gradient: _origin != null && _destination != null
                                      ? LinearGradient(colors: [accent, accent.withBlue(80)])
                                      : null,
                                    color: _origin != null && _destination != null
                                      ? null : borderColor.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'PLOT ROUTE',
                                      style: TextStyle(
                                        color: _origin != null && _destination != null
                                          ? Colors.black : textColor.withOpacity(0.3),
                                        fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (_routeDrawn || _origin != null) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () { _clearRoute(); setSheetState(() {}); },
                                child: Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.red.withOpacity(0.2)),
                                  ),
                                  child: Icon(Icons.close, color: Colors.red.withOpacity(0.7), size: 20),
                                ),
                              ),
                            ],
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Customise toggle
                        StatefulBuilder(builder: (_, setSS) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => setSS(() => showSettings = !showSettings),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                                decoration: BoxDecoration(
                                  color: accent.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: accent.withOpacity(0.2)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.tune, color: accent, size: 15),
                                    const SizedBox(width: 8),
                                    Text('CUSTOMISE', style: TextStyle(color: accent, fontSize: 10, letterSpacing: 1.5)),
                                    const Spacer(),
                                    Text('MAP · PLANE · SPEED · SOUND',
                                      style: TextStyle(color: textColor.withOpacity(0.3), fontSize: 8)),
                                    const SizedBox(width: 6),
                                    Icon(showSettings ? Icons.expand_less : Icons.expand_more, color: accent, size: 16),
                                  ],
                                ),
                              ),
                            ),
                            if (showSettings) ...[
                              const SizedBox(height: 8),
                              ChangeNotifierProvider.value(
                                value: settings,
                                child: const SettingsPanel(),
                              ),
                            ],
                          ],
                        )),

                        const SizedBox(height: 14),

                        // Legend
                        Wrap(
                          spacing: 10, runSpacing: 6,
                          children: [
                            _LegRow(color: const Color(0xFFFF9500), label: 'Africa'),
                            _LegRow(color: const Color(0xFF4488FF), label: 'Europe'),
                            _LegRow(color: const Color(0xFF44DD88), label: 'N.America'),
                            _LegRow(color: const Color(0xFF88FF44), label: 'S.America'),
                            _LegRow(color: const Color(0xFFFFDD00), label: 'Mid.East'),
                            _LegRow(color: const Color(0xFFFF44AA), label: 'Asia'),
                            _LegRow(color: const Color(0xFF44FFEE), label: 'Oceania'),
                            _LegRow(color: const Color(0xFFFF6B35), label: 'Origin'),
                            _LegRow(color: const Color(0xFFFFE066), label: 'Destination'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('TIP: Tap any dot on map to select airport',
                          style: TextStyle(color: textColor.withOpacity(0.25), fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final accent = settings.accentColor;
    final textColor = settings.textColor;
    final isDark = settings.mapTheme != MapTheme.light;
    final panelColor = settings.panelColor;
    final borderColor = isDark ? const Color(0xFF1A2D4A) : const Color(0xFFCCDDEE);

    return Scaffold(
      backgroundColor: settings.backgroundColor,
      body: Stack(
        children: [

          // ── FULLSCREEN MAP ───────────────────────────────────────────────
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(20, 10),
                initialZoom: 2.5,
                minZoom: 1.5,
                maxZoom: 12,
                backgroundColor: settings.backgroundColor,
              ),
              children: [
                TileLayer(
                  urlTemplate: settings.tileUrl,
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.skyroute.app',
                  retinaMode: MediaQuery.devicePixelRatioOf(context) > 1.0,
                ),

                // City labels
                MarkerLayer(
                  markers: kCityLabels.map((city) => Marker(
                    point: city.latLng,
                    width: 80,
                    height: 20,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 3, height: 3,
                          decoration: BoxDecoration(color: textColor.withOpacity(0.45), shape: BoxShape.circle)),
                        Text(city.name,
                          style: TextStyle(
                            color: textColor.withOpacity(0.5),
                            fontSize: 7.5,
                            fontWeight: FontWeight.w600,
                            shadows: isDark
                              ? [const Shadow(color: Colors.black, blurRadius: 3, offset: Offset(1,1))]
                              : [const Shadow(color: Colors.white, blurRadius: 2)],
                          ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  )).toList(),
                ),

                // Airport dots
                MarkerLayer(
                  markers: kAirports.map((ap) {
                    final isOrigin = _origin?.code == ap.code;
                    final isDest   = _destination?.code == ap.code;
                    final dotColor = isOrigin
                      ? const Color(0xFFFF6B35)
                      : isDest ? const Color(0xFFFFE066)
                      : _continentColor(ap.country);
                    final size = isOrigin || isDest ? 13.0 : 5.0;
                    return Marker(
                      point: ap.latLng,
                      width: size + 12,
                      height: size + 12,
                      child: GestureDetector(
                        onTap: () => _onAirportTap(ap),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: size, height: size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor,
                              boxShadow: isOrigin || isDest
                                ? [BoxShadow(color: dotColor.withOpacity(0.8), blurRadius: 10, spreadRadius: 2)]
                                : null,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Flight animation
                if (_isAnimating && _origin != null && _destination != null)
                  FlightAnimationLayer(
                    key: _animKey,
                    origin: _origin!,
                    destination: _destination!,
                    duration: Duration(seconds: settings.animationSeconds),
                    onProgress: (progress, km, elapsed) {
                      if (mounted) setState(() {
                        _flightProgress = progress;
                        _kmCovered = km;
                        _elapsedTime = elapsed;
                      });
                    },
                    onComplete: () {
                      if (mounted) setState(() {
                        _completed = true;
                        _isAnimating = false;
                      });
                    },
                  ),
              ],
            ),
          ),

          // ── TOP BAR — route summary ──────────────────────────────────────
          if (_origin != null || _destination != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 12, right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: panelColor.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                  boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 12)],
                ),
                child: Row(
                  children: [
                    if (_origin != null) ...[
                      Text(_origin!.code,
                        style: TextStyle(color: const Color(0xFFFF6B35), fontSize: 16,
                          fontWeight: FontWeight.w900, fontFamily: 'monospace')),
                      Text('  ${_origin!.city}',
                        style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 10)),
                    ],
                    if (_origin != null && _destination != null) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: textColor.withOpacity(0.3), size: 14),
                      const SizedBox(width: 8),
                    ],
                    if (_destination != null) ...[
                      Text(_destination!.code,
                        style: TextStyle(color: const Color(0xFFFFE066), fontSize: 16,
                          fontWeight: FontWeight.w900, fontFamily: 'monospace')),
                      Text('  ${_destination!.city}',
                        style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 10)),
                    ],
                    const Spacer(),
                    // Fit button
                    if (_routeDrawn)
                      GestureDetector(
                        onTap: _fitMap,
                        child: Icon(Icons.fit_screen, color: accent, size: 20),
                      ),
                    if (_routeDrawn) const SizedBox(width: 10),
                    // Replay
                    if (_completed)
                      GestureDetector(
                        onTap: _replayRoute,
                        child: const Icon(Icons.replay, color: Colors.green, size: 20),
                      ),
                  ],
                ),
              ),
            ),

          // ── LIVE FLIGHT HUD — shows while flying ─────────────────────────
          if (_isAnimating || _completed)
            Positioned(
              top: (_origin != null || _destination != null)
                ? MediaQuery.of(context).padding.top + 80
                : MediaQuery.of(context).padding.top + 12,
              left: 12, right: 12,
              child: AnimatedBuilder(
                animation: _hudPulseAnim,
                builder: (_, __) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: panelColor.withOpacity(0.88),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _completed
                        ? Colors.green.withOpacity(0.6)
                        : accent.withOpacity(_isAnimating ? _hudPulseAnim.value : 0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _completed
                          ? Colors.green.withOpacity(0.2)
                          : accent.withOpacity(0.15),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: _completed
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.flight_land, color: Colors.green, size: 18),
                          const SizedBox(width: 8),
                          Text('ARRIVED AT ${_destination?.code ?? ''}',
                            style: const TextStyle(color: Colors.green, fontSize: 13,
                              fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ],
                      )
                    : Row(
                        children: [
                          // KM counter
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('KM COVERED',
                                  style: TextStyle(color: accent.withOpacity(0.6),
                                    fontSize: 9, letterSpacing: 1.5)),
                                const SizedBox(height: 2),
                                Text(
                                  _kmCovered.round().toString().replaceAllMapped(
                                    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},'),
                                  style: TextStyle(color: accent, fontSize: 22,
                                    fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                                ),
                              ],
                            ),
                          ),
                          // Divider
                          Container(width: 1, height: 36,
                            color: accent.withOpacity(0.2), margin: const EdgeInsets.symmetric(horizontal: 12)),
                          // Flight time
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('FLIGHT TIME',
                                  style: TextStyle(color: const Color(0xFFFFE066).withOpacity(0.6),
                                    fontSize: 9, letterSpacing: 1.5)),
                                const SizedBox(height: 2),
                                Text(_elapsedTime,
                                  style: const TextStyle(color: Color(0xFFFFE066), fontSize: 22,
                                    fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                ),
              ),
            ),

          // ── PROGRESS BAR at very bottom of screen ───────────────────────
          if (_isAnimating)
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: ClipRRect(
                child: LinearProgressIndicator(
                  value: _flightProgress,
                  backgroundColor: accent.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                  minHeight: 4,
                ),
              ),
            ),

          // ── BOTTOM FAB — open panel ──────────────────────────────────────
          Positioned(
            bottom: 20,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Search / settings FAB
                FloatingActionButton(
                  heroTag: 'panel',
                  onPressed: _openPanel,
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                  child: const Icon(Icons.search),
                ),
              ],
            ),
          ),

          // ── DISTANCE + TIME small pill bottom left ───────────────────────
          if (_routeDrawn && _origin != null && _destination != null)
            Positioned(
              bottom: 20,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: panelColor.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${RouteUtils.distanceKm(_origin!, _destination!).round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} km total',
                      style: TextStyle(color: accent, fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.bold),
                    ),
                    Text(
                      RouteUtils.estimatedFlightTime(RouteUtils.distanceKm(_origin!, _destination!)),
                      style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),

        ],
      ),
    );
  }
}

class _LegRow extends StatelessWidget {
  final Color color;
  final String label;
  const _LegRow({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color.withOpacity(0.7), fontSize: 9)),
      ],
    );
  }
}
