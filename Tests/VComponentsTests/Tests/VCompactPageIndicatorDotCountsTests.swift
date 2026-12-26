//
//  VCompactPageIndicatorDotCountsTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 13.12.26.
//

import Testing
@testable import VComponents

struct VCompactPageIndicatorDotCountsTests {
    // MARK: Tests
    @Test(
        arguments: [
            (visible: 7, center: 3, expectedVisible: 7, expectedCenter: 3, expectedSide: 2, expectedMiddle: 3),
            (visible: -1, center: 3, expectedVisible: 5, expectedCenter: 3, expectedSide: 1, expectedMiddle: 2),
            (visible: 7, center: -4, expectedVisible: 7, expectedCenter: 1, expectedSide: 3, expectedMiddle: 3),
            (visible: -1, center: -3, expectedVisible: 3, expectedCenter: 1, expectedSide: 1, expectedMiddle: 1)
        ]
    )
    func countsDotsFromNegativeCountsAsTheSmallestOnesThatDraw(
        visible: Int,
        center: Int,
        expectedVisible: Int,
        expectedCenter: Int,
        expectedSide: Int,
        expectedMiddle: Int
    ) {
        let dotCounts: VCompactPageIndicatorDotCounts = .init(visible: visible, center: center)

        #expect(dotCounts.visible == expectedVisible)
        #expect(dotCounts.center == expectedCenter)
        #expect(dotCounts.side == expectedSide)
        #expect(dotCounts.middle == expectedMiddle)
    }

    @Test
    func givesAppearanceTheSideAndMiddleDotsThatAreDrawn() {
        let appearance: VCompactPageIndicatorAppearance = .init {
            $0.visibleDots = -1
            $0.centerDots = -3
        }

        #expect(appearance.sideDots == 1)
        #expect(appearance.middleDots == 1)
    }
}
