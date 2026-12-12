//
//  StaticPagerTabViewMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import VCore

@Uninitializable
nonisolated struct StaticPagerTabViewMath {
    // MARK: Content Offset
    static func contentOffset(
        selectedIndex: Int,
        tabViewWidth: CGFloat,
        tabViewMinX: CGFloat,
        interstitialOffset: CGFloat,
        layoutDirection: LayoutDirection
    ) -> CGFloat {
        let accumulatedOffset: CGFloat = tabViewWidth * CGFloat(selectedIndex)

        if layoutDirection.isReversed {
            return accumulatedOffset + interstitialOffset - tabViewMinX // Frame of reference begins on the right side
        } else {
            return accumulatedOffset - interstitialOffset + tabViewMinX
        }
    }
}
