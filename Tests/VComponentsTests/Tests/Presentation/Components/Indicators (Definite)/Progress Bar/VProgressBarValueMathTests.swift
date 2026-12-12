//
//  VProgressBarValueMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VComponents

nonisolated struct VProgressBarValueMathTests {
    // MARK: Tests
    @Test(
        arguments: [
            (
                value: 0.0,
                total: 1.0,
                expectedOutput: 0.0
            ),
            (
                value: 0.25,
                total: 1.0,
                expectedOutput: 0.25
            ),
            (
                value: 5.0,
                total: 10.0,
                expectedOutput: 0.5
            ),
            (
                value: 10.0,
                total: 10.0,
                expectedOutput: 1.0
            ),
            (
                value: 15.0,
                total: 10.0,
                expectedOutput: 1.0
            ),
            (
                value: -5.0,
                total: 10.0,
                expectedOutput: 0.0
            )
        ]
    )
    func dividesValueByTotalAndClampsToUnitRange(
        value: Double,
        total: Double,
        expectedOutput: Double
    ) {
        let output: Double = VProgressBarValueMath.progress(value: value, total: total)

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                value: 5.0,
                total: 0.0
            ),
            (
                value: 5.0,
                total: -10.0
            ),
            (
                value: 5.0,
                total: Double.infinity
            ),
            (
                value: 5.0,
                total: Double.nan
            ),
            (
                value: Double.infinity,
                total: 10.0
            ),
            (
                value: Double.nan,
                total: 10.0
            )
        ]
    )
    func givesZeroForUnusableValueOrTotal(
        value: Double,
        total: Double
    ) {
        let output: Double = VProgressBarValueMath.progress(value: value, total: total)

        #expect(output == 0)
    }

    @Test
    func acceptsOtherFloatingPointTypes() {
        let output: Double = VProgressBarValueMath.progress(value: Float(1), total: Float(4))

        #expect(output == 0.25)
    }
}
