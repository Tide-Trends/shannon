import CoreLocation
import Foundation
import Observation

/// Coordinates location, compass, camera, and AIS data for the spotter experience.
@Observable
@MainActor
final class SpotterViewModel {
    private(set) var matchedShips: [Ship] = []
    private(set) var nearbyShipCount = 0
    private(set) var isLoadingShips = false
    private(set) var lastUpdated: Date?
    private(set) var dataSourceLabel = AppConfig.axiomAttribution
    private(set) var activeError: Error?

    var selectedShip: Ship?

    let locationService = LocationHeadingService()
    let cameraService = CameraService()

    private let shipDataService = ShipDataService()
    private var refreshTask: Task<Void, Never>?
    private var matchTask: Task<Void, Never>?

    var headingDisplay: String {
        guard let heading = locationService.trueHeadingDegrees else {
            return "—°"
        }
        return String(format: "%.0f°", heading)
    }

    var locationDisplay: String {
        guard let coordinate = locationService.coordinate else {
            return "Acquiring GPS…"
        }
        return String(format: "%.4f°, %.4f°", coordinate.latitude, coordinate.longitude)
    }

    var canSpot: Bool {
        locationService.isAuthorized
            && locationService.coordinate != nil
            && locationService.trueHeadingDegrees != nil
            && cameraService.permissionGranted
    }

    func start() {
        locationService.start()
        cameraService.start()
        scheduleRefresh()
        scheduleMatching()
    }

    func stop() {
        refreshTask?.cancel()
        matchTask?.cancel()
        locationService.stop()
        cameraService.stop()
    }

    func requestPermissions() async {
        locationService.requestAuthorization()
        await cameraService.requestPermission()
    }

    func refreshShips(force: Bool = false) async {
        guard let coordinate = locationService.coordinate else { return }

        isLoadingShips = true
        activeError = nil

        do {
            let ships = try await shipDataService.shipsNear(coordinate: coordinate, forceRefresh: force)
            nearbyShipCount = ships.count
            lastUpdated = Date()
            if let first = ships.first {
                dataSourceLabel = first.dataSource == .axiom
                    ? AppConfig.axiomAttribution
                    : AppConfig.pocketWorldAttribution
            }
            updateMatches(from: ships)
        } catch {
            activeError = error
        }

        isLoadingShips = false
    }

    func selectShip(_ ship: Ship?) {
        selectedShip = ship
    }

    func clearError() {
        activeError = nil
    }

    private func scheduleRefresh() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refreshShips()
                try? await Task.sleep(for: .seconds(AppConfig.aisRefreshInterval))
            }
        }
    }

    private func scheduleMatching() {
        matchTask?.cancel()
        matchTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.recomputeMatches()
                try? await Task.sleep(for: .milliseconds(500))
            }
        }
    }

    private func recomputeMatches() async {
        guard let coordinate = locationService.coordinate,
              let heading = locationService.trueHeadingDegrees else {
            matchedShips = []
            return
        }

        do {
            let ships = try await shipDataService.shipsNear(coordinate: coordinate)
            nearbyShipCount = ships.count
            updateMatches(from: ships, observer: coordinate, heading: heading)
        } catch {
            // Keep showing last matches; surface error only on explicit refresh.
        }
    }

    private func updateMatches(
        from ships: [Ship],
        observer: CLLocationCoordinate2D? = nil,
        heading: Double? = nil
    ) {
        let coord = observer ?? locationService.coordinate
        let hdg = heading ?? locationService.trueHeadingDegrees

        guard let coord, let hdg else {
            matchedShips = []
            return
        }

        matchedShips = BearingMatcher.matchedShips(
            ships: ships,
            observer: coord,
            deviceHeading: hdg
        )
    }
}
