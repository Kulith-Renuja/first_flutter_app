# Indoor Navigation App for Visually Impaired Users

## Phase 1 - Complete ✅

A Flutter-based indoor navigation system designed specifically for blind users. Uses sensor-based navigation (pedometer + compass) and comprehensive voice feedback instead of GPS.

---

## Features

### ✅ Core Navigation
- **Graph-based map system** with nodes (locations) and edges (paths)
- **A* pathfinding algorithm** for shortest route calculation
- **Hardcoded Science Building map** with 4 locations

### ✅ Sensor Integration
- **Pedometer**: Step counting for distance tracking
- **Compass**: Direction tracking and heading correction
- **Vibration**: Haptic feedback for off-course alerts and waypoint arrivals

### ✅ Accessibility-First UI
- **Large buttons**: 30-50% screen height for easy tapping
- **High contrast colors**: Vibrant backgrounds with white text
- **Bold text**: 36-48pt font sizes throughout
- **Voice announcements**: Every interaction speaks via TTS

### ✅ Real-Time Guidance
- Direction correction when >30° off-course
- Step-by-step navigation with voice instructions
- Waypoint announcements
- Final destination arrival notification

---

## Getting Started

### Prerequisites
- Flutter SDK (latest stable)
- Android device with API 29+ (Android 10+)
- Physical device required (sensors don't work well in emulator)

### Installation

```bash
# Clone or navigate to project
cd "e:\University\18 Research project\project and models\flutter-app-antigravity"

# Install dependencies
flutter pub get

# Run on connected device
flutter run
```

### First Launch
Grant **Activity Recognition** permission when prompted (required for pedometer).

---

## Usage Flow

1. **Home Screen** → Tap "SELECT BUILDING"
2. **Building List** → Tap "Science Building"
3. **Floor List** → Tap "Ground Floor"
4. **Start Location** → Select where you are (e.g., "Entrance")
5. **Destination** → Select where you want to go (e.g., "Room 101")
6. **Navigation** → Follow voice instructions and watch step counter

### During Navigation
- **Walk normally** - Pedometer counts your steps
- **Follow heading** - Compass guides your direction
- **Listen for voice** - Instructions announce waypoints and turns
- **Feel vibration** - Alerts when off-course or at waypoints
- **Tap END NAVIGATION** - Stop at any time

---

## Project Structure

```
lib/
├── models/
│   ├── node.dart           # Location model
│   └── edge.dart           # Path model
├── services/
│   ├── graph_map.dart      # Map data + A* pathfinding
│   ├── tts_service.dart    # Text-to-speech
│   └── navigation_service.dart  # Sensor integration
├── screens/
│   ├── home_screen.dart
│   ├── building_list_screen.dart
│   ├── floor_list_screen.dart
│   ├── start_node_selection_screen.dart
│   ├── destination_selection_screen.dart
│   └── navigation_screen.dart
└── main.dart
```

---

## Hardcoded Map (Science Building, Ground Floor)

```
Entrance (20 steps, 90°) → Reception
                            ↓
                    (15 steps, 0°)
                            ↓
                         Corridor
                            ↓
                    (30 steps, 270°)
                            ↓
                        Room 101
```

**Example Route**: Entrance → Room 101 = 65 steps total (3 segments)

---

## Dependencies

- `flutter_tts: ^3.8.3` - Text-to-speech
- `pedometer: ^4.0.2` - Step counting
- `flutter_compass: ^0.8.0` - Magnetometer
- `vibration: ^1.8.4` - Haptic feedback
- `provider: ^6.1.1` - State management
- `permission_handler: ^11.0.1` - Runtime permissions

---

## Testing

### Test all paths:
- Entrance → Reception (20 steps)
- Entrance → Room 101 (65 steps via Reception + Corridor)
- Reception → Room 101 (45 steps via Corridor)
- Corridor → Reception (15 steps)

### Test sensors:
- Walk to trigger pedometer
- Rotate device to test compass
- Verify vibration on direction changes

---

## Known Limitations (Phase 1)

- Only one building (Science Building)
- Only one floor (Ground Floor)
- Only 4 hardcoded locations
- No Firebase/database integration
- No camera/OCR features
- No obstacle detection

---

## Future Phases

**Phase 2**: Firebase integration for user-created maps  
**Phase 3**: OCR for door number detection  
**Phase 4**: Object detection for obstacles  
**Phase 5**: Multi-building support with map editor

---

## License

Educational project for indoor navigation accessibility.

---

## Support

For issues or questions, refer to the [walkthrough.md](C:\Users\dell\.gemini\antigravity\brain\9a7f0a23-7793-41ad-b1d3-3ea774e56f1d\walkthrough.md) for detailed implementation docs.
