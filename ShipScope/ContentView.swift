import SwiftUI

struct ContentView: View {
    @State private var viewModel = SpotterViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.canSpot {
                    CameraSpotterView(viewModel: viewModel)
                } else {
                    PermissionRequestView(viewModel: viewModel)
                }
            }
            .navigationTitle(AppConfig.appName)
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            viewModel.start()
        }
        .onDisappear {
            viewModel.stop()
        }
    }
}

#Preview {
    ContentView()
}
