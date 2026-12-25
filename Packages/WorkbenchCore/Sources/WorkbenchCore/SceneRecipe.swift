/// A description of a 3D diagram: simple labelled shapes and the lines between them.
///
/// This is the one format every content source speaks. An AI model (or a person)
/// writes a recipe; the app turns it into real 3D objects. The numbers are in
/// made-up "grid units" — the app resizes the whole thing to fit, so the writer
/// only has to get the proportions right, not real-world metres.
public struct SceneRecipe: Codable, Equatable, Sendable {
    public var title: String
    public var parts: [Part]
    public var links: [Link]

    public init(title: String, parts: [Part], links: [Link] = []) {
        self.title = title
        self.parts = parts
        self.links = links
    }

    /// One labelled shape.
    public struct Part: Codable, Equatable, Sendable, Identifiable {
        /// Short unique name that links use to refer to this part.
        public var id: String
        /// Text shown above the part.
        public var label: String
        public var shape: Shape
        public var color: PartColor
        /// Centre of the part: x is right, y is up, z is toward the viewer.
        public var x: Float
        public var y: Float
        public var z: Float
        /// Overall size along each axis. A sphere or cylinder uses `width` as its diameter.
        public var width: Float
        public var height: Float
        public var depth: Float

        public init(
            id: String, label: String, shape: Shape = .box, color: PartColor = .blue,
            x: Float = 0, y: Float = 0, z: Float = 0,
            width: Float = 1, height: Float = 1, depth: Float = 1
        ) {
            self.id = id
            self.label = label
            self.shape = shape
            self.color = color
            self.x = x
            self.y = y
            self.z = z
            self.width = width
            self.height = height
            self.depth = depth
        }
    }

    /// A line drawn between two parts, with an optional caption.
    public struct Link: Codable, Equatable, Sendable {
        public var from: String
        public var to: String
        public var label: String

        public init(from: String, to: String, label: String = "") {
            self.from = from
            self.to = to
            self.label = label
        }
    }

    public enum Shape: String, Codable, CaseIterable, Sendable {
        case box, sphere, cylinder, cone
    }

    /// A fixed palette, so a model can only ask for colours the app knows how to draw.
    public enum PartColor: String, Codable, CaseIterable, Sendable {
        case red, orange, yellow, green, blue, purple, pink, gray, white
    }
}

// MARK: - Cleaning up untrusted recipes

extension SceneRecipe {
    /// More parts than this turns a diagram into clutter, and slows the headset down.
    public static let maximumParts: Int = 40

    /// Allowed part size, in grid units. Keeps one absurd number from
    /// shrinking everything else to a dot.
    public static let sizeRange: ClosedRange<Float> = 0.1...20

    /// Allowed distance from the centre, in grid units, for the same reason.
    public static let positionRange: ClosedRange<Float> = -100...100

    /// Returns a copy that is safe to draw. Recipes come from AI models, which
    /// make mistakes: repeated ids, links to parts that don't exist, sizes of
    /// zero. This repairs what it can and drops what it can't.
    public func cleaned() -> SceneRecipe {
        var knownIDs = Set<String>()
        var keptParts: [Part] = []

        for var part in parts {
            guard keptParts.count < Self.maximumParts else { break }
            guard !part.id.isEmpty, knownIDs.insert(part.id).inserted else { continue }

            part.x = Self.usablePosition(part.x)
            part.y = Self.usablePosition(part.y)
            part.z = Self.usablePosition(part.z)
            part.width = Self.usableSize(part.width)
            part.height = Self.usableSize(part.height)
            part.depth = Self.usableSize(part.depth)
            keptParts.append(part)
        }

        let keptLinks = links.filter { link in
            link.from != link.to && knownIDs.contains(link.from) && knownIDs.contains(link.to)
        }

        return SceneRecipe(title: title, parts: keptParts, links: keptLinks)
    }

    private static func usablePosition(_ value: Float) -> Float {
        guard value.isFinite else { return 0 }
        return min(max(value, positionRange.lowerBound), positionRange.upperBound)
    }

    private static func usableSize(_ value: Float) -> Float {
        guard value.isFinite, value > 0 else { return 1 }
        return min(max(value, sizeRange.lowerBound), sizeRange.upperBound)
    }
}
