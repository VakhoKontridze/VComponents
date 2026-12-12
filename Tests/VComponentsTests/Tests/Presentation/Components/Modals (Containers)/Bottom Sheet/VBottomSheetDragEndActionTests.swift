//
//  VBottomSheetDragEndActionTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

#if !(os(tvOS) || os(watchOS) || os(visionOS))

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct VBottomSheetDragEndActionTests {
    // MARK: Tests - High Velocity
    @Test(
        arguments: [
            (
                offset: CGFloat(400),
                velocity: CGFloat(-1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(300))
            ),
            (
                offset: CGFloat(400),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(500))
            ),
            (
                offset: CGFloat(600),
                velocity: CGFloat(-1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(500))
            ),
            (
                offset: CGFloat(600),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(700))
            ),
            (
                offset: CGFloat(750),
                velocity: CGFloat(-1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(700))
            ),
            (
                offset: CGFloat(750),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.dismiss)
            )
        ]
    )
    func snapsToNextHeightByRegionAndDirection(
        offset: CGFloat,
        velocity: CGFloat,
        expectedOutput: VBottomSheetDragEndAction?
    ) {
        let output: VBottomSheetDragEndAction? = .dragEndedHighVelocityDragEndAction(
            containerHeight: 800,
            heights: Self.heights,
            offset: offset,
            velocity: velocity
        )

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                offset: CGFloat(300),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(500))
            ),
            (
                offset: CGFloat(500),
                velocity: CGFloat(-1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(300))
            ),
            (
                offset: CGFloat(500.5),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(700))
            ),
            (
                offset: CGFloat(700),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(700))
            ),
            (
                offset: CGFloat(700.5),
                velocity: CGFloat(1_000),
                expectedOutput: VBottomSheetDragEndAction?.some(.dismiss)
            )
        ]
    )
    func includesUpperEdgeOfEachRegionInIt(
        offset: CGFloat,
        velocity: CGFloat,
        expectedOutput: VBottomSheetDragEndAction?
    ) {
        let output: VBottomSheetDragEndAction? = .dragEndedHighVelocityDragEndAction(
            containerHeight: 800,
            heights: Self.heights,
            offset: offset,
            velocity: velocity
        )

        #expect(output == expectedOutput)
    }

    @Test
    func givesNoActionForHighVelocityBeyondMaxHeight() {
        let output: VBottomSheetDragEndAction? = .dragEndedHighVelocityDragEndAction(
            containerHeight: 800,
            heights: Self.heights,
            offset: 200,
            velocity: -1_000
        )

        #expect(output == nil)
    }

    // MARK: Tests - Slow Drag - Dismiss
    @Test
    func dismissesOnceDraggedPastMinHeightByDismissDistance() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            offset: 710,
            offsetBeforeDrag: 700,
            translation: 10
        )

        #expect(output == .dismiss)
    }

    @Test
    func snapsBackWhenDraggedShortOfDismissDistance() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            offset: 709,
            offsetBeforeDrag: 700,
            translation: 9
        )

        #expect(output == .snap(700))
    }

    @Test
    func readsNegativeDismissDistanceAsItsMagnitude() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            swipeDismissDistance: -10,
            offset: 705,
            offsetBeforeDrag: 700,
            translation: 5
        )

        #expect(output == .snap(700))
    }

    @Test
    func neverDismissesWhenSwipeIsNotAllowed() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            canSwipeToDismiss: false,
            offset: 790,
            offsetBeforeDrag: 700,
            translation: 90
        )

        #expect(output == .snap(700))
    }

    @Test
    func neverDismissesOnUpwardDrag() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            offset: 760,
            offsetBeforeDrag: 800,
            translation: -40
        )

        #expect(output == .snap(700))
    }

    @Test
    func doesNotDismissWhenDragStartedAboveMinHeightAndStaysShort() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            offset: 650,
            offsetBeforeDrag: 500,
            translation: 150
        )

        #expect(output == .snap(700))
    }

    @Test
    func dismissesEvenWhenOffsetIsOutsideEveryRegion() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            offset: 200,
            offsetBeforeDrag: 700,
            translation: 20
        )

        #expect(output == .dismiss)
    }

    // MARK: Tests - Slow Drag - Snap
    @Test(
        arguments: [
            (
                offset: CGFloat(300),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(300))
            ),
            (
                offset: CGFloat(380),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(300))
            ),
            (
                offset: CGFloat(400),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(300))
            ),
            (
                offset: CGFloat(420),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(500))
            ),
            (
                offset: CGFloat(560),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(500))
            ),
            (
                offset: CGFloat(600),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(500))
            ),
            (
                offset: CGFloat(650),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(700))
            ),
            (
                offset: CGFloat(720),
                expectedOutput: VBottomSheetDragEndAction?.some(.snap(700))
            )
        ]
    )
    func snapsToNearestHeightWithTiesGoingToTheLargerOne(
        offset: CGFloat,
        expectedOutput: VBottomSheetDragEndAction?
    ) {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            canSwipeToDismiss: false,
            offset: offset,
            offsetBeforeDrag: offset,
            translation: 0
        )

        #expect(output == expectedOutput)
    }

    @Test
    func givesNoActionForSlowDragBeyondMaxHeight() {
        let output: VBottomSheetDragEndAction? = Self.slowDragEndAction(
            canSwipeToDismiss: false,
            offset: 200,
            offsetBeforeDrag: 300,
            translation: -100
        )

        #expect(output == nil)
    }

    // MARK: Helpers
    private static func slowDragEndAction(
        canSwipeToDismiss: Bool = true,
        swipeDismissDistance: CGFloat = 10,
        offset: CGFloat,
        offsetBeforeDrag: CGFloat,
        translation: CGFloat
    ) -> VBottomSheetDragEndAction? {
        .dragEndedDragEndAction(
            containerHeight: 800,
            heights: heights,
            canSwipeToDismiss: canSwipeToDismiss,
            swipeDismissDistance: swipeDismissDistance,
            offset: offset,
            offsetBeforeDrag: offsetBeforeDrag,
            translation: translation
        )
    }

    // MARK: Fixtures
    // In a container of `800`, offsets are `700` for min, `500` for ideal, and `300` for max
    private static let heights: VBottomSheetAppearance.Heights = .absolute(
        min: 100,
        ideal: 300,
        max: 500
    )
}

#endif
