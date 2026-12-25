/// Decides where models stand when they are brought into the room in focus mode.
public enum RoomLayout {
    /// Gap between the centres of neighbouring models, in metres.
    public static let spacing: Float = 0.6

    /// The middle of the row: slightly below eye level, within arm's reach.
    /// (x is right, y is up, -z is forward, measured from the floor under you.)
    public static let centre: SIMD3<Float> = [0, 1.2, -0.8]

    /// Positions for `count` models in a left-to-right row centred in front of you.
    /// One model sits dead centre; more fan out evenly to both sides.
    public static func positions(count: Int) -> [SIMD3<Float>] {
        guard count > 0 else { return [] }
        let leftmostOffset: Float = -spacing * Float(count - 1) / 2
        return (0..<count).map { index in
            centre + [leftmostOffset + spacing * Float(index), 0, 0]
        }
    }
}
