import SwiftUI

@main
struct PhotoSorterApp: App {
    @State private var viewModel = SorterViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
        }
    }
}
