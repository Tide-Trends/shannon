import SwiftUI

struct CameraSpotterView: View {
    @Bindable var viewModel: SpotterViewModel
    @State private var showSettings = false

    private let fieldOfViewDegrees = AppConfig.fieldOfViewHalfAngle * 2

    var body: some View {
        ZStack {
            CameraPreviewView(session: viewModel.cameraService.session)
                .ignoresSafeArea()

            // Viewfinder reticle
            ViewfinderOverlay(fieldOfViewDegrees: fieldOfViewDegrees)

            // Ship markers
            ShipOverlayView(
                ships: viewModel.matchedShips,
                fieldOfViewDegrees: fieldOfViewDegrees,
                onSelect: { viewModel.selectShip($0) }
            )

            // HUD
            VStack {
                HUDHeaderView(viewModel: viewModel, showSettings: $showSettings)
                Spacer()
                HUDBottomBar(viewModel: viewModel)
            }
        }
        .sheet(item: $viewModel.selectedShip) { ship in
            ShipDetailView(ship: ship, dataSource: viewModel.dataSourceLabel)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(viewModel: viewModel)
        }
        .alert(
            "Ship Data Error",
            isPresented: Binding(
                get: { viewModel.activeError != nil },
                set: { if !$0 { viewModel.clearError() } }
            ),
            presenting: viewModel.activeError
        ) { _ in
            Button("Retry") {
                Task { await viewModel.refreshShips(force: true) }
            }
            Button("Dismiss", role: .cancel) {
                viewModel.clearError()
            }
        } message: { error in
            Text(error.localizedDescription)
        }
    }
}

private struct HUDHeaderView: View {
    let viewModel: SpotterViewModel
    @Binding var showSettings: Bool

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Label(viewModel.headingDisplay, systemImage: "safari")
                    .font(.caption.bold())
                Text(viewModel.locationDisplay)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                if viewModel.isLoadingShips {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Text("\(viewModel.matchedShips.count) in view")
                        .font(.caption.bold())
                    Text("\(viewModel.nearbyShipCount) nearby")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(10)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
        }
        .padding()
        .foregroundStyle(.white)
    }
}

private struct HUDBottomBar: View {
    let viewModel: SpotterViewModel

    var body: some View {
        VStack(spacing: 8) {
            if viewModel.matchedShips.isEmpty {
                Text("Point your camera at a ship on the water")
                    .font(.subheadline)
            } else if let best = viewModel.matchedShips.first {
                Button {
                    viewModel.selectShip(best)
                } label: {
                    HStack {
                        Image(systemName: "ferry.fill")
                        VStack(alignment: .leading) {
                            Text(best.displayName)
                                .font(.headline)
                            Text("\(best.formattedDistance) · \(best.formattedSpeed)")
                                .font(.caption)
                        }
                        Spacer()
                        Image(systemName: "chevron.up")
                    }
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }

            Text(viewModel.dataSourceLabel)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .foregroundStyle(.white)
    }
}

private struct ViewfinderOverlay: View {
    let fieldOfViewDegrees: Double

    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let coneWidth = geometry.size.width * 0.7

            ZStack {
                // Center crosshair
                Path { path in
                    path.move(to: CGPoint(x: center.x - 20, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + 20, y: center.y))
                    path.move(to: CGPoint(x: center.x, y: center.y - 20))
                    path.addLine(to: CGPoint(x: center.x, y: center.y + 20))
                }
                .stroke(.white.opacity(0.8), lineWidth: 1.5)

                // FOV cone edges
                Path { path in
                    path.move(to: center)
                    path.addLine(to: CGPoint(x: center.x - coneWidth / 2, y: center.y - 80))
                    path.move(to: center)
                    path.addLine(to: CGPoint(x: center.x + coneWidth / 2, y: center.y - 80))
                }
                .stroke(.white.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))

                Text("\(Int(fieldOfViewDegrees))° FOV")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
                    .position(x: center.x, y: center.y - 90)
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    CameraSpotterView(viewModel: SpotterViewModel())
}
