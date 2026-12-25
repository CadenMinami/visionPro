import RealityKit

/// Makes any piece of content something you can pick up with your hands.
enum GrabSetup {
    /// Lets a person rotate and two-hand scale the entity, and also move it
    /// when it is loose in the room.
    static func makeGrabbable(_ holder: Entity, placement: Placement) {
        // Hands can only "touch" things that have a collision shape. A simple
        // box around the whole thing is enough for grabbing.
        let bounds = holder.visualBounds(relativeTo: holder)
        let grabBox = ShapeResource
            .generateBox(size: bounds.extents)
            .offsetBy(translation: bounds.center)

        // Adds everything grabbing needs: the collision box, permission to
        // receive input, and the highlight shown when you look at the item.
        ManipulationComponent.configureEntity(holder, collisionShapes: [grabBox])

        // By default a released object flies back to where it started.
        // `.stay` leaves it wherever you let go, like a real object would.
        var manipulation = holder.components[ManipulationComponent.self] ?? ManipulationComponent()
        manipulation.releaseBehavior = .stay
        if case .volume = placement {
            // Turning and resizing only; the volume's own bar does the moving.
            manipulation.dynamics.translationBehavior = .none
        }
        holder.components.set(manipulation)
    }
}
