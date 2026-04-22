# SkyRoute v2 — Flutter Flight Explorer

Full-featured flight route visualizer with animated planes, contrails, live counters, sounds, and theme customisation.

---

## Quick Start (Linux / Chrome)

```bash
# 1. Install Flutter SDK (skip if already installed)
git clone https://github.com/flutter/flutter.git -b stable ~/flutter
export PATH="$PATH:$HOME/flutter/bin"

# 2. Enable web + Linux desktop
flutter config --enable-web
flutter config --enable-linux-desktop

# 3. Get dependencies
cd skyroute_v2
flutter pub get

# 4a. Run in Chrome (best for screen recording)
flutter run -d chrome

# 4b. Or run as Linux desktop app
flutter run -d linux
```

---

## Features v2

### ✈ 5 Plane Types (custom drawn, no emoji)
- **Boeing** — classic wide-body commercial jet with engine pods
- **Concorde** — slim supersonic delta wing
- **Fighter** — swept delta with twin tails + afterburner glow + canards
- **Propeller** — wide-wing with spinning prop + hub
- **Space Shuttle** — delta wing orbiter with engine glow

### 🗺 5 Map Themes (live switchable)
- **Dark** — CartoDB dark (default)
- **Light** — CartoDB light
- **Ocean** — ArcGIS Ocean Base
- **Satellite** — ArcGIS World Imagery
- **Military** — Dark with green accents

### 💨 Contrail System
- Real white fading trail behind plane
- Gradient: transparent → semi-transparent → solid white
- Trail is ~30 points (10% of route), disappears from back as plane moves

### 📊 Live Counters While Flying
- **KM covered** — counts up in real time
- **Flight time** — compressed/timelapse clock (e.g. 14h real shown in 1 min)
- **Progress bar** — visual indicator

### 🔊 Procedural Audio (no asset files needed)
- Takeoff whoosh at start
- Jet engine hum loop during flight
- Landing screech + thud on arrival
- Route draw swoosh

### 🌍 400+ Airports
- Color coded by continent
- Click any dot on map to select origin/destination
- Or search by name, city, IATA code, country

### 🏙 City Labels
- 2 major cities per country
- Always visible with shadow for legibility

### 🎬 YouTube Recording Tips
- Run in Chrome → use OBS or built-in Linux screen recorder
- Set flight duration: 30s / 1m / 90s / 2m / 3m
- Use `<` to collapse panel for clean map-only view
- Fit map button (top right) after plotting route
- Replay button appears after landing

---

## Folder Structure
```
lib/
  main.dart
  models/
    airport.dart          Airport + CityLabel models
    app_settings.dart     Theme, plane, speed, sound state (Provider)
  data/
    airports.dart         400+ airports worldwide
    cities.dart           200+ city labels (2 per country)
  utils/
    route_utils.dart      Great circle math, distance, bearing
    sound_engine.dart     Procedural WAV audio generator
  screens/
    map_screen.dart       Main UI
  widgets/
    airport_search_field.dart
    route_info_card.dart      (with live km + time counters)
    flight_animation_layer.dart  (plane + contrail)
    plane_painter.dart        (5 custom Canvas plane types)
    settings_panel.dart       (theme + plane + speed + sound)
```# skyroute
