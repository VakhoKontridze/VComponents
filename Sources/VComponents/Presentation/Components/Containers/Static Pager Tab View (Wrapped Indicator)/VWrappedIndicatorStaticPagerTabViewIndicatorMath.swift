//
//  VWrappedIndicatorStaticPagerTabViewIndicatorMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import OSLog
import SwiftUI
import VCore

@Uninitializable
nonisolated struct VWrappedIndicatorStaticPagerTabViewIndicatorMath {
    // MARK: Linear Interpolation
    static func linearInterpolation(
        dataSource: [CGFloat],
        contentOffset: CGFloat,
        tabContentOffsets: [CGFloat]
    ) -> CGFloat? {
        guard dataSource.count == tabContentOffsets.count else {
            Logger.default.fault("Failed to interpolate tab indicator, as data source count '\(dataSource.count)' differs from tab content offset count '\(tabContentOffsets.count)' in 'VWrappedIndicatorStaticPagerTabView'")
            return nil
        }

        if contentOffset <= tabContentOffsets[0] { // Unsafe (checked above), as `body` checks non-emptiness
            // Clamping to min
            return dataSource[0] // Unsafe (checked above)

        } else if
            let index: Int = (1..<dataSource.count)
                .first(where: { contentOffset < tabContentOffsets[$0] }) // Unsafe (checked above)
        {
            return contentOffset
                .linearInterpolation(
                    x1: tabContentOffsets[index-1], y1: dataSource[index-1], // Unsafe (checked above)
                    x2: tabContentOffsets[index], y2: dataSource[index] // Unsafe (checked above)
                )

        } else {
            // Clamping to max
            return dataSource[dataSource.count-1] // Unsafe (checked above)
        }
    }
}

nonisolated extension FloatingPoint {
    fileprivate func linearInterpolation(
        x1: Self,
        y1: Self,
        x2: Self,
        y2: Self
    ) -> Self {
        let denominator: Self = y2 - y1
        let numerator: Self = x2 - x1
        let interpolatedValue: Self = y1 + (denominator / numerator) * (self - x1)

        return interpolatedValue
    }
}
