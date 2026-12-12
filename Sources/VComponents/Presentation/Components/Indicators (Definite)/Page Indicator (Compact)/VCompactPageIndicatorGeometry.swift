//
//  VCompactPageIndicatorGeometry.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import VCore

nonisolated struct VCompactPageIndicatorGeometry {
    // MARK: Properties
    let current: Int
    let total: Int

    private let dotCounts: VCompactPageIndicatorDotCounts
    var visible: Int { dotCounts.visible }
    var center: Int { dotCounts.center }
    var side: Int { dotCounts.side }
    var middle: Int { dotCounts.middle }

    let dotWidth: CGFloat
    let spacing: CGFloat
    let edgeDotScale: CGFloat

    let direction: LayoutDirectionOmni

    // MARK: Properties - Region
    var region: Region {
        switch current {
        case 0..<middle+1: .start
        case total-middle-1..<total: .end
        default: .center
        }
    }

    // MARK: Properties - Widths
    var visibleWidth: CGFloat {
        let dots: CGFloat = CGFloat(visible) * dotWidth
        let spacings: CGFloat = CGFloat(visible - 1) * spacing
        return dots + spacings
    }

    var totalWidth: CGFloat {
        let dots: CGFloat = CGFloat(total) * dotWidth
        let spacings: CGFloat = CGFloat(total - 1) * spacing
        return dots + spacings
    }

    // MARK: Properties - Offset
    var offset: CGFloat {
        let rawOffset: CGFloat = (totalWidth - visibleWidth) / 2

        let directionalOffset: CGFloat = {
            switch region {
            case .start:
                return rawOffset

            case .center:
                let incrementalOffset: CGFloat = -CGFloat(current - middle) * (dotWidth + spacing)
                return rawOffset + incrementalOffset

            case .end:
                return -rawOffset
            }
        }()

        return directionalOffset
            .withOppositeSign(direction.isReversed)
    }

    // MARK: Properties - Validation
    var validationFailure: ValidationFailure? {
        if visible % 2 == 0 {
            .visibleIsEven

        } else if center % 2 == 0 {
            .centerIsEven

        } else if visible <= center {
            .visibleIsNotGreaterThanCenter

        } else {
            nil
        }
    }

    // MARK: Initializers
    init(
        current: Int,
        total: Int,
        visible: Int,
        center: Int,
        dotWidth: CGFloat,
        spacing: CGFloat,
        edgeDotScale: CGFloat,
        direction: LayoutDirectionOmni
    ) {
        self.total = max(0, total) // Negative total acts as `0`
        self.current = current.clamped(to: 0...max(0, self.total-1)) // Index out of bounds acts as the nearest one

        self.dotCounts = VCompactPageIndicatorDotCounts(visible: visible, center: center)

        self.dotWidth = dotWidth
        self.spacing = spacing
        self.edgeDotScale = edgeDotScale
        self.direction = direction
    }

    // MARK: Scale
    func scale(index: Int) -> CGFloat {
        switch region {
        case .start:
            guard
                let startEdgeVisibleIndex: Int = startEdgeVisibleIndex(index: index),
                let startEdgeEndSideIndex: Int = startEdgeEndSideIndex(index: startEdgeVisibleIndex)
            else {
                return 1
            }

            return startEdgeEndSideScale(index: startEdgeEndSideIndex)

        case .center:
            guard
                let visibleIndex: Int = centerVisibleIndex(index: index),
                let centerIndexAbsolute: Int = centerIndexAbsolute(index: visibleIndex)
            else {
                return 1
            }

            return centerScale(index: centerIndexAbsolute)

        case .end:
            guard
                let endEdgeVisibleIndex: Int = endEdgeVisibleIndex(index: index),
                let endEdgeStartSideIndex: Int = endEdgeStartSideIndex(index: endEdgeVisibleIndex)
            else {
                return 1
            }

            return endEdgeStartSideScale(index: endEdgeStartSideIndex)
        }
    }

    // MARK: Scale - Start Edge
    private func startEdgeVisibleIndex(index: Int) -> Int? {
        if (0..<visible).contains(index) {
            index
        } else {
            nil
        }
    }

    private func startEdgeEndSideIndex(index: Int) -> Int? {
        if (visible-side..<visible).contains(index) {
            side + index - visible // Maps (5 6) to (0 1)
        } else {
            nil
        }
    }

    private func startEdgeEndSideScale(index: Int) -> CGFloat {
        endEdgeStartSideScale(index: side - 1 - index) // Mirrors the end edge, so that the outermost dot is `edgeDotScale`
    }

    // MARK: Scale - Center
    private func centerVisibleIndex(index: Int) -> Int? {
        let offset: Int = current - middle

        if (offset..<visible+offset).contains(index) {
            return index - offset
        } else {
            return nil
        }
    }

    private func centerIndexAbsolute(index: Int) -> Int? {
        // Maps (0 1 2 3 4 5 6) to (0 1 _ _ _ 1 0)
        switch index {
        case 0..<side: index
        case visible-side..<visible: visible - index - 1
        default: nil
        }
    }

    private func centerScale(index: Int) -> CGFloat {
        endEdgeStartSideScale(index: index)
    }

    // MARK: Scale - End Edge
    private func endEdgeVisibleIndex(index: Int) -> Int? {
        if (total-visible..<total).contains(index) {
            visible - total + index
        } else {
            nil
        }
    }

    private func endEdgeStartSideIndex(index: Int) -> Int? {
        if (0..<side).contains(index) {
            index // Maps (0 1) to (0 1)
        } else {
            nil
        }
    }

    private func endEdgeStartSideScale(index: Int) -> CGFloat {
        let scaleStep: CGFloat = (1 - edgeDotScale) / CGFloat(side) // Reaches `1` at the first full-size dot
        let scale: CGFloat = edgeDotScale + CGFloat(index) * scaleStep

        return scale
    }

    // MARK: Types
    nonisolated enum Region {
        case start
        case center
        case end
    }

    nonisolated enum ValidationFailure {
        case visibleIsEven
        case centerIsEven
        case visibleIsNotGreaterThanCenter
    }
}
