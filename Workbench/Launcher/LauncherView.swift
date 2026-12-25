import SwiftUI
import WorkbenchCore

/// The small window shown at launch. It opens models alongside your other
/// apps, and offers focus mode for when you want the whole room.
struct LauncherView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace

    var body: some View {
        VStack(spacing: 24) {
            Text("Workbench")
                .font(.extraLargeTitle)

            Text("Items open next to your other apps. Move one with the bar beneath it; turn and resize it with your hands.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            HStack(spacing: 16) {
                Button("Open biplane") {
                    openWindow(id: AppModel.itemVolumeID, value: AppModel.biplane)
                }
                Button("Open sample diagram") {
                    openWindow(id: AppModel.itemVolumeID, value: appModel.add(.webRequestSample))
                }
            }
            // In focus mode the items are already out in the room.
            .disabled(appModel.spaceState != .closed)

            Divider()

            Button(focusButtonTitle) {
                Task { await toggleFocusMode() }
            }
            .disabled(appModel.spaceState == .inTransition)

            Text("Focus mode brings your open items into the room so you can carry them anywhere. Other apps hide until you leave.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
        }
        .padding(48)
    }

    private var focusButtonTitle: String {
        appModel.spaceState == .open ? "Leave focus mode" : "Enter focus mode"
    }

    private func toggleFocusMode() async {
        if appModel.spaceState == .open {
            await appModel.leaveFocusMode(dismissSpace: dismissImmersiveSpace)
        } else {
            await appModel.enterFocusMode(openSpace: openImmersiveSpace, dismissWindow: dismissWindow)
        }
    }
}
