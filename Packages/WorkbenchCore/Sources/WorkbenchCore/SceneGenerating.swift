/// Anything that can turn a sentence into a recipe: Apple's on-device model,
/// Claude, or a fake used in tests. The rest of the app only knows this
/// protocol, so swapping one generator for another touches a single line.
public protocol SceneGenerating: Sendable {
    func generate(from prompt: String) async throws -> SceneRecipe
}

/// The briefing every generator gives its model, so they all draw the same way.
public enum GenerationInstructions {
    public static let text: String = """
        You design small 3D diagrams built from simple labelled shapes. \
        Given a topic, lay out the important things as parts and connect related parts with links.

        Rules:
        - Use 3 to 10 parts. Each part needs a unique short id and a label of one to three words.
        - Positions are on a grid: x is left to right, y is down to up, z is back to front. \
        Put neighbouring parts about 2 units apart so they never overlap. \
        Arrange a flow left to right, and stack alternatives vertically.
        - A typical part is 1 unit wide, tall and deep. Make more important parts a little bigger.
        - Pick shapes with meaning: cylinder for storage, sphere for people or outside systems, \
        cone for routers and decision points, box for everything else.
        - Give related parts the same colour.
        - Every link must use ids of parts that exist. Add a short link label only when it helps.
        """
}
