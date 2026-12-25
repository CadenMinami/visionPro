import OSLog
import RealityKit
import SwiftUI

/// One item floating in its own box, alongside whatever else you have open.
/// Move the box with the bar beneath it; turn and resize the item with your hands.
struct ItemVolume: View {
    private static let logger = Logger(subsystem: "com.cadenminami.workbench", category: "ItemVolume")

    let item: WorkbenchItem

    @Environment(AppModel.self) private var appModel
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace

    var body: some View {
        RealityView { content in
            do {
                content.add(try await ItemLoader.load(item, placement: .volume, from: appModel))
            } catch {
                // Never leave the box silently empty: show a cube and record why.
                Self.logger.error("Could not load \(appModel.title(for: item)): \(error)")
                let cube = CubeFactory.makeFloatingCube()
                cube.position = .zero
                content.add(cube)
            }
        }
        // An ornament is a small control strip the system attaches to the
        // edge of a window, here just below the volume.
        .toolbar {
            ToolbarItemGroup(placement: .bottomOrnament) {
                Text(appModel.title(for: item))
                    .font(.headline)
                    .padding(.horizontal, 8)

                Button("Focus mode", systemImage: "arrow.up.left.and.arrow.down.right") {
                    Task {
                        await appModel.enterFocusMode(openSpace: openImmersiveSpace, dismissWindow: dismissWindow)
                    }
                }
                .labelStyle(.titleAndIcon)
                .disabled(appModel.spaceState != .closed)
            }
        }
        .onAppear { appModel.volumeAppeared(showing: item) }
        .onDisappear { appModel.volumeDisappeared(showing: item) }
    }
}
