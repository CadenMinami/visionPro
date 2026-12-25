import Foundation
import RealityKit
import WorkbenchCore

/// Turns a `WorkbenchItem` into a 3D object you can pick up, whatever kind it is.
enum ItemLoader {
    enum Failure: LocalizedError {
        case noLongerAvailable

        var errorDescription: String? {
            "This item is no longer available. Items you generate or open are kept only until the app closes."
        }
    }

    /// Every content maker follows the same contract: it returns an entity
    /// centred on its own origin, with its longest side about
    /// `WorkbenchSizes.contentLongestSide`. This function then makes it
    /// grabbable and puts it in place.
    static func load(_ item: WorkbenchItem, placement: Placement, from appModel: AppModel) async throws -> Entity {
        let content: Entity
        switch item {
        case .bundledModel(let name):
            content = try await ModelLoader.loadBundledModel(named: name)
        case .recipe(let id):
            guard let recipe = appModel.recipes[id] else { throw Failure.noLongerAvailable }
            content = try RecipeRenderer.makeScene(from: recipe)
        case .importedFile(let id):
            guard let url = appModel.importedFiles[id] else { throw Failure.noLongerAvailable }
            content = try await ImportedFileLoader.load(url)
        }

        let holder = Entity()
        holder.name = appModel.title(for: item)
        holder.addChild(content)
        GrabSetup.makeGrabbable(holder, placement: placement)
        holder.position = placement.startPosition
        return holder
    }
}
