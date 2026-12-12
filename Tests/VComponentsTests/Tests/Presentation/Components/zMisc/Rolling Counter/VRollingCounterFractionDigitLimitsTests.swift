//
//  VRollingCounterFractionDigitLimitsTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 13.12.26.
//

import Testing
@testable import VComponents

nonisolated struct VRollingCounterFractionDigitLimitsTests {
    // MARK: Tests
    @Test(
        arguments: [
            (minimum: 1, maximum: 3, expectedMinimum: 1, expectedMaximum: 3),
            (minimum: -1, maximum: 2, expectedMinimum: 0, expectedMaximum: 2),
            (minimum: 2, maximum: -1, expectedMinimum: 0, expectedMaximum: 0),
            (minimum: -3, maximum: -2, expectedMinimum: 0, expectedMaximum: 0),
            (minimum: 5, maximum: 2, expectedMinimum: 2, expectedMaximum: 2)
        ]
    )
    func limitsFractionDigitsToCountsThatFormat(
        minimum: Int,
        maximum: Int,
        expectedMinimum: Int,
        expectedMaximum: Int
    ) {
        let limits: VRollingCounterFractionDigitLimits = .init(minimum: minimum, maximum: maximum)

        #expect(limits.minimum == expectedMinimum)
        #expect(limits.maximum == expectedMaximum)
    }
}
