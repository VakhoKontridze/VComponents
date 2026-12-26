//
//  RectangleCornerRadiiCornersAdjustedForDirectionTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents
import VCore

nonisolated struct RectangleCornerRadiiCornersAdjustedForDirectionTests {
    // MARK: Properties
    private let radii: RectangleCornerRadii = .init(
        topLeading: 1,
        bottomLeading: 2,
        bottomTrailing: 3,
        topTrailing: 4
    )

    // MARK: Tests
    @Test(
        arguments: [
            (
                direction: LayoutDirectionOmni.leftToRight,
                expectedOutput: RectangleCornerRadii(
                    topLeading: 1,
                    bottomLeading: 2,
                    bottomTrailing: 3,
                    topTrailing: 4
                )
            ),
            (
                direction: LayoutDirectionOmni.rightToLeft,
                expectedOutput: RectangleCornerRadii(
                    topLeading: 4,
                    bottomLeading: 3,
                    bottomTrailing: 2,
                    topTrailing: 1
                )
            ),
            (
                direction: LayoutDirectionOmni.topToBottom,
                expectedOutput: RectangleCornerRadii(
                    topLeading: 2,
                    bottomLeading: 3,
                    bottomTrailing: 4,
                    topTrailing: 1
                )
            ),
            (
                direction: LayoutDirectionOmni.bottomToTop,
                expectedOutput: RectangleCornerRadii(
                    topLeading: 4,
                    bottomLeading: 1,
                    bottomTrailing: 2,
                    topTrailing: 3
                )
            )
        ]
    )
    func rotatesCornersForDirection(
        direction: LayoutDirectionOmni,
        expectedOutput: RectangleCornerRadii
    ) {
        let output: RectangleCornerRadii = radii.cornersAdjustedForDirection(direction)

        #expect(output == expectedOutput)
    }

    @Test
    func undoesTopToBottomWithBottomToTop() {
        let output: RectangleCornerRadii = radii
            .cornersAdjustedForDirection(.topToBottom)
            .cornersAdjustedForDirection(.bottomToTop)

        #expect(output == radii)
    }
}
