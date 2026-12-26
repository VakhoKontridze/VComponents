//
//  VBottomSheetAppearanceHeightsTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

#if !(os(tvOS) || os(watchOS) || os(visionOS))

import SwiftUI
import Testing
@testable import VComponents
import VCore

nonisolated struct VBottomSheetAppearanceHeightsTests {
    // MARK: Tests - Offsets
    @Test
    func offsetsAreContainerHeightMinusAbsoluteHeight() {
        let heights: VBottomSheetAppearance.Heights = .absolute(
            min: 100,
            ideal: 300,
            max: 500
        )

        #expect(heights.minOffset(containerHeight: 800) == 700)
        #expect(heights.idealOffset(containerHeight: 800) == 500)
        #expect(heights.maxOffset(containerHeight: 800) == 300)
        #expect(heights.hiddenOffset(containerHeight: 800) == 800)
    }

    @Test
    func offsetsMixAbsoluteAndFractionHeights() {
        let heights: VBottomSheetAppearance.Heights = .init(
            min: .absolute(100),
            ideal: .fraction(0.5),
            max: .fraction(0.75)
        )

        #expect(heights.minOffset(containerHeight: 800) == 700)
        #expect(heights.idealOffset(containerHeight: 800) == 400)
        #expect(heights.maxOffset(containerHeight: 800) == 200)
    }

    // MARK: Tests - Flags
    @Test
    func isFixedWhenAllHeightsResolveToTheSameValue() {
        let absolute: VBottomSheetAppearance.Heights = .absolute(300)
        let mixed: VBottomSheetAppearance.Heights = .init(
            min: .absolute(400),
            ideal: .fraction(0.5),
            max: .absolute(400)
        )

        #expect(absolute.isFixed(containerHeight: 800))
        #expect(!absolute.isResizable(containerHeight: 800))

        #expect(mixed.isFixed(containerHeight: 800))
        #expect(!mixed.isResizable(containerHeight: 800))
    }

    @Test(
        arguments: [
            VBottomSheetAppearance.Heights.absolute(min: 100, ideal: 300, max: 500),
            VBottomSheetAppearance.Heights.absolute(min: 100, ideal: 100, max: 500),
            VBottomSheetAppearance.Heights.absolute(min: 100, ideal: 500, max: 500),
            VBottomSheetAppearance.Heights(
                min: .absolute(400),
                ideal: .fraction(0.25),
                max: .absolute(400)
            )
        ]
    )
    func isResizableWhenAnyHeightDiffers(heights: VBottomSheetAppearance.Heights) {
        #expect(heights.isResizable(containerHeight: 800))
        #expect(!heights.isFixed(containerHeight: 800))
    }

    // MARK: Tests - Value Fixing
    @Test
    func keepsOrderedHeightsUnchanged() {
        let heights: VBottomSheetAppearance.Heights = .absolute(
            min: 100,
            ideal: 300,
            max: 500
        )

        #expect(heights.withFixedValues(containerHeight: 800) == heights)
    }

    @Test
    func clampsIdealToMax() {
        let heights: VBottomSheetAppearance.Heights = .absolute(
            min: 100,
            ideal: 600,
            max: 400
        )

        let output: VBottomSheetAppearance.Heights = heights.withFixedValues(containerHeight: 800)

        #expect(output == .absolute(min: 100, ideal: 400, max: 400))
    }

    @Test
    func clampsMinToIdealAfterIdealIsClampedToMax() {
        let heights: VBottomSheetAppearance.Heights = .absolute(
            min: 600,
            ideal: 500,
            max: 400
        )

        let output: VBottomSheetAppearance.Heights = heights.withFixedValues(containerHeight: 800)

        #expect(output == .absolute(400))
    }

    @Test
    func comparesFractionsAgainstContainerButKeepsTheirMeasurement() {
        let heights: VBottomSheetAppearance.Heights = .init(
            min: .fraction(0.9),
            ideal: .absolute(300),
            max: .fraction(0.5)
        )

        let output: VBottomSheetAppearance.Heights = heights.withFixedValues(containerHeight: 800)

        #expect(
            output == VBottomSheetAppearance.Heights(
                min: .absolute(300),
                ideal: .absolute(300),
                max: .fraction(0.5)
            )
        )
    }

    // MARK: Tests - Dragged Offset
    @Test(
        arguments: [
            (
                newOffset: CGFloat(200),
                canSwipeToDismiss: true,
                expectedOutput: CGFloat(300)
            ),
            (
                newOffset: CGFloat(300),
                canSwipeToDismiss: true,
                expectedOutput: CGFloat(300)
            ),
            (
                newOffset: CGFloat(500),
                canSwipeToDismiss: true,
                expectedOutput: CGFloat(500)
            ),
            (
                newOffset: CGFloat(500),
                canSwipeToDismiss: false,
                expectedOutput: CGFloat(500)
            ),
            (
                newOffset: CGFloat(750),
                canSwipeToDismiss: true,
                expectedOutput: CGFloat(750)
            ),
            (
                newOffset: CGFloat(750),
                canSwipeToDismiss: false,
                expectedOutput: CGFloat(700)
            ),
            (
                newOffset: CGFloat(700),
                canSwipeToDismiss: false,
                expectedOutput: CGFloat(700)
            )
        ]
    )
    func followsDragBetweenMaxAndMinAndOverMinOnlyWhenSwipeIsAllowed(
        newOffset: CGFloat,
        canSwipeToDismiss: Bool,
        expectedOutput: CGFloat
    ) {
        let heights: VBottomSheetAppearance.Heights = .absolute(
            min: 100,
            ideal: 300,
            max: 500
        )

        let output: CGFloat = heights.draggedOffset(
            newOffset,
            containerHeight: 800,
            canSwipeToDismiss: canSwipeToDismiss
        )

        #expect(output == expectedOutput)
    }
}

#endif
