import Foundation
import CoreLocation

/// A vessel enriched with optional computed bearing and distance from the observer.
struct Ship: Identifiable, Hashable, Sendable {
    let id: String
    let imo: String?
    let name: String
    let vesselType: String
    let flag: String?
    let latitude: Double
    let longitude: Double
    let speedKnots: Double?
    let courseDegrees: Double?
    let draftMeters: Double?
    let destination: String?
    let navStatus: String?
    let timestamp: Date?
    let dwt: Int?
    let lengthMeters: Double?
    let beamMeters: Double?
    let buildYear: Int?
    let photoURL: URL?
    let dataSource: DataSource

    var bearingFromObserver: Double?
    var distanceNauticalMiles: Double?
    var headingOffset: Double?
    var matchScore: Double?

    enum DataSource: String, Sendable {
        case axiom
        case pocketWorld
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed.lowercased() == "unknown" {
            return imo.map { "IMO \($0)" } ?? "Unidentified Vessel"
        }
        return trimmed
    }

    var formattedSpeed: String {
        guard let speedKnots else { return "—" }
        return String(format: "%.1f kn", speedKnots)
    }

    var formattedCourse: String {
        guard let courseDegrees else { return "—" }
        return String(format: "%.0f°", courseDegrees)
    }

    var formattedDistance: String {
        guard let distanceNauticalMiles else { return "—" }
        if distanceNauticalMiles < 1 {
            return String(format: "%.0f m", distanceNauticalMiles * 1852)
        }
        return String(format: "%.1f nm", distanceNauticalMiles)
    }

    var formattedDraft: String {
        guard let draftMeters else { return "—" }
        return String(format: "%.1f m", draftMeters)
    }

    var freshnessDescription: String? {
        guard let timestamp else { return nil }
        let interval = Date().timeIntervalSince(timestamp)
        if interval < 60 {
            return "Updated just now"
        }
        if interval < 3600 {
            return "Updated \(Int(interval / 60)) min ago"
        }
        let hours = Int(interval / 3600)
        return "Updated \(hours)h ago — may be stale"
    }

    func matched(
        bearing: Double,
        distanceNM: Double,
        headingOffset: Double,
        score: Double
    ) -> Ship {
        var copy = self
        copy.bearingFromObserver = bearing
        copy.distanceNauticalMiles = distanceNM
        copy.headingOffset = headingOffset
        copy.matchScore = score
        return copy
    }
}
