//
//  VSideBarPresentationMathTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct VSideBarPresentationMathTests {
    // MARK: Tests - Swipe
    @Test(
        arguments: [
            (
                presentationEdge: Edge.leading,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: -10, height: -10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.leading,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: 0, height: 10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.leading,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: 10, height: -10),
                expectedOutput: false
            ),
            (
                presentationEdge: Edge.leading,
                layoutDirection: LayoutDirection.rightToLeft,
                translation: CGSize(width: -10, height: -10),
                expectedOutput: false
            ),
            (
                presentationEdge: Edge.leading,
                layoutDirection: LayoutDirection.rightToLeft,
                translation: CGSize(width: 10, height: -10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.trailing,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: 10, height: -10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.trailing,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: 0, height: 10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.trailing,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: -10, height: 10),
                expectedOutput: false
            ),
            (
                presentationEdge: Edge.trailing,
                layoutDirection: LayoutDirection.rightToLeft,
                translation: CGSize(width: -10, height: 10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.trailing,
                layoutDirection: LayoutDirection.rightToLeft,
                translation: CGSize(width: 10, height: 10),
                expectedOutput: false
            ),
            (
                presentationEdge: Edge.top,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: 10, height: -10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.top,
                layoutDirection: LayoutDirection.rightToLeft,
                translation: CGSize(width: -10, height: 10),
                expectedOutput: false
            ),
            (
                presentationEdge: Edge.bottom,
                layoutDirection: LayoutDirection.leftToRight,
                translation: CGSize(width: -10, height: 10),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.bottom,
                layoutDirection: LayoutDirection.rightToLeft,
                translation: CGSize(width: 10, height: -10),
                expectedOutput: false
            )
        ]
    )
    func acceptsOnlyDragTowardsPresentationEdge(
        presentationEdge: Edge,
        layoutDirection: LayoutDirection,
        translation: CGSize,
        expectedOutput: Bool
    ) {
        let math: VSideBarPresentationMath = .init(
            presentationEdge: presentationEdge,
            layoutDirection: layoutDirection
        )

        let output: Bool = math.isDraggedInCorrectDirection(translation: translation)

        #expect(output == expectedOutput)
    }

    @Test(
        arguments: [
            (
                presentationEdge: Edge.leading,
                translation: CGSize(width: -50, height: 5),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.trailing,
                translation: CGSize(width: 49, height: 500),
                expectedOutput: false
            ),
            (
                presentationEdge: Edge.top,
                translation: CGSize(width: 500, height: -30),
                expectedOutput: true
            ),
            (
                presentationEdge: Edge.bottom,
                translation: CGSize(width: 500, height: 29),
                expectedOutput: false
            )
        ]
    )
    func comparesDragDistanceAlongTheEdgeAxisWithItsDismissDistance(
        presentationEdge: Edge,
        translation: CGSize,
        expectedOutput: Bool
    ) {
        let math: VSideBarPresentationMath = .init(
            presentationEdge: presentationEdge,
            layoutDirection: .leftToRight
        )

        let output: Bool = math.didExceedSwipeDismissDistance(
            translation: translation,
            horizontalDistance: 50,
            verticalDistance: 30
        )

        #expect(output == expectedOutput)
    }

    // MARK: Tests - Offset
    @Test(
        arguments: [
            (
                presentationEdge: Edge.leading,
                expectedOutput: CGSize(width: -310, height: 0)
            ),
            (
                presentationEdge: Edge.trailing,
                expectedOutput: CGSize(width: 320, height: 0)
            ),
            (
                presentationEdge: Edge.top,
                expectedOutput: CGSize(width: 0, height: -430)
            ),
            (
                presentationEdge: Edge.bottom,
                expectedOutput: CGSize(width: 0, height: 440)
            )
        ]
    )
    func startsOutsideTheScreenBeyondSafeAreaAtPresentationEdge(
        presentationEdge: Edge,
        expectedOutput: CGSize
    ) {
        let math: VSideBarPresentationMath = .init(
            presentationEdge: presentationEdge,
            layoutDirection: .leftToRight
        )

        let output: CGSize = math.initialOffset(
            width: 300,
            height: 400,
            safeAreaInsets: EdgeInsets(
                top: 30,
                leading: 10,
                bottom: 40,
                trailing: 20
            )
        )

        #expect(output == expectedOutput)
    }
}
