import SwiftUI

struct CompletionView: View {
    @Environment(SorterViewModel.self) private var viewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            VStack(spacing: 12) {
                Text("All Done!")
                    .font(.title.bold())

                if viewModel.pendingDeletes.isEmpty {
                    Text("You kept all your photos.")
                        .foregroundStyle(.secondary)
                } else {
                    Text("You've marked \(viewModel.pendingDeletes.count) photo\(viewModel.pendingDeletes.count == 1 ? "" : "s") for deletion.")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }

            VStack(spacing: 12) {
                if !viewModel.pendingDeletes.isEmpty {
                    Button {
                        Task { await viewModel.flushDeletes() }
                    } label: {
                        if viewModel.isDeletionInProgress {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Delete \(viewModel.pendingDeletes.count) Photo\(viewModel.pendingDeletes.count == 1 ? "" : "s")")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .disabled(viewModel.isDeletionInProgress)
                    .padding(.horizontal)
                }

                Button("Start Over") {
                    viewModel.startOver()
                }
                .foregroundStyle(.blue)
            }

            if let error = viewModel.deletionError {
                Text("Deletion failed: \(error.localizedDescription)")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding()
    }
}
