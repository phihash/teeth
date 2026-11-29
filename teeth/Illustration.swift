import RiveRuntime
import SwiftUI

struct Illustration: View {
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        AsyncRiveUIViewRepresentable {
            let worker = try await Worker()
            let file = try await File(source: .local("mint", .main), worker: worker)
            return try await Rive(file: file)
        }
        .paused(reduceMotion)
        .frame(width: size * 1.6, height: size * 1.6)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
