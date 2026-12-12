//
//  VBottomSheetDragEndAction.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 4/19/22.
//

import OSLog
import SwiftUI

@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
nonisolated enum VBottomSheetDragEndAction: Equatable {
    // MARK: Cases
    case dismiss
    case snap(CGFloat)

    // MARK: Initializers
    // Velocity is always non-zero, and exceeds the threshold
    static func dragEndedHighVelocityDragEndAction(
        containerHeight: CGFloat,

        heights: VBottomSheetAppearance.Heights,

        offset: CGFloat,

        velocity: CGFloat
    ) -> Self? {
        guard
            let region: VBottomSheetRegion = .init(
                containerHeight: containerHeight,
                heights: heights,
                offset: offset
            )
        else {
            return nil
        }

        let isGoingDown: Bool = velocity > 0

        switch (region, isGoingDown) {
        case (.idealToMax, false): return .snap(heights.maxOffset(containerHeight: containerHeight))
        case (.idealToMax, true): return .snap(heights.idealOffset(containerHeight: containerHeight))
        case (.minToIdeal, false): return .snap(heights.idealOffset(containerHeight: containerHeight))
        case (.minToIdeal, true): return .snap(heights.minOffset(containerHeight: containerHeight))
        case (.swipeToMin, false): return .snap(heights.minOffset(containerHeight: containerHeight))
        case (.swipeToMin, true): return .dismiss
        }
    }

    static func dragEndedDragEndAction(
        containerHeight: CGFloat,

        heights: VBottomSheetAppearance.Heights,
        canSwipeToDismiss: Bool,
        swipeDismissDistance: CGFloat,

        offset: CGFloat,
        offsetBeforeDrag: CGFloat,
        translation: CGFloat
    ) -> Self? {
        let shouldDismiss: Bool =
            canSwipeToDismiss &&
            translation > 0 && // Dragged down
            offsetBeforeDrag + translation - heights.minOffset(containerHeight: containerHeight) >=
                abs(swipeDismissDistance)

        if shouldDismiss {
            return .dismiss

        } else {
            guard
                let region: VBottomSheetRegion = .init(
                    containerHeight: containerHeight,
                    heights: heights,
                    offset: offset
                )
            else {
                return nil
            }

            func snapBetweenMinAndIdeal() -> Self {
                let minDiff: CGFloat = abs(
                    heights.minOffset(containerHeight: containerHeight) - offset
                )

                let idealDiff: CGFloat = abs(
                    heights.idealOffset(containerHeight: containerHeight) - offset
                )

                return .snap(
                    {
                        if minDiff < idealDiff {
                            heights.minOffset(containerHeight: containerHeight)
                        } else {
                            heights.idealOffset(containerHeight: containerHeight)
                        }
                    }()
                )
            }

            switch region {
            case .idealToMax:
                let idealDiff: CGFloat = abs(
                    heights.idealOffset(containerHeight: containerHeight) - offset
                )

                let maxDiff: CGFloat = abs(
                    heights.maxOffset(containerHeight: containerHeight) - offset
                )

                return .snap(
                    {
                        if idealDiff < maxDiff {
                            heights.idealOffset(containerHeight: containerHeight)
                        } else {
                            heights.maxOffset(containerHeight: containerHeight)
                        }
                    }()
                )

            case .minToIdeal:
                return snapBetweenMinAndIdeal()

            case .swipeToMin:
                // If `swipe` is disabled, code won't get here.
                // So, modal should snap to min heights.
                return snapBetweenMinAndIdeal()
            }
        }
    }
}

@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
nonisolated private enum VBottomSheetRegion {
    // MARK: Cases
    case idealToMax
    case minToIdeal
    case swipeToMin

    // MARK: Initializers
    init?(
        containerHeight: CGFloat,
        heights: VBottomSheetAppearance.Heights,
        offset: CGFloat
    ) {
        if
            offset >= heights.maxOffset(containerHeight: containerHeight),
            offset <= heights.idealOffset(containerHeight: containerHeight)
        {
            self = .idealToMax

        } else if
            offset > heights.idealOffset(containerHeight: containerHeight),
            offset <= heights.minOffset(containerHeight: containerHeight)
        {
            self = .minToIdeal

        } else if offset > heights.minOffset(containerHeight: containerHeight) {
            self = .swipeToMin

        } else {
            Logger.default.error("Invalid height configuration in 'VBottomSheet'")
            return nil
        }
    }
}
