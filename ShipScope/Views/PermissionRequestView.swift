import SwiftUI

struct PermissionRequestView: View {
    let viewModel: SpotterViewModel

    var body: some View {
        VStack(spacing: 32) {
            Image(systemName: "ferry.fill")
                .font(.system(size: 72))
                .foregroundStyle(.blue)
                .symbolRenderingMode(.hierarchical)

            VStack(spacing: 12) {
                Text("Point at Ships, Know What They Are")
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text("ShipScope uses your compass, location, and camera to match vessels in your view with live AIS maritime data.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 16) {
                PermissionRow(
                    icon: "location.fill",
                    title: "Location",
                    subtitle: "Find ships near you and calculate bearings",
                    isGranted: viewModel.locationService.isAuthorized
                )
                PermissionRow(
                    icon: "safari.fill",
                    title: "Compass",
                    subtitle: "Know which direction you're facing",
                    isGranted: viewModel.locationService.heading != nil
                        || viewModel.locationService.isAuthorized
                )
                PermissionRow(
                    icon: "camera.fill",
                    title: "Camera",
                    subtitle: "Live viewfinder to aim at vessels",
                    isGranted: viewModel.cameraService.permissionGranted
                )
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

            Button {
                Task {
                    await viewModel.requestPermissions()
                }
            } label: {
                Text("Enable Ship Spotting")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(24)
    }
}

private struct PermissionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let isGranted: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: isGranted ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isGranted ? .green : .secondary)
        }
    }
}

#Preview {
    PermissionRequestView(viewModel: SpotterViewModel())
}
