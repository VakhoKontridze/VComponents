//
//  VStretchedIndicatorStaticPagerTabViewIndicatorMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct VStretchedIndicatorStaticPagerTabViewIndicatorMathTests {
    // MARK: Tests - Width
    @Test
    func splitsTabViewWidthByCountAndSubtractsBothMargins() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath()

        #expect(math.width == 80)
    }

    // MARK: Tests - Offset
    @Test
    func placesIndicatorUnderSelectedTabWithMargin() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath()

        #expect(math.offset(selectedIndex: 0, interstitialOffset: 0) == 10)
        #expect(math.offset(selectedIndex: 1, interstitialOffset: 0) == 110)
        #expect(math.offset(selectedIndex: 2, interstitialOffset: 0) == 210)
    }

    @Test
    func followsPageScrollingForLeftToRight() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath()

        #expect(math.offset(selectedIndex: 1, interstitialOffset: -150) == 160)
    }

    @Test
    func followsPageScrollingForRightToLeft() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath(
            tabViewMinX: 30,
            layoutDirection: .rightToLeft
        )

        #expect(math.offset(selectedIndex: 1, interstitialOffset: 0) == 100)
        #expect(math.offset(selectedIndex: 1, interstitialOffset: 150) == 150)
    }

    @Test
    func accountsForTabViewPositionForLeftToRight() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath(tabViewMinX: 30)

        #expect(math.offset(selectedIndex: 1, interstitialOffset: 0) == 120)
    }

    @Test
    func givesZeroOffsetWithoutSelection() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath()

        #expect(math.offset(selectedIndex: nil, interstitialOffset: -150) == 0)
    }

    // MARK: Tests - Offset - Bounce
    @Test
    func overshootsPastFirstAndLastTabWhenBouncing() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath(bounces: true)

        #expect(math.offset(selectedIndex: 0, interstitialOffset: 60) == -10)
        #expect(math.offset(selectedIndex: 2, interstitialOffset: -60) == 230)
    }

    @Test
    func stopsAtFirstAndLastTabWhenNotBouncing() {
        let math: VStretchedIndicatorStaticPagerTabViewIndicatorMath = Self.makeMath(bounces: false)

        #expect(math.offset(selectedIndex: 0, interstitialOffset: 60) == 10)
        #expect(math.offset(selectedIndex: 2, interstitialOffset: -60) == 210)
    }

    // MARK: Helpers
    private static func makeMath(
        tabViewMinX: CGFloat = 0,
        bounces: Bool = false,
        layoutDirection: LayoutDirection = .leftToRight
    ) -> VStretchedIndicatorStaticPagerTabViewIndicatorMath {
        .init(
            count: 3,
            tabViewWidth: 300,
            tabViewMinX: tabViewMinX,
            marginHorizontal: 10,
            bounces: bounces,
            layoutDirection: layoutDirection
        )
    }
}
