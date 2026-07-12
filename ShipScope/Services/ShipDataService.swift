import CoreLocation
import Foundation

/// Fetches vessel positions from public AIS APIs.
actor ShipDataService {
    private var cachedShips: [Ship] = []
    private var lastFetchDate: Date?
    private var lastFetchCenter: CLLocationCoordinate2D?
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    /// Fetch ships near the given coordinate, using cache when fresh.
    func shipsNear(
        coordinate: CLLocationCoordinate2D,
        forceRefresh: Bool = false
    ) async throws -> [Ship] {
        if !forceRefresh, let lastFetchDate, let lastFetchCenter,
           Date().timeIntervalSince(lastFetchDate) < AppConfig.aisRefreshInterval,
           GeographicMath.distanceNauticalMiles(from: lastFetchCenter, to: coordinate) < 2 {
            return cachedShips
        }

        do {
            let ships = try await fetchFromAxiom(near: coordinate)
            cachedShips = ships
            lastFetchDate = Date()
            lastFetchCenter = coordinate
            return ships
        } catch ShipDataError.rateLimited {
            throw ShipDataError.rateLimited(retryAfter: 60)
        } catch {
            let fallback = try await fetchFromPocketWorld(near: coordinate)
            cachedShips = fallback
            lastFetchDate = Date()
            lastFetchCenter = coordinate
            return fallback
        }
    }

    private func fetchFromAxiom(near coordinate: CLLocationCoordinate2D) async throws -> [Ship] {
        let bbox = GeographicMath.boundingBox(
            center: coordinate,
            radiusNauticalMiles: AppConfig.searchRadiusNauticalMiles
        )

        var components = URLComponents(url: AppConfig.axiomPositionsURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "west", value: String(bbox.west)),
            URLQueryItem(name: "south", value: String(bbox.south)),
            URLQueryItem(name: "east", value: String(bbox.east)),
            URLQueryItem(name: "north", value: String(bbox.north)),
        ]

        guard let url = components.url else {
            throw ShipDataError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 30

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw ShipDataError.invalidResponse
        }

        if http.statusCode == 429 {
            let retryAfter = http.value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init)
            throw ShipDataError.rateLimited(retryAfter: retryAfter)
        }

        guard (200...299).contains(http.statusCode) else {
            throw ShipDataError.network(underlying: "HTTP \(http.statusCode)")
        }

        do {
            let geoJSON = try decoder.decode(AxiomGeoJSON.self, from: data)
            return geoJSON.features.compactMap { mapAxiomFeature($0) }
        } catch {
            throw ShipDataError.decoding(underlying: error.localizedDescription)
        }
    }

    private func fetchFromPocketWorld(near coordinate: CLLocationCoordinate2D) async throws -> [Ship] {
        var request = URLRequest(url: AppConfig.pocketWorldShipsURL)
        request.timeoutInterval = 45

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw ShipDataError.invalidResponse
        }

        do {
            let payload = try decoder.decode(PocketWorldResponse.self, from: data)
            let maxDistance = AppConfig.searchRadiusNauticalMiles
            return payload.ships.compactMap { raw in
                let shipCoord = CLLocationCoordinate2D(latitude: raw.lat, longitude: raw.lng)
                let distance = GeographicMath.distanceNauticalMiles(from: coordinate, to: shipCoord)
                guard distance <= maxDistance else { return nil }
                return mapPocketWorldShip(raw)
            }
        } catch {
            throw ShipDataError.decoding(underlying: error.localizedDescription)
        }
    }

    private func mapAxiomFeature(_ feature: AxiomGeoJSON.Feature) -> Ship? {
        guard feature.geometry.coordinates.count >= 2 else { return nil }

        let lon = feature.geometry.coordinates[0]
        let lat = feature.geometry.coordinates[1]
        let props = feature.properties

        let id = props.imo ?? "\(lat)-\(lon)"
        let timestamp = props.timestamp.flatMap { AISDateParser.parse($0) }
        let photoURL = props.photoUrl.flatMap { URL(string: $0) }

        return Ship(
            id: id,
            imo: props.imo,
            name: props.name ?? "Unknown",
            vesselType: props.vesselType ?? "unknown",
            flag: props.flag,
            latitude: lat,
            longitude: lon,
            speedKnots: props.speed,
            courseDegrees: props.course,
            draftMeters: props.draft,
            destination: props.destination,
            navStatus: props.navStatus,
            timestamp: timestamp,
            dwt: props.dwt,
            lengthMeters: props.length,
            beamMeters: props.beam,
            buildYear: props.buildYear,
            photoURL: photoURL,
            dataSource: .axiom
        )
    }

    private func mapPocketWorldShip(_ raw: PocketWorldShip) -> Ship {
        Ship(
            id: String(raw.mmsi),
            imo: raw.imo.map(String.init),
            name: raw.name ?? "Unknown",
            vesselType: raw.typeName ?? "unknown",
            flag: raw.country,
            latitude: raw.lat,
            longitude: raw.lng,
            speedKnots: raw.sog,
            courseDegrees: raw.cog,
            draftMeters: raw.draught,
            destination: raw.destination,
            navStatus: raw.navStatus.map { "status \($0)" },
            timestamp: nil,
            dwt: nil,
            lengthMeters: raw.length,
            beamMeters: raw.width,
            buildYear: nil,
            photoURL: nil,
            dataSource: .pocketWorld
        )
    }
}
