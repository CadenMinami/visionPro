import Foundation
import Testing
@testable import WorkbenchCore

@Suite struct SceneRecipeCleaningTests {
    @Test func dropsRepeatedAndBlankIDs() {
        let recipe = SceneRecipe(title: "t", parts: [
            .init(id: "a", label: "first"),
            .init(id: "a", label: "repeat"),
            .init(id: "", label: "blank"),
            .init(id: "b", label: "second"),
        ])
        #expect(recipe.cleaned().parts.map(\.label) == ["first", "second"])
    }

    @Test func dropsLinksToMissingPartsAndSelfLinks() {
        let recipe = SceneRecipe(
            title: "t",
            parts: [.init(id: "a", label: "A"), .init(id: "b", label: "B")],
            links: [.init(from: "a", to: "b"), .init(from: "a", to: "ghost"), .init(from: "b", to: "b")]
        )
        #expect(recipe.cleaned().links == [.init(from: "a", to: "b")])
    }

    @Test func repairsImpossibleNumbers() {
        let recipe = SceneRecipe(title: "t", parts: [
            .init(id: "a", label: "A", x: .nan, y: .infinity, z: 5000, width: 0, height: -3, depth: 9999),
        ])
        let part = recipe.cleaned().parts[0]
        #expect(part.x == 0 && part.y == 0)
        #expect(part.z == SceneRecipe.positionRange.upperBound)
        #expect(part.width == 1 && part.height == 1)
        #expect(part.depth == SceneRecipe.sizeRange.upperBound)
    }

    @Test func capsThePartCount() {
        let parts = (0..<100).map { SceneRecipe.Part(id: "p\($0)", label: "P") }
        #expect(SceneRecipe(title: "t", parts: parts).cleaned().parts.count == SceneRecipe.maximumParts)
    }

    @Test func sampleIsAlreadyClean() {
        #expect(SceneRecipe.webRequestSample.cleaned() == SceneRecipe.webRequestSample)
    }

    @Test func readsTheJSONAModelWouldWrite() throws {
        let json = """
            {"title":"Tiny","parts":[{"id":"a","label":"A","shape":"cylinder","color":"green",
            "x":1,"y":2,"z":3,"width":1,"height":2,"depth":1}],"links":[]}
            """
        let recipe = try JSONDecoder().decode(SceneRecipe.self, from: Data(json.utf8))
        #expect(recipe.parts == [.init(id: "a", label: "A", shape: .cylinder, color: .green, x: 1, y: 2, z: 3, width: 1, height: 2, depth: 1)])
    }
}

@Suite struct RecipeLayoutTests {
    @Test func emptyRecipeGivesEmptyScene() {
        let scene = RecipeLayout.fit(SceneRecipe(title: "nothing", parts: []), longestSide: 0.5)
        #expect(scene.parts.isEmpty && scene.links.isEmpty)
    }

    @Test func longestSideMatchesTheTargetAndSceneIsCentred() {
        let scene = RecipeLayout.fit(.webRequestSample, longestSide: 0.5)
        var lowest = SIMD3<Float>(repeating: .infinity)
        var highest = SIMD3<Float>(repeating: -.infinity)
        for placed in scene.parts {
            lowest = pointwiseMin(lowest, placed.centre - placed.size / 2)
            highest = pointwiseMax(highest, placed.centre + placed.size / 2)
        }
        let extent = highest - lowest
        #expect(abs(max(extent.x, extent.y, extent.z) - 0.5) < 0.0001)
        let middle = (lowest + highest) / 2
        #expect(abs(middle.x) < 0.0001 && abs(middle.y) < 0.0001 && abs(middle.z) < 0.0001)
    }

    @Test func aSinglePartFillsTheTarget() {
        let recipe = SceneRecipe(title: "one", parts: [.init(id: "a", label: "A", x: 40, y: -7, z: 3, width: 2, height: 1, depth: 1)])
        let placed = RecipeLayout.fit(recipe, longestSide: 0.4).parts[0]
        #expect(placed.centre == .zero)
        #expect(abs(placed.size.x - 0.4) < 0.0001 && abs(placed.size.y - 0.2) < 0.0001)
    }

    @Test func linksRunBetweenPartCentres() {
        let scene = RecipeLayout.fit(.webRequestSample, longestSide: 0.5)
        #expect(scene.links.count == SceneRecipe.webRequestSample.links.count)
        let centres = Dictionary(uniqueKeysWithValues: scene.parts.map { ($0.part.id, $0.centre) })
        for placed in scene.links {
            #expect(placed.start == centres[placed.link.from])
            #expect(placed.end == centres[placed.link.to])
        }
    }
}
