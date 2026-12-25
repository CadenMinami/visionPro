import Observation
import SwiftUI
import WorkbenchCore

/// State shared across the whole app. `@Observable` makes SwiftUI views
/// redraw automatically when a property they read changes.
///
/// It also owns the switch between the two modes, because only something
/// that knows which items are open can carry them from one mode to the other.
@Observable
final class AppModel {
    /// The name the system uses to find the immersive space we declared in `WorkbenchApp`.
    static let workbenchSpaceID: String = "WorkbenchSpace"

    /// The name the system uses to find the floating item volumes.
    static let itemVolumeID: String = "ItemVolume"

    /// The model that ships with the app.
    static let biplane: WorkbenchItem = .bundledModel(name: "toy_biplane")

    enum SpaceState {
        case closed
        /// Opening or closing takes a moment; the buttons are disabled meanwhile.
        case inTransition
        case open
    }

    private(set) var spaceState: SpaceState = .closed

    /// Items currently floating in their own volumes, in the order they were opened.
    private(set) var openItems: [WorkbenchItem] = []

    /// Items standing in the room while focus mode is on. They return to
    /// volumes when focus mode ends.
    private(set) var focusItems: [WorkbenchItem] = []

    /// Diagrams made this session, by id. Kept in memory only.
    private(set) var recipes: [UUID: SceneRecipe] = [:]

    /// Files opened this session, by id. Each URL points at the app's own copy.
    private(set) var importedFiles: [UUID: URL] = [:]

    // MARK: Adding content

    /// Remembers a recipe and returns the item that shows it.
    func add(_ recipe: SceneRecipe) -> WorkbenchItem {
        let id = UUID()
        recipes[id] = recipe
        return .recipe(id: id)
    }

    /// Remembers an opened file and returns the item that shows it.
    func addImportedFile(at url: URL) -> WorkbenchItem {
        let id = UUID()
        importedFiles[id] = url
        return .importedFile(id: id)
    }

    /// A short name for an item, shown beneath its volume.
    func title(for item: WorkbenchItem) -> String {
        switch item {
        case .bundledModel(let name):
            name.replacingOccurrences(of: "_", with: " ").capitalized
        case .recipe(let id):
            recipes[id]?.title ?? "Diagram"
        case .importedFile(let id):
            importedFiles[id]?.deletingPathExtension().lastPathComponent ?? "File"
        }
    }

    // MARK: Keeping track of volumes

    func volumeAppeared(showing item: WorkbenchItem) {
        guard !openItems.contains(item) else { return }
        openItems.append(item)
    }

    func volumeDisappeared(showing item: WorkbenchItem) {
        openItems.removeAll { $0 == item }
    }

    // MARK: Switching modes

    /// Moves every open item out of its volume and into the room.
    /// With nothing open, focus mode starts with the biplane.
    func enterFocusMode(openSpace: OpenImmersiveSpaceAction, dismissWindow: DismissWindowAction) async {
        guard spaceState == .closed else { return }
        spaceState = .inTransition

        let items: [WorkbenchItem] = openItems.isEmpty ? [Self.biplane] : openItems
        focusItems = items

        // Open the room first. If the system refuses, the volumes are still
        // there and nothing has been lost.
        guard case .opened = await openSpace(id: Self.workbenchSpaceID) else {
            focusItems = []
            spaceState = .closed
            return
        }

        for item in items {
            dismissWindow(id: Self.itemVolumeID, value: item)
        }
    }

    /// Asks the system to close the room. The items are handed back to
    /// volumes in `spaceDidClose`, which also runs when you leave focus mode
    /// some other way, such as pressing the Digital Crown.
    func leaveFocusMode(dismissSpace: DismissImmersiveSpaceAction) async {
        guard spaceState == .open else { return }
        spaceState = .inTransition
        await dismissSpace()
    }

    func spaceDidOpen() {
        spaceState = .open
    }

    func spaceDidClose(openWindow: OpenWindowAction) {
        for item in focusItems {
            openWindow(id: Self.itemVolumeID, value: item)
        }
        focusItems = []
        spaceState = .closed
    }
}
