/// A recipe after it has been resized to real-world metres and centred, ready to draw.
public struct LaidOutScene: Equatable, Sendable {
    public struct PlacedPart: Equatable, Sendable {
        public var part: SceneRecipe.Part
        /// Centre of the part in metres, measured from the middle of the scene.
        public var centre: SIMD3<Float>
        /// Width, height and depth in metres.
        public var size: SIMD3<Float>
    }

    public struct PlacedLink: Equatable, Sendable {
        public var link: SceneRecipe.Link
        public var start: SIMD3<Float>
        public var end: SIMD3<Float>
    }

    public var title: String
    public var parts: [PlacedPart]
    public var links: [PlacedLink]
}

/// Turns a recipe's grid units into metres.
public enum RecipeLayout {
    /// Cleans the recipe, then shrinks or grows it so its longest side is
    /// exactly `longestSide` metres, with its middle at the origin. Whatever
    /// scale the writer worked in, the result fits the space we give it.
    public static func fit(_ recipe: SceneRecipe, longestSide: Float) -> LaidOutScene {
        let recipe = recipe.cleaned()
        guard let first = recipe.parts.first else {
            return LaidOutScene(title: recipe.title, parts: [], links: [])
        }

        // Find the box that just contains every part.
        var lowest = position(of: first) - size(of: first) / 2
        var highest = position(of: first) + size(of: first) / 2
        for part in recipe.parts.dropFirst() {
            lowest = pointwiseMin(lowest, position(of: part) - size(of: part) / 2)
            highest = pointwiseMax(highest, position(of: part) + size(of: part) / 2)
        }

        let extent = highest - lowest
        let middle = (lowest + highest) / 2
        let scale: Float = longestSide / max(extent.x, extent.y, extent.z)

        var centres: [String: SIMD3<Float>] = [:]
        let placedParts = recipe.parts.map { part in
            let centre = (position(of: part) - middle) * scale
            centres[part.id] = centre
            return LaidOutScene.PlacedPart(part: part, centre: centre, size: size(of: part) * scale)
        }

        let placedLinks = recipe.links.compactMap { link -> LaidOutScene.PlacedLink? in
            guard let start = centres[link.from], let end = centres[link.to] else { return nil }
            return LaidOutScene.PlacedLink(link: link, start: start, end: end)
        }

        return LaidOutScene(title: recipe.title, parts: placedParts, links: placedLinks)
    }

    private static func position(of part: SceneRecipe.Part) -> SIMD3<Float> {
        [part.x, part.y, part.z]
    }

    private static func size(of part: SceneRecipe.Part) -> SIMD3<Float> {
        [part.width, part.height, part.depth]
    }
}
