import RealityKit
import WorkbenchCore

/// Draws a recipe as 3D objects. (Placeholder: shows a cube until the real renderer lands.)
enum RecipeRenderer {
    static func makeScene(from recipe: SceneRecipe) throws -> Entity {
        let cube = CubeFactory.makeFloatingCube()
        cube.position = .zero
        return cube
    }
}
