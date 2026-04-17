import SwiftUI

struct SorterView: View {
    @Environment(SorterViewModel.self) private var viewModel
    @State private var dragOffset: CGSize = .zero

    var body: some View {
        VStack(spacing: 0) {
            // Counter
            Text(viewModel.progress)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 16)
                .padding(.bottom, 8)

            // Card area
            ZStack {
                PhotoCardView(
                    image: viewModel.currentImage,
                    dragOffset: $dragOffset,
                    onSwipe: handleSwipe
                )
                .padding(.horizontal, 20)

                // iCloud loading indicator
                if viewModel.isLoadingFromNetwork {
                    VStack {
                        Spacer()
                        HStack(spacing: 8) {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Loading from iCloud…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.bottom, 16)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Action buttons
            HStack(spacing: 40) {
                actionButton(
                    icon: "xmark",
                    label: "Delete",
                    color: .red
                ) {
                    animateAndPerform(direction: .delete)
                }

                actionButton(
                    icon: "checkmark",
                    label: "Keep",
                    color: .green
                ) {
                    animateAndPerform(direction: .keep)
                }
            }
            .padding(.bottom, 40)
            .padding(.top, 16)
        }
        .onChange(of: viewModel.currentIndex) {
            dragOffset = .zero
        }
    }

    private func handleSwipe(_ direction: PhotoCardView.SwipeDirection) {
        let targetX: CGFloat = direction == .keep ? 600 : -600
        withAnimation(.easeIn(duration: 0.25)) {
            dragOffset = CGSize(width: targetX, height: 0)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            switch direction {
            case .keep: viewModel.keep()
            case .delete: viewModel.delete()
            }
        }
    }

    private func animateAndPerform(direction: PhotoCardView.SwipeDirection) {
        handleSwipe(direction)
    }

    private func actionButton(
        icon: String,
        label: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 64, height: 64)
                    Image(systemName: icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(color)
                }
                Text(label)
                    .font(.caption.bold())
                    .foregroundStyle(color)
            }
        }
    }
}
