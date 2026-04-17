import SwiftUI
import Photos

struct ContentView: View {
    @Environment(SorterViewModel.self) private var viewModel

    var body: some View {
        Group {
            switch viewModel.authorizationStatus {
            case .notDetermined:
                PermissionView()
            case .authorized, .limited:
                if viewModel.assets.isEmpty && viewModel.currentIndex == 0 {
                    loadingOrEmptyView
                } else if viewModel.isComplete {
                    CompletionView()
                } else {
                    SorterView()
                }
            case .denied, .restricted:
                deniedView
            @unknown default:
                PermissionView()
            }
        }
        .onAppear {
            if viewModel.authorizationStatus == .authorized || viewModel.authorizationStatus == .limited {
                viewModel.loadLibrary()
            }
        }
    }

    private var loadingOrEmptyView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("Loading your library…")
                .foregroundStyle(.secondary)
        }
    }

    private var deniedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.slash")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Photo Access Required")
                .font(.title2.bold())
            Text("PhotoSorter needs access to your photos. Please enable it in Settings.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
