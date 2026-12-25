import Foundation
import RealityKit

/// Shows a file the person opened. (Placeholder: only 3D models until the real loader lands.)
enum ImportedFileLoader {
    static func load(_ url: URL) async throws -> Entity {
        try await ModelLoader.loadModel(at: url)
    }
}
