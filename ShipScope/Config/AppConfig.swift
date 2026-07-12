import Foundation

/// Application-wide constants for AIS providers and viewport matching.
enum AppConfig {
    static let appName = "ShipScope"

    /// Axiom Overwatch — free, no-auth global AIS positions (CC-BY 4.0).
    static let axiomPositionsURL = URL(string: "https://axiomoverwatch.io/api/v1/positions/latest")!

    /// PocketWorld — free fallback ship list.
    static let pocketWorldShipsURL = URL(string: "https://pocketworld.org/api/ships")!

    /// How far from the user to search for vessels (nautical miles).
    static let searchRadiusNauticalMiles: Double = 25

    /// Half-angle of the camera targeting cone in degrees.
    static let fieldOfViewHalfAngle: Double = 12

    /// Minimum refresh interval aligned with Axiom CDN cache (5 minutes).
    static let aisRefreshInterval: TimeInterval = 300

    /// Maximum distance to consider a ship "in view" (nautical miles).
    static let maxVisibleDistanceNauticalMiles: Double = 20

    static let axiomAttribution = "Data © Axiom Overwatch (CC-BY 4.0)"
    static let pocketWorldAttribution = "Data © PocketWorld"
}
