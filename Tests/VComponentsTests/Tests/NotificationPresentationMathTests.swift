//
//  NotificationPresentationMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct NotificationPresentationMathTests {
    // MARK: Tests - Swipe
    @Test(
        arguments: [
            (
                presentationEdge: VerticalEdge.top,
                translationHeight: CGFloat(-10),
                expectedOutput: true
            ),
            (
                presentationEdge: VerticalEdge.top,
                translationHeight: CGFloat(0),
                expectedOutput: true
            ),
            (
                presentationEdge: VerticalEdge.top,
                translationHeight: CGFloat(10),
                expectedOutput: false
            ),
            (
                presentationEdge: VerticalEdge.bottom,
                translationHeight: CGFloat(10),
                expectedOutput: true
            ),
            (
                presentationEdge: VerticalEdge.bottom,
                translationHeight: CGFloat(0),
                expectedOutput: true
            ),
            (
                presentationEdge: VerticalEdge.bottom,
                translationHeight: CGFloat(-10),
                expectedOutput: false
            )
        ]
    )
    func acceptsOnlyDragTowardsPresentationEdge(
        presentationEdge: VerticalEdge,
        translationHeight: CGFloat,
        expectedOutput: Bool
    ) {
        let math: NotificationPresentationMath = .init(presentationEdge: presentationEdge)

        let output: Bool = math.isDraggedInCorrectDirection(translationHeight: translationHeight)

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Offsets
    @Test
    func startsOutsideTheScreenAtPresentationEdge() {
        #expect(NotificationPresentationMath(presentationEdge: .top).initialOffset(height: 80) == -80)
        #expect(NotificationPresentationMath(presentationEdge: .bottom).initialOffset(height: 80) == 80)
    }

    @Test
    func presentsBelowTopSafeAreaAndMargin() {
        let output: CGFloat = NotificationPresentationMath(presentationEdge: .top).presentedOffset(
            safeAreaInsetTop: 47,
            safeAreaInsetBottom: 34,
            keyboardInset: 300,
            marginPresentedEdge: 10
        )

        #expect(output == 57)
    }

    @Test
    func presentsAboveBottomSafeAreaKeyboardAndMargin() {
        let output: CGFloat = NotificationPresentationMath(presentationEdge: .bottom).presentedOffset(
            safeAreaInsetTop: 47,
            safeAreaInsetBottom: 34,
            keyboardInset: 300,
            marginPresentedEdge: 10
        )

        #expect(output == -344)
    }
}
