import Testing
@testable import WorkbenchCore

@Suite struct RoomLayoutTests {
    @Test func noModelsMeansNoPositions() {
        #expect(RoomLayout.positions(count: 0).isEmpty)
        #expect(RoomLayout.positions(count: -1).isEmpty)
    }

    @Test func oneModelSitsDeadCentre() {
        #expect(RoomLayout.positions(count: 1) == [RoomLayout.centre])
    }

    @Test func twoModelsStraddleTheCentre() {
        let positions = RoomLayout.positions(count: 2)
        #expect(positions.count == 2)
        #expect(positions[0].x == -RoomLayout.spacing / 2)
        #expect(positions[1].x == RoomLayout.spacing / 2)
    }

    @Test func rowRunsLeftToRightAtOneHeightAndDepth() {
        let positions = RoomLayout.positions(count: 5)
        #expect(positions.count == 5)
        #expect(positions[2] == RoomLayout.centre)
        for (left, right) in zip(positions, positions.dropFirst()) {
            #expect(abs((right.x - left.x) - RoomLayout.spacing) < 0.0001)
            #expect(left.y == RoomLayout.centre.y && left.z == RoomLayout.centre.z)
        }
    }
}
