import Foundation
import CoreLocation

/// Matches vessels in AIS data to the user's camera heading and position.
enum BearingMatcher {
    /// Returns ships aligned with the device heading, sorted by match quality.
    static func matchedShips(
        ships: [Ship],
        observer: CLLocationCoordinate2D,
        deviceHeading: Double,
        fieldOfViewHalfAngle: Double = AppConfig.fieldOfViewHalfAngle,
        maxDistanceNM: Double = AppConfig.maxVisibleDistanceNauticalMiles
    ) -> [Ship] {
        ships.compactMap { ship in
            let distanceNM = GeographicMath.distanceNauticalMiles(from: observer, to: ship.coordinate)
            guard distanceNM <= maxDistanceNM else { return nil }

            let bearing = GeographicMath.bearing(from: observer, to: ship.coordinate)
            let offset = GeographicMath.angularDifference(from: deviceHeading, to: bearing)
            let absOffset = abs(offset)
            guard absOffset <= fieldOfViewHalfAngle else { return nil }

            // Score: prefer centered, closer vessels.
            let angularPenalty = absOffset / fieldOfViewHalfAngle
            let distancePenalty = min(distanceNM / maxDistanceNM, 1.0)
            let score = angularPenalty * 0.6 + distancePenalty * 0.4

            return ship.matched(
                bearing: bearing,
                distanceNM: distanceNM,
                headingOffset: offset,
                score: score
            )
        }
        .sorted { ($0.matchScore ?? 1) < ($1.matchScore ?? 1) }
    }
}
