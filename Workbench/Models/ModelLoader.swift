import Foundation
import RealityKit

/// Loads 3D model files and sizes them for the workbench.
enum ModelLoader {
    /// Loads a `.usdz` file that ships inside the app.
    static func loadBundledModel(named name: String) async throws -> Entity {
        centredAndSized(try await Entity(named: name))
    }

    /// Loads a 3D model file from anywhere on the device.
    static func loadModel(at url: URL) async throws -> Entity {
        centredAndSized(try await Entity(contentsOf: url))
    }

    /// Wraps a model in an empty parent, scaled so its longest side is
    /// `WorkbenchSizes.contentLongestSide` and centred on the parent's origin,
    /// so it rotates around its own middle instead of swinging around a corner.
    static func centredAndSized(_ model: Entity) -> Entity {
        let wrapper = Entity()
        wrapper.addChild(model)

        let originalBounds = model.visualBounds(relativeTo: wrapper)
        let longestSide = max(originalBounds.extents.x, originalBounds.extents.y, originalBounds.extents.z)
        guard longestSide > 0 else { return wrapper }

        model.scale *= WorkbenchSizes.contentLongestSide / longestSide
        model.position -= model.visualBounds(relativeTo: wrapper).center
        return wrapper
    }
}
