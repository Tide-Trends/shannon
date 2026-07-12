# ShipScope

Point your iPhone camera at a ship and identify it using live AIS (Automatic Identification System) data.

ShipScope combines your device's **compass**, **GPS location**, and **camera** to determine which vessel you're looking at, then surfaces publicly available maritime data: name, type, flag, speed, course, destination, dimensions, and more.

Built as a native **SwiftUI** app targeting **iOS 27** with backward compatibility to iOS 17.

## How It Works

1. **Location** — Your GPS coordinates establish where you're standing.
2. **Compass** — Device heading tells the app which direction you're facing.
3. **Camera** — Live preview helps you aim at a vessel on the water.
4. **AIS matching** — Ships in your viewport are fetched from public AIS feeds. Each ship's bearing from your position is compared to your compass heading. Vessels aligned with your view appear as overlays.
5. **Details** — Tap a match to see speed, destination, draft, dimensions, navigation status, and data freshness.

## Requirements

- Xcode 27 (or Xcode 16+ with iOS 27 SDK for full feature set)
- iPhone with compass, GPS, and rear camera
- iOS 17.0 minimum (iOS 27 recommended)
- Network connection for AIS data

## Data Sources

ShipScope uses free, publicly available AIS APIs — no API key required for the default provider:

| Provider | Endpoint | License |
|----------|----------|---------|
| [Axiom Overwatch](https://axiomoverwatch.io) | Global vessel positions (GeoJSON) | CC-BY 4.0 |
| [PocketWorld](https://pocketworld.org/api) | Worldwide ship list (fallback) | Public, no key |

Data is refreshed every 5 minutes per provider cache policies. AIS positions can be stale when vessels are out of terrestrial receiver range.

## Getting Started

```bash
open ShipScope.xcodeproj
```

1. Select the **ShipScope** scheme and your iPhone (simulator has limited compass/camera support — use a real device).
2. Build and run (⌘R).
3. Grant **Location**, **Camera**, and **Motion** (compass) permissions when prompted.
4. Point your phone at a ship on the water. Matching vessels appear as overlays; tap for details.

## Project Structure

```
ShipScope/
├── ShipScopeApp.swift          # App entry point
├── ContentView.swift           # Root navigation
├── Models/                     # Ship & API response types
├── Services/                   # Location, compass, camera, AIS client
├── Utilities/                  # Bearing math & ship matching
├── ViewModels/                 # @Observable spotter state
└── Views/                      # Camera overlay, detail sheets, permissions
```

## Permissions

| Permission | Usage |
|------------|-------|
| Location (When In Use) | Determine your position for bearing calculations |
| Camera | Live viewfinder to aim at vessels |
| Motion / Compass | Device heading for directional matching |

## iOS 27 Features

- `@Observable` view models with lazy `@State` initialization
- `toolbarMinimizeBehavior` on scrollable detail views
- `alert(error:)` for structured error presentation
- `AsyncImage` HTTP caching for vessel photos when available

## Limitations

- **Line of sight only** — The app matches bearing and distance, not visual recognition. Multiple ships in the same direction may appear; the closest aligned match is ranked first.
- **Terrestrial AIS** — Positions depend on shore-based receivers. Open-ocean vessels may have stale or missing data.
- **Destination field** — AIS-declared destinations are often inaccurate; treat as indicative only.
- **Simulator** — Compass and camera are not fully functional in Simulator; test on device.

## Attribution

Vessel position data courtesy of [Axiom Overwatch](https://axiomoverwatch.io) (CC-BY 4.0) and [PocketWorld](https://pocketworld.org).

## License

MIT
