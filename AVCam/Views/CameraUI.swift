import SwiftUI
import AVFoundation

/// A view that presents the main camera user interface.
struct CameraUI<CameraModel: Camera>: PlatformView {

    @State var camera: CameraModel
    @Binding var swipeDirection: SwipeDirection

    @Environment(\.verticalSizeClass) var verticalSizeClass
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    var body: some View {
        GeometryReader { geometry in
            Group {
                if isRegularSize {
                    regularUI(geometry: geometry)
                } else {
                    compactUI(geometry: geometry)
                }
            }
            .overlay(alignment: .top) {
                switch camera.captureMode {
                case .photo:
                    LiveBadge()
                        .opacity(camera.captureActivity.isLivePhoto ? 1.0 : 0.0)
                case .video:
                    RecordingTimeView(time: camera.captureActivity.currentTime)
                        .offset(y: isRegularSize ? 20 : 0)
                }
            }
            .overlay {
                StatusOverlayView(status: camera.status)
            }
        }
    }

    /// This view arranges UI elements vertically.
    @ViewBuilder
    private func compactUI(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            FeaturesToolbar(camera: camera)
            Spacer()
            CaptureModeView(camera: camera, direction: $swipeDirection)
            MainToolbar(camera: camera)
                .padding(.bottom, bottomPadding(for: geometry))
        }
    }

    /// This view arranges UI elements in a layered stack.
    @ViewBuilder
    private func regularUI(geometry: GeometryProxy) -> some View {
        VStack {
            Spacer()
            ZStack {
                CaptureModeView(camera: camera, direction: $swipeDirection)
                    .offset(x: -250)
                MainToolbar(camera: camera)
                FeaturesToolbar(camera: camera)
                    .frame(width: 250)
                    .offset(x: 250)
            }
            .frame(width: 740)
            .background(.ultraThinMaterial.opacity(0.8))
            .cornerRadius(12)
            .padding(.bottom, 32)
        }
    }

    internal var isRegularSize: Bool {
        verticalSizeClass == .regular && horizontalSizeClass == .regular
    }

    var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 50)
            .onEnded {
                swipeDirection = $0.translation.width < 0 ? .left : .right
            }
    }

    /// Replacement for deprecated `UIScreen.main.bounds` logic.
    private func bottomPadding(for geometry: GeometryProxy) -> CGFloat {
        let screenSize = geometry.size
        let rect = AVMakeRect(aspectRatio: movieAspectRatio, insideRect: CGRect(origin: .zero, size: screenSize))
        return (rect.minY / 2.0).rounded() + 12
    }
}

#Preview {
    CameraUI(camera: PreviewCameraModel(), swipeDirection: .constant(.left))
}
