import Foundation

/// One thing that can be open on the workbench. The system stores this value
/// with each volume, which is how it knows what a given volume is showing.
nonisolated enum WorkbenchItem: Codable, Hashable, Sendable {
    /// A 3D model that ships inside the app, by file name without `.usdz`.
    case bundledModel(name: String)
    /// A diagram built from a recipe held in `AppModel.recipes`.
    case recipe(id: UUID)
    /// A file the person opened, held in `AppModel.importedFiles`.
    case importedFile(id: UUID)
}
