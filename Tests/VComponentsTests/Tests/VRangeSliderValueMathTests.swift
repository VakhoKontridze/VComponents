//
//  VRangeSliderValueMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

#if !(os(tvOS) || os(watchOS) || os(visionOS))

import SwiftUI
import Testing
@testable import VComponents
import VCore

nonisolated struct VRangeSliderValueMathTests {
    // MARK: Tests - Bound Progress
    @Test
    func clampsEachBoundToRange() {
        let output: ClosedRange<Double> = VRangeSliderValueMath.boundProgress(
            lower: -5,
            upper: 150,
            range: 0...100
        )

        #expect(output == 0...100)
    }

    @Test
    func keepsBoundsInsideRange() {
        let output: ClosedRange<Double> = VRangeSliderValueMath.boundProgress(
            lower: 20,
            upper: 80,
            range: 0...100
        )

        #expect(output == 20...80)
    }

    @Test(
        arguments: [
            (
                lower: Double.nan,
                upper: 80.0,
                range: 0.0...100.0
            ),
            (
                lower: 20.0,
                upper: Double.infinity,
                range: 0.0...100.0
            ),
            (
                lower: 20.0,
                upper: 80.0,
                range: 0.0...Double.infinity
            ),
            (
                lower: 20.0,
                upper: 80.0,
                range: -Double.infinity...100.0
            ),
            (
                lower: 20.0,
                upper: 80.0,
                range: 50.0...50.0
            )
        ]
    )
    func fallsBackToWholeRangeForUnusableValueOrRange(
        lower: Double,
        upper: Double,
        range: ClosedRange<Double>
    ) {
        let output: ClosedRange<Double> = VRangeSliderValueMath.boundProgress(
            lower: lower,
            upper: upper,
            range: range
        )

        #expect(output == range)
    }

    // MARK: Tests - Drag - Limits
    @Test(
        arguments: [
            (
                thumb: VRangeSliderThumb.low,
                x: CGFloat(10),
                expectedOutput: 10.0
            ),
            (
                thumb: VRangeSliderThumb.low,
                x: CGFloat(90),
                expectedOutput: 50.0
            ),
            (
                thumb: VRangeSliderThumb.low,
                x: CGFloat(-10),
                expectedOutput: 0.0
            ),
            (
                thumb: VRangeSliderThumb.high,
                x: CGFloat(90),
                expectedOutput: 90.0
            ),
            (
                thumb: VRangeSliderThumb.high,
                x: CGFloat(10),
                expectedOutput: 50.0
            ),
            (
                thumb: VRangeSliderThumb.high,
                x: CGFloat(120),
                expectedOutput: 100.0
            )
        ]
    )
    func keepsThumbsApartByDifferenceAndInsideRange(
        thumb: VRangeSliderThumb,
        x: CGFloat,
        expectedOutput: Double
    ) {
        let math: VRangeSliderValueMath = Self.makeMath(difference: 25)

        let output: Double? = math.progress(
            dragLocation: CGPoint(
                x: x,
                y: 0
            ),
            thumb: thumb,
            currentProgress: 25...75
        )

        #expect(output == expectedOutput)
    }

    @Test
    func keepsLowThumbAtLowerBoundWhenDifferenceExceedsHighThumb() {
        let math: VRangeSliderValueMath = Self.makeMath(difference: 25)

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 50, y: 0),
            thumb: .low,
            currentProgress: 0...10
        )

        #expect(output == 0)
    }

    @Test
    func keepsHighThumbAtUpperBoundWhenDifferenceExceedsLowThumb() {
        let math: VRangeSliderValueMath = Self.makeMath(difference: 25)

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 10, y: 0),
            thumb: .high,
            currentProgress: 90...100
        )

        #expect(output == 100)
    }

    @Test(
        arguments: [
            (
                thumb: VRangeSliderThumb.low,
                x: CGFloat(90),
                expectedOutput: 75.0
            ),
            (
                thumb: VRangeSliderThumb.high,
                x: CGFloat(10),
                expectedOutput: 25.0
            )
        ]
    )
    func keepsThumbsFromCrossingForNegativeDifference(
        thumb: VRangeSliderThumb,
        x: CGFloat,
        expectedOutput: Double
    ) {
        let math: VRangeSliderValueMath = Self.makeMath(difference: -25)

        let output: Double? = math.progress(
            dragLocation: CGPoint(
                x: x,
                y: 0
            ),
            thumb: thumb,
            currentProgress: 25...75
        )

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Drag - Step
    @Test(
        arguments: [
            (
                thumb: VRangeSliderThumb.low,
                x: CGFloat(90),
                expectedOutput: 70.0
            ),
            (
                thumb: VRangeSliderThumb.high,
                x: CGFloat(10),
                expectedOutput: 30.0
            )
        ]
    )
    func keepsThumbsFromCrossingForNegativeStep(
        thumb: VRangeSliderThumb,
        x: CGFloat,
        expectedOutput: Double
    ) {
        let math: VRangeSliderValueMath = Self.makeMath(
            difference: 0,
            step: -10
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(
                x: x,
                y: 0
            ),
            thumb: thumb,
            currentProgress: 25...75
        )

        #expect(output == expectedOutput)
    }

    @Test
    func roundsLowThumbLimitDownToStep() {
        let math: VRangeSliderValueMath = Self.makeMath(
            difference: 25,
            step: 10
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 55, y: 0),
            thumb: .low,
            currentProgress: 20...80
        )

        #expect(output == 50)
    }

    @Test
    func roundsHighThumbLimitUpToStep() {
        let math: VRangeSliderValueMath = Self.makeMath(
            difference: 25,
            step: 10
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 30, y: 0),
            thumb: .high,
            currentProgress: 20...80
        )

        #expect(output == 50)
    }

    @Test
    func anchorsStepGridToLowerBoundOfRange() {
        let math: VRangeSliderValueMath = Self.makeMath(
            range: 5...105,
            difference: 25,
            step: 10
        )

        let low: Double? = math.progress(
            dragLocation: CGPoint(x: 100, y: 0),
            thumb: .low,
            currentProgress: 25...85
        )

        let high: Double? = math.progress(
            dragLocation: CGPoint.zero,
            thumb: .high,
            currentProgress: 25...85
        )

        #expect(low == 55)
        #expect(high == 55)
    }

    @Test
    func snapsDraggedValueToStep() {
        let math: VRangeSliderValueMath = Self.makeMath(
            difference: 0,
            step: 10
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 37, y: 0),
            thumb: .low,
            currentProgress: 0...100
        )

        #expect(output == 40)
    }

    // MARK: Tests - Drag - Direction
    @Test(
        arguments: [
            (
                direction: LayoutDirectionOmni.leftToRight,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 40.0
            ),
            (
                direction: LayoutDirectionOmni.rightToLeft,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 60.0
            ),
            (
                direction: LayoutDirectionOmni.leftToRight,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 60.0
            ),
            (
                direction: LayoutDirectionOmni.rightToLeft,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 40.0
            )
        ]
    )
    func reversesHorizontalDragWhenExactlyOneOfDirectionAndLayoutIsReversed(
        direction: LayoutDirectionOmni,
        layoutDirection: LayoutDirection,
        expectedOutput: Double
    ) {
        let math: VRangeSliderValueMath = Self.makeMath(
            difference: 10,
            direction: direction,
            layoutDirection: layoutDirection
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 40, y: 150),
            thumb: .low,
            currentProgress: 20...80
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                direction: LayoutDirectionOmni.topToBottom,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 40.0
            ),
            (
                direction: LayoutDirectionOmni.topToBottom,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 40.0
            ),
            (
                direction: LayoutDirectionOmni.bottomToTop,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 60.0
            ),
            (
                direction: LayoutDirectionOmni.bottomToTop,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 60.0
            )
        ]
    )
    func readsVerticalDragFromYAndIgnoresLayoutDirection(
        direction: LayoutDirectionOmni,
        layoutDirection: LayoutDirection,
        expectedOutput: Double
    ) {
        let math: VRangeSliderValueMath = Self.makeMath(
            size: CGSize(width: 20, height: 100),
            difference: 10,
            direction: direction,
            layoutDirection: layoutDirection
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 150, y: 40),
            thumb: .low,
            currentProgress: 20...80
        )

        #expect(output == expectedOutput)
    }

    @Test
    func givesNoProgressForTrackWithoutLength() {
        let math: VRangeSliderValueMath = Self.makeMath(
            size: CGSize(width: 0, height: 20),
            difference: 10
        )

        let output: Double? = math.progress(
            dragLocation: CGPoint(x: 40, y: 0),
            thumb: .low,
            currentProgress: 20...80
        )

        #expect(output == nil)
    }

    // MARK: Tests - Layout
    @Test
    func measuresProgressWidthFromEachEnd() {
        let math: VRangeSliderValueMath = Self.makeMath(
            range: 10...20,
            size: CGSize(width: 200, height: 20),
            difference: 1
        )

        #expect(math.progressWidth(thumb: .low, progress: 12...15) == 40)
        #expect(math.progressWidth(thumb: .high, progress: 12...15) == 100)
    }

    @Test
    func measuresProgressWidthAlongHeightForVerticalDirection() {
        let math: VRangeSliderValueMath = Self.makeMath(
            size: CGSize(width: 20, height: 400),
            difference: 10,
            direction: .topToBottom
        )

        #expect(math.progressWidth(thumb: .low, progress: 25...75) == 100)
        #expect(math.progressWidth(thumb: .high, progress: 25...75) == 100)
    }

    @Test
    func givesZeroProgressWidthForEmptyOrNonFiniteRange() {
        let empty: VRangeSliderValueMath = Self.makeMath(range: 5...5, difference: 0)
        let nonFinite: VRangeSliderValueMath = Self.makeMath(
            range: -Double.infinity...Double.infinity,
            difference: 0
        )

        #expect(empty.progressWidth(thumb: .low, progress: 5...5) == 0)
        #expect(nonFinite.progressWidth(thumb: .high, progress: 0...1) == 0)
    }

    @Test
    func centersEachThumbOnItsProgressEdge() {
        let math: VRangeSliderValueMath = Self.makeMath(difference: 10)

        #expect(math.thumbOffset(thumb: .low, progress: 20...70) == 10)
        #expect(math.thumbOffset(thumb: .high, progress: 20...70) == 60)
    }

    @Test
    func givesZeroThumbOffsetForThumbWithoutWidth() {
        let math: VRangeSliderValueMath = Self.makeMath(
            thumbSize: CGSize(width: 0, height: 20),
            difference: 10
        )

        #expect(math.thumbOffset(thumb: .low, progress: 25...75) == 0)
        #expect(math.thumbOffset(thumb: .high, progress: 25...75) == 0)
    }

    // MARK: Helpers
    private static func makeMath(
        range: ClosedRange<Double> = 0...100,
        size: CGSize = CGSize(width: 100, height: 20),
        thumbSize: CGSize = CGSize(width: 20, height: 20),
        difference: Double,
        step: Double? = nil,
        direction: LayoutDirectionOmni = .leftToRight,
        layoutDirection: LayoutDirection = .leftToRight
    ) -> VRangeSliderValueMath {
        .init(
            range: range,
            difference: difference,
            step: step,
            size: size,
            thumbSize: thumbSize,
            direction: direction,
            layoutDirection: layoutDirection
        )
    }
}

#endif
