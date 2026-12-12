//
//  VRangeSliderValueMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import VCore

@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
nonisolated struct VRangeSliderValueMath {
    // MARK: Properties
    let range: ClosedRange<Double>
    let difference: Double
    let step: Double?

    let size: CGSize
    let thumbSize: CGSize

    let direction: LayoutDirectionOmni
    let layoutDirection: LayoutDirection

    // MARK: Initializers
    init(
        range: ClosedRange<Double>,
        difference: Double,
        step: Double?,
        size: CGSize,
        thumbSize: CGSize,
        direction: LayoutDirectionOmni,
        layoutDirection: LayoutDirection
    ) {
        self.range = range
        self.difference = max(0, difference) // Negative difference acts as `0`, as thumbs can't cross
        self.step = step.map { abs($0) } // Negative step makes the same grid, but rounds limits past the other thumb
        self.size = size
        self.thumbSize = thumbSize
        self.direction = direction
        self.layoutDirection = layoutDirection
    }

    // MARK: Bound Progress
    static func boundProgress(
        lower: Double,
        upper: Double,
        range: ClosedRange<Double>
    ) -> ClosedRange<Double> {
        guard
            lower.isFinite,
            upper.isFinite,
            range.lowerBound.isFinite,
            range.upperBound.isFinite,
            range.upperBound > range.lowerBound
        else {
            return range
        }

        return ClosedRange( // Step rounding is left to dragging, as rounding both bounds here can collapse their difference
            lower: lower.clamped(to: range),
            upper: upper.clamped(to: range)
        )
    }

    // MARK: Drag
    func progress(
        dragLocation: CGPoint,
        thumb: VRangeSliderThumb,
        currentProgress: ClosedRange<Double>
    ) -> Double? {
        let dragValue: Double = dragLocation.coordinate(isX: direction.isHorizontal)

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
        let ratio: Double = (dragValue / width).invertedFromMax(1, if: isReversed)

        var progress: Double = range.lowerBound + ratio * range.boundRange

        switch thumb {
        case .low:
            let maxProgress: Double = min(
                (currentProgress.upperBound - difference)
                    .roundedDownWithStep(step, base: range.lowerBound),
                range.upperBound
            )

            progress.clamp(
                min: range.lowerBound,
                max: max(maxProgress, range.lowerBound), // Guards against an inverted clamping range
                step: step
            )

        case .high:
            let minProgress: Double = max(
                (currentProgress.lowerBound + difference)
                    .roundedUpWithStep(step, base: range.lowerBound),
                range.lowerBound
            )

            progress.clamp(
                min: min(minProgress, range.upperBound), // Guards against an inverted clamping range
                max: range.upperBound,
                step: step
            )
        }

        return progress
    }

    // MARK: Layout
    func progressWidth(
        thumb: VRangeSliderThumb,
        progress: ClosedRange<Double>
    ) -> CGFloat {
        let value: CGFloat = {
            switch thumb {
            case .low: progress.lowerBound - range.lowerBound
            case .high: progress.upperBound - range.lowerBound
            }
        }()

        guard let boundRange: Double = range.boundRange.nonZero else {
            return 0
        }

        let width: CGFloat = size.dimension(isWidth: direction.isHorizontal)

        let progressWidth: CGFloat = {
            switch thumb {
            case .low: (value / boundRange) * width
            case .high: ((boundRange - value) / boundRange) * width
            }
        }()

        guard progressWidth.isFinite else { return 0 } // Guards against a non-finite `range`

        return progressWidth
    }

    func thumbOffset(
        thumb: VRangeSliderThumb,
        progress: ClosedRange<Double>
    ) -> CGFloat {
        let progressWidth: CGFloat = progressWidth(thumb: thumb, progress: progress)

        guard
            let thumbWidth: CGFloat = thumbSize
                .dimension(isWidth: direction.isHorizontal)
                .nonZero
        else {
            return 0
        }

        let width: CGFloat = size.dimension(isWidth: direction.isHorizontal)

        switch thumb {
        case .low: return progressWidth - thumbWidth / 2
        case .high: return width - progressWidth - thumbWidth / 2
        }
    }
}

nonisolated extension Double {
    // `base` anchors the step grid to `range.lowerBound`, matching `clamped(to:step:)`
    fileprivate func roundedUpWithStep(_ step: Double?, base: Double) -> Double {
        guard let step else { return self }

        let roundedValue: Double = base + ceil((self - base) / step) * step

        return roundedValue
    }

    fileprivate func roundedDownWithStep(_ step: Double?, base: Double) -> Double {
        guard let step else { return self }

        let roundedValue: Double = base + floor((self - base) / step) * step

        return roundedValue
    }
}
