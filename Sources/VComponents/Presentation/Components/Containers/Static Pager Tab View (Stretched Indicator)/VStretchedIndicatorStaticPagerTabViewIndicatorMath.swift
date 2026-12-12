//
//  VStretchedIndicatorStaticPagerTabViewIndicatorMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import VCore

nonisolated struct VStretchedIndicatorStaticPagerTabViewIndicatorMath {
    // MARK: Properties
    let count: Int

    let tabViewWidth: CGFloat
    let tabViewMinX: CGFloat

    let marginHorizontal: CGFloat
    let bounces: Bool

    let layoutDirection: LayoutDirection

    // MARK: Width
    var width: CGFloat { tabViewWidth / CGFloat(count) - 2 * marginHorizontal }

    // MARK: Offset
    func offset(
        selectedIndex: Int?,
        interstitialOffset: CGFloat
    ) -> CGFloat {
        guard let selectedIndex else { return 0 }

        var contentOffset: CGFloat = StaticPagerTabViewMath.contentOffset(
            selectedIndex: selectedIndex,
            tabViewWidth: tabViewWidth,
            tabViewMinX: tabViewMinX,
            interstitialOffset: interstitialOffset,
            layoutDirection: layoutDirection
        )

        if !bounces {
            contentOffset.clamp(
                min: 0,
                max: tabViewWidth * CGFloat(count-1)
            )
        }

        return contentOffset / CGFloat(count) + marginHorizontal
    }
}
