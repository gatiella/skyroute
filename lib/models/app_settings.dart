import 'package:flutter/material.dart';

enum MapTheme {
  dark,
  light,
  ocean,
  satellite,
  military,
}

enum PlaneType {
  commercial,
  concorde,
  fighter,
  propeller,
  shuttle,
}

class AppSettings extends ChangeNotifier {
  MapTheme _mapTheme = MapTheme.dark;
  PlaneType _planeType = PlaneType.commercial;
  int _animationSeconds = 60;
  bool _soundEnabled = true;

  MapTheme get mapTheme => _mapTheme;
  PlaneType get planeType => _planeType;
  int get animationSeconds => _animationSeconds;
  bool get soundEnabled => _soundEnabled;

  void setMapTheme(MapTheme t) { _mapTheme = t; notifyListeners(); }
  void setPlaneType(PlaneType p) { _planeType = p; notifyListeners(); }
  void setAnimationSeconds(int s) { _animationSeconds = s; notifyListeners(); }
  void toggleSound() { _soundEnabled = !_soundEnabled; notifyListeners(); }

  // Tile URL + attribution for each theme
  String get tileUrl {
    switch (_mapTheme) {
      case MapTheme.dark:
        return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
      case MapTheme.light:
        return 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';
      case MapTheme.ocean:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/Ocean/World_Ocean_Base/MapServer/tile/{z}/{y}/{x}';
      case MapTheme.satellite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case MapTheme.military:
        return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
    }
  }

  Color get backgroundColor {
    switch (_mapTheme) {
      case MapTheme.dark: return const Color(0xFF05111F);
      case MapTheme.light: return const Color(0xFFE8F0F7);
      case MapTheme.ocean: return const Color(0xFF001B2E);
      case MapTheme.satellite: return const Color(0xFF111111);
      case MapTheme.military: return const Color(0xFF0A1A0A);
    }
  }

  Color get panelColor {
    switch (_mapTheme) {
      case MapTheme.dark: return const Color(0xFF0B1627);
      case MapTheme.light: return const Color(0xFFF5F8FB);
      case MapTheme.ocean: return const Color(0xFF001830);
      case MapTheme.satellite: return const Color(0xFF1A1A1A);
      case MapTheme.military: return const Color(0xFF0C1C0C);
    }
  }

  Color get textColor {
    switch (_mapTheme) {
      case MapTheme.light: return const Color(0xFF1A2D4A);
      default: return Colors.white;
    }
  }

  Color get accentColor {
    switch (_mapTheme) {
      case MapTheme.dark: return const Color(0xFF00D4FF);
      case MapTheme.light: return const Color(0xFF0066CC);
      case MapTheme.ocean: return const Color(0xFF00AAFF);
      case MapTheme.satellite: return const Color(0xFF00FF88);
      case MapTheme.military: return const Color(0xFF44FF44);
    }
  }

  Color get routeColor {
    switch (_mapTheme) {
      case MapTheme.dark: return const Color(0xFF00D4FF);
      case MapTheme.light: return const Color(0xFF0066CC);
      case MapTheme.ocean: return const Color(0xFF00AAFF);
      case MapTheme.satellite: return const Color(0xFF00FF88);
      case MapTheme.military: return const Color(0xFFFF6600);
    }
  }

  String get themeName {
    switch (_mapTheme) {
      case MapTheme.dark: return 'DARK';
      case MapTheme.light: return 'LIGHT';
      case MapTheme.ocean: return 'OCEAN';
      case MapTheme.satellite: return 'SATELLITE';
      case MapTheme.military: return 'MILITARY';
    }
  }

  String get planeName {
    switch (_planeType) {
      case PlaneType.commercial: return 'BOEING';
      case PlaneType.concorde: return 'CONCORDE';
      case PlaneType.fighter: return 'FIGHTER';
      case PlaneType.propeller: return 'PROPELLER';
      case PlaneType.shuttle: return 'SHUTTLE';
    }
  }
}
