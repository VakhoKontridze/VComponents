//
//  StaticPagerTabViewMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct StaticPagerTabViewMathTests {
    // MARK: Tests
    @Test
    func subtractsInterstitialOffsetForLeftToRight() {
        let output: CGFloat = StaticPagerTabViewMath.contentOffset(
            selectedIndex: 2,
            tabViewWidth: 300,
            tabViewMinX: 20,
            interstitialOffset: 50,
            layoutDirection: .leftToRight
        )

        #expect(output == 570)
    }

    @Test
    func addsInterstitialOffsetForRightToLeft() {
        let output: CGFloat = StaticPagerTabViewMath.contentOffset(
            selectedIndex: 2,
            tabViewWidth: 300,
            tabViewMinX: 20,
            interstitialOffset: 50,
            layoutDirection: .rightToLeft
        )

        #expect(output == 630)
    }
}
