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
        let math: VPageIndicatorMath = .init(total: 4)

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
        let math: VPageIndicatorMath = .init(total: total)

        #expect(math.total == 0)
        #expect(math.indices(isReversed: false).isEmpty)
        #expect(math.indices(isReversed: true).isEmpty)
    }
}
