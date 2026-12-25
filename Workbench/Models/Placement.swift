/// Where an item is going to live, which decides how it can be handled.
enum Placement {
    /// Inside its own floating box (a "volume") that sits alongside other
    /// apps. You move the box with its window bar, so the item itself only
    /// turns and resizes — dragging it would just push it out of its box.
    case volume
    /// Loose in the room in focus mode, free to be carried anywhere.
    /// The position is measured from the floor under you, in metres.
    case room(at: SIMD3<Float>)

    var startPosition: SIMD3<Float> {
        switch self {
        // A volume's origin is the centre of its box.
        case .volume: .zero
        case .room(let position): position
        }
    }
}

/// Sizes shared by everything that makes content for the workbench.
enum WorkbenchSizes {
    /// Every piece of content arrives with its longest side this many metres,
    /// so a toy plane, a PDF and a diagram all start at a comfortable size
    /// and leave room to be scaled up inside an 80 cm volume.
    static let contentLongestSide: Float = 0.5
}
