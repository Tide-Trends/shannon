import SwiftUI

struct ShipDetailView: View {
    let ship: Ship
    let dataSource: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    navigationSection
                    specificationsSection
                    attributionSection
                }
                .padding()
            }
            .navigationTitle(ship.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .applyToolbarMinimizeBehavior()
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let photoURL = ship.photoURL {
                AsyncImage(url: photoURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    case .failure:
                        placeholderImage
                    default:
                        ProgressView()
                            .frame(height: 180)
                            .frame(maxWidth: .infinity)
                    }
                }
            }

            HStack {
                Label(ship.vesselType.replacingOccurrences(of: "_", with: " ").capitalized, systemImage: "ferry")
                Spacer()
                if let flag = ship.flag {
                    Text(flag)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                }
            }
            .font(.subheadline)

            if let freshness = ship.freshnessDescription {
                Label(freshness, systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var placeholderImage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(.quaternary)
                .frame(height: 120)
            Image(systemName: "ferry.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
        }
    }

    private var navigationSection: some View {
        DetailSection(title: "Navigation", icon: "location.north.line") {
            DetailRow(label: "Speed", value: ship.formattedSpeed)
            DetailRow(label: "Course", value: ship.formattedCourse)
            DetailRow(label: "Destination", value: ship.destination ?? "—")
            DetailRow(label: "Status", value: ship.navStatus ?? "—")
            DetailRow(label: "Distance", value: ship.formattedDistance)
            if let bearing = ship.bearingFromObserver {
                DetailRow(label: "Bearing", value: String(format: "%.0f°", bearing))
            }
        }
    }

    private var specificationsSection: some View {
        DetailSection(title: "Specifications", icon: "ruler") {
            if let imo = ship.imo {
                DetailRow(label: "IMO", value: imo)
            }
            DetailRow(label: "Draft", value: ship.formattedDraft)
            if let length = ship.lengthMeters {
                DetailRow(label: "Length", value: String(format: "%.0f m", length))
            }
            if let beam = ship.beamMeters {
                DetailRow(label: "Beam", value: String(format: "%.0f m", beam))
            }
            if let dwt = ship.dwt {
                DetailRow(label: "DWT", value: "\(dwt) t")
            }
            if let year = ship.buildYear {
                DetailRow(label: "Built", value: String(year))
            }
            DetailRow(
                label: "Position",
                value: String(format: "%.5f°, %.5f°", ship.latitude, ship.longitude)
            )
        }
    }

    private var attributionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Data Source")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            Text(dataSource)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("AIS destinations are self-reported and may be inaccurate.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.top, 8)
    }
}

private struct DetailSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)

            VStack(spacing: 0) {
                content
            }
            .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

/// Applies iOS 27 toolbar minimize behavior when available.
private extension View {
    @ViewBuilder
    func applyToolbarMinimizeBehavior() -> some View {
        if #available(iOS 27, *) {
            self.toolbarMinimizeBehavior(.onScrollDown)
        } else {
            self
        }
    }
}

#Preview {
    ShipDetailView(
        ship: Ship(
            id: "1234567",
            imo: "1234567",
            name: "EVER MAGUS",
            vesselType: "bulk_carrier",
            flag: "PA",
            latitude: 37.8,
            longitude: -122.4,
            speedKnots: 10.3,
            courseDegrees: 308,
            draftMeters: 13.6,
            destination: "US OAK",
            navStatus: "underway_engine",
            timestamp: Date(),
            dwt: 82000,
            lengthMeters: 366,
            beamMeters: 51,
            buildYear: 2020,
            photoURL: nil,
            dataSource: .axiom,
            bearingFromObserver: 45,
            distanceNauticalMiles: 2.3,
            headingOffset: 2,
            matchScore: 0.1
        ),
        dataSource: AppConfig.axiomAttribution
    )
}
