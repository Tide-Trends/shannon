import SwiftUI

struct SettingsView: View {
    let viewModel: SpotterViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Spotter") {
                    LabeledContent("Search Radius", value: "\(Int(AppConfig.searchRadiusNauticalMiles)) nm")
                    LabeledContent("Field of View", value: "\(Int(AppConfig.fieldOfViewHalfAngle * 2))°")
                    LabeledContent("Refresh Interval", value: "5 min")
                }

                Section("Status") {
                    LabeledContent("Heading", value: viewModel.headingDisplay)
                    LabeledContent("Nearby Vessels", value: "\(viewModel.nearbyShipCount)")
                    LabeledContent("Matched", value: "\(viewModel.matchedShips.count)")
                    if let lastUpdated = viewModel.lastUpdated {
                        LabeledContent("Last Updated") {
                            Text(lastUpdated, style: .relative)
                        }
                    }
                }

                Section("Data") {
                    Text(viewModel.dataSourceLabel)
                        .font(.caption)
                    Button("Refresh Now") {
                        Task { await viewModel.refreshShips(force: true) }
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0.0")
                    LabeledContent("Minimum iOS", value: "17.0")
                    LabeledContent("Optimized for", value: "iOS 27")
                    Link("Axiom Overwatch API", destination: URL(string: "https://axiomoverwatch.io")!)
                    Link("PocketWorld API", destination: URL(string: "https://pocketworld.org/api")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView(viewModel: SpotterViewModel())
}
