//
//  VSliderValueMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents
import VCore

nonisolated struct VSliderValueMathTests {
    // MARK: Tests - Bound Progress
    @Test(
        arguments: [
            (
                value: 0.5,
                range: 0.0...1.0,
                step: Double?.none,
                expectedOutput: 0.5
            ),
            (
                value: 1.5,
                range: 0.0...1.0,
                step: Double?.none,
                expectedOutput: 1.0
            ),
            (
                value: -0.5,
                range: 0.0...1.0,
                step: Double?.none,
                expectedOutput: 0.0
            ),
            (
                value: 30.0,
                range: 0.0...100.0,
                step: Double?.some(25),
                expectedOutput: 25.0
            ),
            (
                value: 40.0,
                range: 0.0...100.0,
                step: Double?.some(25),
                expectedOutput: 50.0
            )
        ]
    )
    func clampsValueToRangeAndStep(
        value: Double,
        range: ClosedRange<Double>,
        step: Double?,
        expectedOutput: Double
    ) {
        let output: Double = VSliderValueMath.boundProgress(value, range: range, step: step)

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                value: Double.nan,
                range: 10.0...20.0
            ),
            (
                value: Double.infinity,
                range: 10.0...20.0
            ),
            (
                value: 15.0,
                range: 10.0...Double.infinity
            ),
            (
                value: 15.0,
                range: -Double.infinity...20.0
            ),
            (
                value: 15.0,
                range: 10.0...10.0
            )
        ]
    )
    func fallsBackToLowerBoundForUnusableValueOrRange(
        value: Double,
        range: ClosedRange<Double>
    ) {
        let output: Double = VSliderValueMath.boundProgress(value, range: range, step: nil)

        #expect(output == range.lowerBound)
    }

    // MARK: Tests - Drag
    @Test
    func mapsDragLocationToProgressAlongRange() {
        let math: VSliderValueMath = Self.makeMath()

        #expect(math.progress(dragLocation: CGPoint(x: 50, y: 0)) == 0.25)
        #expect(math.progress(dragLocation: CGPoint(x: 200, y: 0)) == 1)
    }

    @Test
    func addsLowerBoundOfRange() {
        let math: VSliderValueMath = Self.makeMath(range: 10...20)

        #expect(math.progress(dragLocation: CGPoint(x: 50, y: 0)) == 12.5)
    }

    @Test
    func clampsDragBeyondTheTrack() {
        let math: VSliderValueMath = Self.makeMath()

        #expect(math.progress(dragLocation: CGPoint(x: -20, y: 0)) == 0)
        #expect(math.progress(dragLocation: CGPoint(x: 300, y: 0)) == 1)
    }

    @Test
    func snapsProgressToStep() {
        let math: VSliderValueMath = Self.makeMath(
            range: 0...100,
            step: 25
        )

        #expect(math.progress(dragLocation: CGPoint(x: 60, y: 0)) == 25)
        #expect(math.progress(dragLocation: CGPoint(x: 80, y: 0)) == 50)
    }

    @Test
    func givesNoProgressForTrackWithoutLength() {
        let horizontal: VSliderValueMath = Self.makeMath(size: CGSize(width: 0, height: 20))
        let vertical: VSliderValueMath = Self.makeMath(
            size: CGSize(width: 20, height: 0),
            direction: .topToBottom
        )

        #expect(horizontal.progress(dragLocation: CGPoint(x: 50, y: 50)) == nil)
        #expect(vertical.progress(dragLocation: CGPoint(x: 50, y: 50)) == nil)
    }

    @Test(
        arguments: [
            (
                direction: LayoutDirectionOmni.leftToRight,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 0.25
            ),
            (
                direction: LayoutDirectionOmni.rightToLeft,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 0.75
            ),
            (
                direction: LayoutDirectionOmni.leftToRight,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 0.75
            ),
            (
                direction: LayoutDirectionOmni.rightToLeft,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 0.25
            )
        ]
    )
    func reversesHorizontalDragWhenExactlyOneOfDirectionAndLayoutIsReversed(
        direction: LayoutDirectionOmni,
        layoutDirection: LayoutDirection,
        expectedOutput: Double
    ) {
        let math: VSliderValueMath = Self.makeMath(
            direction: direction,
            layoutDirection: layoutDirection
        )

        let output: Double? = math.progress(dragLocation: CGPoint(x: 50, y: 150))

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                direction: LayoutDirectionOmni.topToBottom,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 0.25
            ),
            (
                direction: LayoutDirectionOmni.topToBottom,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 0.25
            ),
            (
                direction: LayoutDirectionOmni.bottomToTop,
                layoutDirection: LayoutDirection.leftToRight,
                expectedOutput: 0.75
            ),
            (
                direction: LayoutDirectionOmni.bottomToTop,
                layoutDirection: LayoutDirection.rightToLeft,
                expectedOutput: 0.75
            )
        ]
    )
    func readsVerticalDragFromYAndIgnoresLayoutDirection(
        direction: LayoutDirectionOmni,
        layoutDirection: LayoutDirection,
        expectedOutput: Double
    ) {
        let math: VSliderValueMath = Self.makeMath(
            size: CGSize(width: 20, height: 200),
            direction: direction,
            layoutDirection: layoutDirection
        )

        let output: Double? = math.progress(dragLocation: CGPoint(x: 150, y: 50))

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Layout
    @Test
    func scalesProgressWidthToTrackWidth() {
        let math: VSliderValueMath = Self.makeMath()

        #expect(math.progressWidth(progress: 0) == 0)
        #expect(math.progressWidth(progress: 0.25) == 50)
        #expect(math.progressWidth(progress: 1) == 200)
    }

    @Test
    func measuresProgressWidthFromLowerBound() {
        let math: VSliderValueMath = Self.makeMath(range: 10...20)

        #expect(math.progressWidth(progress: 15) == 100)
    }

    @Test
    func measuresProgressWidthAlongHeightForVerticalDirection() {
        let math: VSliderValueMath = Self.makeMath(
            size: CGSize(width: 20, height: 400),
            direction: .topToBottom
        )

        #expect(math.progressWidth(progress: 0.25) == 100)
    }

    @Test
    func givesZeroProgressWidthForEmptyOrNonFiniteRange() {
        let empty: VSliderValueMath = Self.makeMath(range: 5...5)
        let nonFinite: VSliderValueMath = Self.makeMath(range: -Double.infinity...Double.infinity)

        #expect(empty.progressWidth(progress: 5) == 0)
        #expect(nonFinite.progressWidth(progress: 0) == 0)
    }

    @Test
    func centersThumbOnProgressEdge() {
        let math: VSliderValueMath = Self.makeMath()

        #expect(math.thumbOffset(progress: 0.5) == 90)
    }

    @Test
    func centersThumbUsingItsHeightForVerticalDirection() {
        let math: VSliderValueMath = Self.makeMath(
            size: CGSize(width: 20, height: 200),
            thumbSize: CGSize(width: 20, height: 40),
            direction: .topToBottom
        )

        #expect(math.thumbOffset(progress: 0.5) == 80)
    }

    // MARK: Helpers
    private static func makeMath(
        range: ClosedRange<Double> = 0...1,
        step: Double? = nil,
        size: CGSize = CGSize(width: 200, height: 20),
        thumbSize: CGSize = CGSize(width: 20, height: 20),
        direction: LayoutDirectionOmni = .leftToRight,
        layoutDirection: LayoutDirection = .leftToRight
    ) -> VSliderValueMath {
        .init(
            range: range,
            step: step,
            size: size,
            thumbSize: thumbSize,
            direction: direction,
            layoutDirection: layoutDirection
        )
    }
}
