import RealityKit
import UIKit

/// Builds a plain cube, shown only as a fallback when a model fails to load.
enum CubeFactory {
    /// Edge length in metres. RealityKit units are always metres.
    static let edgeLength: Float = 0.2

    /// Where the cube sits. The origin is on the floor beneath where you were
    /// when the space opened: x is right, y is up, and -z is forward.
    static let position: SIMD3<Float> = [0, 1.3, -1]

    static func makeFloatingCube() -> ModelEntity {
        let mesh: MeshResource = .generateBox(size: edgeLength, cornerRadius: 0.02)
        let material = SimpleMaterial(color: .cyan, roughness: 0.3, isMetallic: true)

        let cube = ModelEntity(mesh: mesh, materials: [material])
        cube.name = "PlaceholderCube"
        cube.position = position
        return cube
    }
}
