import Foundation
import CoreLocation

/// Geographic calculations for maritime bearing and distance.
enum GeographicMath {
    private static let earthRadiusMeters: Double = 6_371_000
    private static let metersPerNauticalMile: Double = 1852

    /// Initial bearing from `from` to `to` in degrees (0–360, true north).
    static func bearing(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180

        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        let radians = atan2(y, x)
        let degrees = radians * 180 / .pi
        return normalizeDegrees(degrees)
    }

    /// Haversine distance in nautical miles.
    static func distanceNauticalMiles(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let meters = distanceMeters(from: from, to: to)
        return meters / metersPerNauticalMile
    }

    static func distanceMeters(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let dLat = (to.latitude - from.latitude) * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180

        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return earthRadiusMeters * c
    }

    /// Smallest signed angular difference between two headings (-180…180).
    static func angularDifference(from heading: Double, to bearing: Double) -> Double {
        var diff = bearing - heading
        while diff > 180 { diff -= 360 }
        while diff < -180 { diff += 360 }
        return diff
    }

    /// Normalize degrees to 0…360 range.
    static func normalizeDegrees(_ degrees: Double) -> Double {
        var value = degrees.truncatingRemainder(dividingBy: 360)
        if value < 0 { value += 360 }
        return value
    }

    /// Bounding box for a center coordinate and radius in nautical miles.
    static func boundingBox(
        center: CLLocationCoordinate2D,
        radiusNauticalMiles: Double
    ) -> (west: Double, south: Double, east: Double, north: Double) {
        let radiusMeters = radiusNauticalMiles * metersPerNauticalMile
        let latDelta = (radiusMeters / earthRadiusMeters) * (180 / .pi)
        let lonDelta = latDelta / max(cos(center.latitude * .pi / 180), 0.01)

        return (
            west: center.longitude - lonDelta,
            south: center.latitude - latDelta,
            east: center.longitude + lonDelta,
            north: center.latitude + latDelta
        )
    }

    /// Horizontal screen position (0…1) for a heading offset within field of view.
    static func screenX(
        headingOffset: Double,
        fieldOfViewDegrees: Double
    ) -> Double {
        let halfFOV = fieldOfViewDegrees / 2
        let clamped = max(-halfFOV, min(halfFOV, headingOffset))
        return 0.5 + (clamped / fieldOfViewDegrees)
    }
}
