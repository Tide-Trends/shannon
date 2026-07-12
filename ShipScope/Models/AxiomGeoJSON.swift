import Foundation

/// GeoJSON response from Axiom Overwatch `/api/v1/positions/latest`.
struct AxiomGeoJSON: Decodable, Sendable {
    let type: String
    let features: [Feature]
    let meta: Meta?

    struct Feature: Decodable, Sendable {
        let type: String
        let geometry: Geometry
        let properties: Properties
    }

    struct Geometry: Decodable, Sendable {
        let type: String
        let coordinates: [Double]
    }

    struct Properties: Decodable, Sendable {
        let imo: String?
        let name: String?
        let vesselType: String?
        let flag: String?
        let speed: Double?
        let course: Double?
        let draft: Double?
        let destination: String?
        let navStatus: String?
        let timestamp: String?
        let dwt: Int?
        let length: Double?
        let beam: Double?
        let buildYear: Int?
        let photoUrl: String?

        enum CodingKeys: String, CodingKey {
            case imo, name, flag, speed, course, draft, destination, dwt, length, beam, timestamp
            case vesselType = "vessel_type"
            case navStatus = "nav_status"
            case buildYear = "build_year"
            case photoUrl = "photo_url"
        }
    }

    struct Meta: Decodable, Sendable {
        let totalVesselCount: Int?
        let viewportVesselCount: Int?
        let updatedAt: String?

        enum CodingKeys: String, CodingKey {
            case totalVesselCount = "total_vessel_count"
            case viewportVesselCount = "viewport_vessel_count"
            case updatedAt = "updated_at"
        }
    }
}

/// PocketWorld `/api/ships` response.
struct PocketWorldResponse: Decodable, Sendable {
    let ships: [PocketWorldShip]
}

struct PocketWorldShip: Decodable, Sendable {
    let mmsi: Int
    let name: String?
    let lat: Double
    let lng: Double
    let cog: Double?
    let sog: Double?
    let navStatus: Int?
    let typeName: String?
    let destination: String?
    let draught: Double?
    let length: Double?
    let width: Double?
    let imo: Int?
    let country: String?
    let callsign: String?
    let eta: String?

    enum CodingKeys: String, CodingKey {
        case mmsi, name, lat, lng, cog, sog, destination, draught, length, width, imo, country, callsign, eta
        case navStatus = "nav_status"
        case typeName = "type_name"
    }
}

enum ShipDataError: LocalizedError, Sendable {
    case invalidResponse
    case rateLimited(retryAfter: TimeInterval?)
    case network(underlying: String)
    case decoding(underlying: String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Received an unexpected response from the ship data service."
        case .rateLimited(let retryAfter):
            if let retryAfter {
                return "Rate limit exceeded. Try again in \(Int(retryAfter)) seconds."
            }
            return "Rate limit exceeded. Please wait a few minutes."
        case .network(let underlying):
            return "Network error: \(underlying)"
        case .decoding(let underlying):
            return "Could not parse ship data: \(underlying)"
        }
    }
}
