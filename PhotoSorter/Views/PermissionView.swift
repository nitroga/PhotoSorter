import SwiftUI

struct PermissionView: View {
    @Environment(SorterViewModel.self) private var viewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 80))
                .foregroundStyle(.blue)

            VStack(spacing: 12) {
                Text("Welcome to PhotoSorter")
                    .font(.title.bold())
                Text("Quickly decide which photos to keep or delete — one photo at a time, all on your device.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }

            VStack(spacing: 8) {
                featureRow(icon: "hand.tap", text: "Swipe right to keep, left to delete")
                featureRow(icon: "icloud.and.arrow.down", text: "iCloud photos fetched on demand")
                featureRow(icon: "lock.shield", text: "Everything stays on your device")
            }
            .padding(.horizontal)

            Spacer()

            Button {
                viewModel.requestAuthorization()
            } label: {
                Text("Allow Access to Photos")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 28)
            Text(text)
                .foregroundStyle(.secondary)
            Spacer()
        }
    }
}
