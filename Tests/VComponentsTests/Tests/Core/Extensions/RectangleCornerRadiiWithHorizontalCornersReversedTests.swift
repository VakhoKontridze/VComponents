//
//  RectangleCornerRadiiWithHorizontalCornersReversedTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct RectangleCornerRadiiWithHorizontalCornersReversedTests {
    // MARK: Properties
    private let radii: RectangleCornerRadii = .init(
        topLeading: 1,
        bottomLeading: 2,
        bottomTrailing: 3,
        topTrailing: 4
    )

    // MARK: Tests
    @Test
    func mirrorsLeadingAndTrailingCorners() {
        let output: RectangleCornerRadii = radii.horizontalCornersReversed()

        #expect(
            output == RectangleCornerRadii(
                topLeading: 4,
                bottomLeading: 3,
                bottomTrailing: 2,
                topTrailing: 1
            )
        )
    }

    @Test
    func keepsCornersWhenConditionIsFalse() {
        let output: RectangleCornerRadii = radii.horizontalCornersReversed(if: false)

        #expect(output == radii)
    }

    @Test
    func undoesItselfWhenAppliedTwice() {
        let output: RectangleCornerRadii = radii
            .horizontalCornersReversed()
            .horizontalCornersReversed()

        #expect(output == radii)
    }
}
