//
//  VCompactPageIndicatorGeometryTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents
import VCore

struct VCompactPageIndicatorGeometryTests {
    // MARK: Tests - Region
    @Test(
        arguments: [
            (
                current: 0,
                expectedRegion: VCompactPageIndicatorGeometry.Region.start
            ),
            (
                current: 3,
                expectedRegion: VCompactPageIndicatorGeometry.Region.start
            ),
            (
                current: 4,
                expectedRegion: VCompactPageIndicatorGeometry.Region.center
            ),
            (
                current: 5,
                expectedRegion: VCompactPageIndicatorGeometry.Region.center
            ),
            (
                current: 6,
                expectedRegion: VCompactPageIndicatorGeometry.Region.end
            ),
            (
                current: 9,
                expectedRegion: VCompactPageIndicatorGeometry.Region.end
            )
        ]
    )
    func splitsPagesIntoStartCenterAndEnd(
        current: Int,
        expectedRegion: VCompactPageIndicatorGeometry.Region
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: current)

        #expect(geometry.region == expectedRegion)
    }

    // MARK: Tests - Widths
    @Test
    func sumsDotsAndSpacingsForVisibleAndTotalWidths() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 0)

        #expect(geometry.visibleWidth == 104)
        #expect(geometry.totalWidth == 152)
    }

    // MARK: Tests - Offset
    @Test(
        arguments: [
            (
                current: 0,
                expectedOffset: CGFloat(24)
            ),
            (
                current: 3,
                expectedOffset: CGFloat(24)
            ),
            (
                current: 4,
                expectedOffset: CGFloat(8)
            ),
            (
                current: 5,
                expectedOffset: CGFloat(-8)
            ),
            (
                current: 6,
                expectedOffset: CGFloat(-24)
            ),
            (
                current: 9,
                expectedOffset: CGFloat(-24)
            )
        ]
    )
    func slidesTheVisibleWindowAlongWithTheCurrentPage(
        current: Int,
        expectedOffset: CGFloat
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: current)

        #expect(geometry.offset == expectedOffset)
    }

    @Test(
        arguments: [
            (
                current: 0,
                expectedOffset: CGFloat(-24)
            ),
            (
                current: 4,
                expectedOffset: CGFloat(-8)
            ),
            (
                current: 9,
                expectedOffset: CGFloat(24)
            )
        ]
    )
    func flipsOffsetSignForReversedDirections(
        current: Int,
        expectedOffset: CGFloat
    ) {
        let rightToLeft: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: current,
            direction: .rightToLeft
        )

        let bottomToTop: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: current,
            direction: .bottomToTop
        )

        #expect(rightToLeft.offset == expectedOffset)
        #expect(bottomToTop.offset == expectedOffset)
    }

    @Test
    func keepsOffsetSignForTopToBottom() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 0,
            direction: .topToBottom
        )

        #expect(geometry.offset == 24)
    }

    // MARK: Tests - Scale
    @Test
    func scalesCenterEdgesAsDocumented() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 4)

        #expect(Self.scales(geometry) == [1, 0.5, 0.75, 1, 1, 1, 0.75, 0.5, 1, 1])
    }

    @Test
    func scalesOnlyTheEndSideOfTheWindowAtStart() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 0)

        #expect(Self.scales(geometry) == [1, 1, 1, 1, 1, 0.75, 0.5, 1, 1, 1])
    }

    @Test
    func scalesOnlyTheStartSideOfTheWindowAtEnd() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 9)

        #expect(Self.scales(geometry) == [1, 1, 1, 0.5, 0.75, 1, 1, 1, 1, 1])
    }

    @Test(
        arguments: [
            0,
            4,
            9
        ]
    )
    func scalesTheOutermostDotByEdgeDotScaleInEveryRegion(current: Int) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: current,
            edgeDotScale: 0.25
        )

        let scales: [CGFloat] = Self.scales(geometry)

        #expect(scales.min() == 0.25)
    }

    @Test
    func scalesStartEdgeDotsByEdgeDotScaleLikeCenterAndEndOnes() {
        let start: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 0, edgeDotScale: 0.25)
        let center: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 4, edgeDotScale: 0.25)
        let end: VCompactPageIndicatorGeometry = Self.makeGeometry(current: 9, edgeDotScale: 0.25)

        #expect(Self.scales(start) == [1, 1, 1, 1, 1, 0.625, 0.25, 1, 1, 1])
        #expect(Self.scales(center) == [1, 0.25, 0.625, 1, 1, 1, 0.625, 0.25, 1, 1])
        #expect(Self.scales(end) == [1, 1, 1, 0.25, 0.625, 1, 1, 1, 1, 1])
    }

    @Test
    func scalesEdgeDotsEvenlyFromEdgeDotScaleUpToFullSize() {
        let start: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 0,
            total: 20,
            visible: 9,
            edgeDotScale: 0.25
        )

        let center: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 10,
            total: 20,
            visible: 9,
            edgeDotScale: 0.25
        )

        let end: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 19,
            total: 20,
            visible: 9,
            edgeDotScale: 0.25
        )

        #expect(Self.scales(start) == Self.ones(6) + [0.75, 0.5, 0.25] + Self.ones(11))
        #expect(Self.scales(center) == Self.ones(6) + [0.25, 0.5, 0.75, 1, 1, 1, 0.75, 0.5, 0.25] + Self.ones(5))
        #expect(Self.scales(end) == Self.ones(11) + [0.25, 0.5, 0.75] + Self.ones(6))
    }

    @Test(
        arguments: [
            (
                center: 5,
                edgeDotScale: CGFloat(0),
                expectedWindow: [0, 1, 1, 1, 1, 1, 0]
            ),
            (
                center: 5,
                edgeDotScale: CGFloat(0.5),
                expectedWindow: [0.5, 1, 1, 1, 1, 1, 0.5]
            ),
            (
                center: 5,
                edgeDotScale: CGFloat(1),
                expectedWindow: [1, 1, 1, 1, 1, 1, 1]
            ),
            (
                center: 3,
                edgeDotScale: CGFloat(0),
                expectedWindow: [0, 0.5, 1, 1, 1, 0.5, 0]
            ),
            (
                center: 3,
                edgeDotScale: CGFloat(0.5),
                expectedWindow: [0.5, 0.75, 1, 1, 1, 0.75, 0.5]
            ),
            (
                center: 3,
                edgeDotScale: CGFloat(1),
                expectedWindow: [1, 1, 1, 1, 1, 1, 1]
            ),
            (
                center: 1,
                edgeDotScale: CGFloat(0),
                expectedWindow: [0, 0.333333, 0.666667, 1, 0.666667, 0.333333, 0]
            ),
            (
                center: 1,
                edgeDotScale: CGFloat(0.5),
                expectedWindow: [0.5, 0.666667, 0.833333, 1, 0.833333, 0.666667, 0.5]
            ),
            (
                center: 1,
                edgeDotScale: CGFloat(1),
                expectedWindow: [1, 1, 1, 1, 1, 1, 1]
            )
        ]
    )
    func scalesTheVisibleWindowAroundTheCurrentPageForAnyCenterDots(
        center: Int,
        edgeDotScale: CGFloat,
        expectedWindow: [CGFloat]
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 10,
            total: 20,
            visible: 7,
            center: center,
            edgeDotScale: edgeDotScale
        )

        let output: [CGFloat] = Self.scales(geometry)
        let expectedOutput: [CGFloat] = Self.ones(7) + expectedWindow + Self.ones(6)

        #expect(output.count == expectedOutput.count)
        #expect(zip(output, expectedOutput).allSatisfy { abs($0 - $1) < 0.000001 })
    }

    @Test
    func reachesFullSizeAtTheInnermostEdgeDotWhenEdgeDotScaleIsZero() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 4,
            edgeDotScale: 0
        )

        #expect(Self.scales(geometry) == [1, 0, 0.5, 1, 1, 1, 0.5, 0, 1, 1])
    }

    @Test
    func keepsEveryDotFullSizeWhenEdgeDotScaleIsOne() {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 4,
            edgeDotScale: 1
        )

        #expect(Self.scales(geometry) == Self.ones(10))
    }

    // MARK: Tests - Current
    @Test(
        arguments: [
            (current: -5, nearestCurrent: 0),
            (current: -1, nearestCurrent: 0),
            (current: 10, nearestCurrent: 9),
            (current: 14, nearestCurrent: 9)
        ]
    )
    func drawsCurrentOutOfBoundsAsTheNearestPage(
        current: Int,
        nearestCurrent: Int
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: current)
        let nearestGeometry: VCompactPageIndicatorGeometry = Self.makeGeometry(current: nearestCurrent)

        #expect(geometry.current == nearestCurrent)
        #expect(geometry.region == nearestGeometry.region)
        #expect(geometry.offset == nearestGeometry.offset)
        #expect(Self.scales(geometry) == Self.scales(nearestGeometry))
    }

    // MARK: Tests - Total
    @Test(
        arguments: [
            -5,
            -1,
            0
        ]
    )
    func treatsNegativeAndZeroTotalAsNoDots(total: Int) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 2,
            total: total
        )

        #expect(geometry.current == 0)
        #expect(geometry.total == 0)
        #expect(Self.scales(geometry).isEmpty)
    }

    // MARK: Tests - Visible and Center
    @Test(
        arguments: [
            (visible: -1, center: 3, expectedVisible: 5, expectedCenter: 3),
            (visible: -4, center: 3, expectedVisible: 5, expectedCenter: 3),
            (visible: 7, center: -1, expectedVisible: 7, expectedCenter: 1),
            (visible: 7, center: -4, expectedVisible: 7, expectedCenter: 1),
            (visible: -1, center: -3, expectedVisible: 3, expectedCenter: 1),
            (visible: -3, center: -1, expectedVisible: 3, expectedCenter: 1)
        ]
    )
    func treatsNegativeVisibleAndCenterAsSmallestCountsThatDraw(
        visible: Int,
        center: Int,
        expectedVisible: Int,
        expectedCenter: Int
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 0,
            visible: visible,
            center: center
        )

        #expect(geometry.visible == expectedVisible)
        #expect(geometry.center == expectedCenter)
        #expect(geometry.validationFailure == nil)
    }

    @Test(
        arguments: [
            (
                current: 0,
                expectedOutput: [1, 1, 0.5, 1, 1, 1, 1, 1, 1, 1]
            ),
            (
                current: 4,
                expectedOutput: [1, 1, 1, 0.5, 1, 0.5, 1, 1, 1, 1]
            ),
            (
                current: 9,
                expectedOutput: [1, 1, 1, 1, 1, 1, 1, 0.5, 1, 1]
            )
        ]
    )
    func scalesEveryRegionForNegativeVisibleAndCenter(
        current: Int,
        expectedOutput: [CGFloat]
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: current,
            visible: -1,
            center: -3
        )

        #expect(Self.scales(geometry) == expectedOutput)
    }

    // MARK: Tests - Validation
    @Test(
        arguments: [
            (
                visible: 7,
                center: 3,
                expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure?.none
            ),
            (
                visible: 6,
                center: 3,
                expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure.visibleIsEven
            ),
            (
                visible: 4,
                center: 4,
                expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure.visibleIsEven
            ),
            (
                visible: 7,
                center: 2,
                expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure.centerIsEven
            ),
            (
                visible: 5,
                center: 5,
                expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure.visibleIsNotGreaterThanCenter
            ),
            (
                visible: 3,
                center: 5,
                expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure.visibleIsNotGreaterThanCenter
            )
        ]
    )
    func validatesVisibleAndCenterCounts(
        visible: Int,
        center: Int,
        expectedFailure: VCompactPageIndicatorGeometry.ValidationFailure?
    ) {
        let geometry: VCompactPageIndicatorGeometry = Self.makeGeometry(
            current: 0,
            visible: visible,
            center: center
        )

        #expect(geometry.validationFailure == expectedFailure)
    }

    // MARK: Helpers
    private static func makeGeometry(
        current: Int,
        total: Int = 10,
        visible: Int = 7,
        center: Int = 3,
        edgeDotScale: CGFloat = 0.5,
        direction: LayoutDirectionOmni = .leftToRight
    ) -> VCompactPageIndicatorGeometry {
        let appearance: VCompactPageIndicatorAppearance = .init {
            $0.direction = direction
            $0.spacing = 8
            $0.visibleDots = visible
            $0.centerDots = center
            $0.dotWidth = 8
            $0.edgeDotScale = edgeDotScale
        }

        return VCompactPageIndicatorGeometry(
            current: current,
            total: total,
            visible: appearance.visibleDots,
            center: appearance.centerDots,
            dotWidth: appearance.dotWidth,
            spacing: appearance.spacing,
            edgeDotScale: appearance.edgeDotScale,
            direction: appearance.direction
        )
    }

    private static func ones(_ count: Int) -> [CGFloat] {
        .init(repeating: 1, count: count)
    }

    private static func scales(_ geometry: VCompactPageIndicatorGeometry) -> [CGFloat] {
        (0..<geometry.total).map { geometry.scale(index: $0) }
    }
}
