//
//  VPageIndicatorMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VComponents

nonisolated struct VPageIndicatorMathTests {
    // MARK: Tests - Indices
    @Test(
        arguments: [
            (
                isReversed: false,
                expectedIndices: [0, 1, 2, 3]
            ),
            (
                isReversed: true,
                expectedIndices: [3, 2, 1, 0]
            )
        ]
    )
    func listsIndicesInLayoutOrder(
        isReversed: Bool,
        expectedIndices: [Int]
    ) {
        let math: VPageIndicatorMath = .init(current: 0, total: 4)

        #expect(math.indices(isReversed: isReversed) == expectedIndices)
    }

    // MARK: Tests - Total
    @Test(
        arguments: [
            -5,
            -1,
            0
        ]
    )
    func treatsNegativeAndZeroTotalAsNoIndices(total: Int) {
        let math: VPageIndicatorMath = .init(current: 0, total: total)

        #expect(math.total == 0)
        #expect(math.indices(isReversed: false).isEmpty)
        #expect(math.indices(isReversed: true).isEmpty)
    }

    // MARK: Tests - Current
    @Test(
        arguments: [
            (current: -5, total: 4, expectedCurrent: 0),
            (current: -1, total: 4, expectedCurrent: 0),
            (current: 0, total: 4, expectedCurrent: 0),
            (current: 3, total: 4, expectedCurrent: 3),
            (current: 4, total: 4, expectedCurrent: 3),
            (current: 9, total: 4, expectedCurrent: 3),
            (current: 2, total: 0, expectedCurrent: 0),
            (current: 2, total: -1, expectedCurrent: 0)
        ]
    )
    func treatsCurrentOutOfBoundsAsTheNearestIndex(
        current: Int,
        total: Int,
        expectedCurrent: Int
    ) {
        let math: VPageIndicatorMath = .init(current: current, total: total)

        #expect(math.current == expectedCurrent)
    }
}
