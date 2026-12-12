//
//  VSliderValueMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import VCore

nonisolated struct VSliderValueMath {
    // MARK: Properties
    let range: ClosedRange<Double>
    let step: Double?

    let size: CGSize
    let thumbSize: CGSize

    let direction: LayoutDirectionOmni
    let layoutDirection: LayoutDirection

    // MARK: Bound Progress
    static func boundProgress(
        _ value: Double,
        range: ClosedRange<Double>,
        step: Double?
    ) -> Double {
        guard
            value.isFinite,
            range.lowerBound.isFinite,
            range.upperBound.isFinite,
            range.upperBound > range.lowerBound
        else {
            return range.lowerBound
        }

        return value.clamped(to: range, step: step)
    }

    // MARK: Drag
    func progress(dragLocation: CGPoint) -> Double? {
        let value: Double = dragLocation.coordinate(isX: direction.isHorizontal)

        guard
            let width: CGFloat = size
                .dimension(isWidth: direction.isHorizontal)
                .nonZero
        else {
            return nil
        }

        // Drag coordinates are physical, and only horizontal directions mirror in RTL
        let isReversed: Bool =
            direction.isReversed !=
            (direction.isHorizontal && layoutDirection.isReversed)

        // Ratio is inverted, as inverting value breaks a non-zero `range.lowerBound`
        let ratio: Double = (value / width).invertedFromMax(1, if: isReversed)

        return (ratio * range.boundRange + range.lowerBound)
            .clamped(to: range, step: step)
    }

    // MARK: Layout
    func progressWidth(progress: Double) -> CGFloat {
        let offsetProgress: CGFloat = progress - range.lowerBound

        guard let boundRange: Double = range.boundRange.nonZero else {
            return 0
        }

        let width: CGFloat = size.dimension(isWidth: direction.isHorizontal)

        let value: CGFloat = (offsetProgress / boundRange) * width
        guard value.isFinite else { return 0 } // Guards against a non-finite `range`

        return value
    }

    func thumbOffset(progress: Double) -> CGFloat {
        let thumbWidth: CGFloat = thumbSize.dimension(isWidth: direction.isHorizontal)

        return progressWidth(progress: progress) - thumbWidth/2
    }
}
