import SwiftUI

/// The app's entry point. It declares the three "scenes" the app can show:
/// a small launcher window, floating model volumes, and a room-scale focus mode.
@main
struct WorkbenchApp: App {
    @State private var appModel = AppModel()

    var body: some Scene {
        // A normal floating window. This is what appears when the app launches.
        WindowGroup {
            LauncherView()
                .environment(appModel)
        }
        .windowResizability(.contentSize)

        // A volume is a 3D window: a box of space that lives in the "Shared
        // Space" next to Safari, Messages and everything else. Each item gets
        // its own volume, so asking for one that is already open brings it
        // forward instead of making a duplicate.
        WindowGroup(id: AppModel.itemVolumeID, for: WorkbenchItem.self) { $item in
            ItemVolume(item: item ?? AppModel.biplane)
                .environment(appModel)
        }
        .windowStyle(.volumetric)
        .defaultSize(width: 0.8, height: 0.8, depth: 0.8, in: .meters)

        // Focus mode. An immersive space has no edges, so content can go
        // anywhere in the room, but the system hides every other app while it
        // is open. `.mixed` keeps your real surroundings visible behind it.
        ImmersiveSpace(id: AppModel.workbenchSpaceID) {
            WorkbenchSpace()
                .environment(appModel)
        }
        .immersionStyle(selection: .constant(.mixed), in: .mixed)
    }
}
