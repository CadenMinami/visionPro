extension SceneRecipe {
    /// A hand-written recipe, used to check the drawing code without any AI involved.
    public static let webRequestSample = SceneRecipe(
        title: "A web request",
        parts: [
            Part(id: "user", label: "Browser", shape: .sphere, color: .white, x: -6, y: 0, z: 0),
            Part(id: "lb", label: "Load balancer", shape: .cone, color: .orange, x: -3, y: 0, z: 0, width: 1.2, height: 1.4, depth: 1.2),
            Part(id: "s1", label: "Server 1", color: .blue, x: 0, y: 2, z: 0),
            Part(id: "s2", label: "Server 2", color: .blue, x: 0, y: 0, z: 0),
            Part(id: "s3", label: "Server 3", color: .blue, x: 0, y: -2, z: 0),
            Part(id: "cache", label: "Cache", shape: .cylinder, color: .red, x: 3, y: 1.5, z: 1.5, width: 1, height: 0.6, depth: 1),
            Part(id: "db", label: "Database", shape: .cylinder, color: .green, x: 3.5, y: -0.5, z: 0, width: 1.4, height: 1.6, depth: 1.4),
        ],
        links: [
            Link(from: "user", to: "lb", label: "HTTPS"),
            Link(from: "lb", to: "s1"),
            Link(from: "lb", to: "s2"),
            Link(from: "lb", to: "s3"),
            Link(from: "s1", to: "cache"),
            Link(from: "s1", to: "db"),
            Link(from: "s2", to: "db", label: "SQL"),
            Link(from: "s3", to: "db"),
        ]
    )
}
