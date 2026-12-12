//
//  VWrappedIndicatorStaticPagerTabViewIndicatorMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct VWrappedIndicatorStaticPagerTabViewIndicatorMathTests {
    // MARK: Tests - Linear Interpolation
    @Test(
        arguments: [
            (
                contentOffset: CGFloat(-50),
                expectedOutput: CGFloat(100)
            ),
            (
                contentOffset: CGFloat(0),
                expectedOutput: CGFloat(100)
            ),
            (
                contentOffset: CGFloat(100),
                expectedOutput: CGFloat(200)
            ),
            (
                contentOffset: CGFloat(200),
                expectedOutput: CGFloat(300)
            ),
            (
                contentOffset: CGFloat(300),
                expectedOutput: CGFloat(500)
            ),
            (
                contentOffset: CGFloat(400),
                expectedOutput: CGFloat(700)
            ),
            (
                contentOffset: CGFloat(500),
                expectedOutput: CGFloat(700)
            )
        ]
    )
    func interpolatesBetweenNeighborsAndClampsAtBothEnds(
        contentOffset: CGFloat,
        expectedOutput: CGFloat
    ) {
        let output: CGFloat? = VWrappedIndicatorStaticPagerTabViewIndicatorMath.linearInterpolation(
            dataSource: [100, 300, 700],
            contentOffset: contentOffset,
            tabContentOffsets: [0, 200, 400]
        )

        #expect(output == expectedOutput)
    }

    @Test
    func givesOnlyValueForSingleTab() {
        let output: CGFloat? = VWrappedIndicatorStaticPagerTabViewIndicatorMath.linearInterpolation(
            dataSource: [100],
            contentOffset: 50,
            tabContentOffsets: [0]
        )

        #expect(output == 100)
    }

    @Test
    func givesNothingWhenCountsDiffer() {
        let output: CGFloat? = VWrappedIndicatorStaticPagerTabViewIndicatorMath.linearInterpolation(
            dataSource: [100, 300],
            contentOffset: 50,
            tabContentOffsets: [0, 200, 400]
        )

        #expect(output == nil)
    }
}
