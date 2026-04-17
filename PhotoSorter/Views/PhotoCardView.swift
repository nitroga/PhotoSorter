import SwiftUI

struct PhotoCardView: View {
    let image: UIImage?
    @Binding var dragOffset: CGSize
    let onSwipe: (SwipeDirection) -> Void

    enum SwipeDirection { case keep, delete }

    private let swipeThreshold: CGFloat = 120

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.background)
                .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 20))
            } else {
                ProgressView()
            }

            // Keep overlay
            overlayLabel(text: "KEEP", color: .green, opacity: keepOpacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(24)

            // Delete overlay
            overlayLabel(text: "DELETE", color: .red, opacity: deleteOpacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(24)
        }
        .offset(dragOffset)
        .rotationEffect(.degrees(dragOffset.width / 20))
        .gesture(
            DragGesture(minimumDistance: 20)
                .onChanged { value in
                    dragOffset = value.translation
                }
                .onEnded { value in
                    if value.translation.width > swipeThreshold {
                        onSwipe(.keep)
                    } else if value.translation.width < -swipeThreshold {
                        onSwipe(.delete)
                    } else {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            dragOffset = .zero
                        }
                    }
                }
        )
        .animation(.interactiveSpring(), value: dragOffset)
    }

    private var keepOpacity: Double {
        max(0, min(1, dragOffset.width / swipeThreshold))
    }

    private var deleteOpacity: Double {
        max(0, min(1, -dragOffset.width / swipeThreshold))
    }

    private func overlayLabel(text: String, color: Color, opacity: Double) -> some View {
        Text(text)
            .font(.system(size: 36, weight: .black))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color, lineWidth: 4)
            )
            .rotationEffect(.degrees(text == "KEEP" ? -15 : 15))
            .opacity(opacity)
    }
}
