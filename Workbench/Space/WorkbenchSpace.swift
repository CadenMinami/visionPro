import OSLog
import RealityKit
import SwiftUI
import WorkbenchCore

/// Focus mode: the room-scale 3D scene, which hides other apps while open.
/// It shows whichever items were open in volumes, lined up in front of you.
struct WorkbenchSpace: View {
    private static let logger = Logger(subsystem: "com.cadenminami.workbench", category: "WorkbenchSpace")

    /// Where the "Leave focus mode" button floats: below the row of models.
    private static let controlsPosition: SIMD3<Float> = RoomLayout.centre + [0, -0.4, 0]

    @Environment(AppModel.self) private var appModel
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace

    var body: some View {
        RealityView { content in
            let items: [WorkbenchItem] = appModel.focusItems
            let positions = RoomLayout.positions(count: items.count)

            for (item, position) in zip(items, positions) {
                do {
                    content.add(try await ItemLoader.load(item, placement: .room(at: position), from: appModel))
                } catch {
                    // Show a cube in the item's place so the gap is visible, and record why.
                    Self.logger.error("Could not load \(appModel.title(for: item)): \(error)")
                    let cube = CubeFactory.makeFloatingCube()
                    cube.position = position
                    content.add(cube)
                }
            }

            content.add(makeControls())
        }
        .onAppear { appModel.spaceDidOpen() }
        .onDisappear { appModel.spaceDidClose(openWindow: openWindow) }
    }

    /// A SwiftUI button placed in the room as if it were a 3D object, so there
    /// is always a way out of focus mode within reach.
    private func makeControls() -> Entity {
        let controls = Entity()
        controls.name = "FocusControls"
        controls.position = Self.controlsPosition
        controls.components.set(ViewAttachmentComponent(rootView:
            Button("Leave focus mode", systemImage: "arrow.down.right.and.arrow.up.left") {
                Task { await appModel.leaveFocusMode(dismissSpace: dismissImmersiveSpace) }
            }
            .labelStyle(.titleAndIcon)
            .padding(12)
            .glassBackgroundEffect()
        ))
        return controls
    }
}
