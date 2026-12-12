//
//  NotificationPresentationMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI

nonisolated struct NotificationPresentationMath {
    // MARK: Properties
    let presentationEdge: VerticalEdge

    // MARK: Swipe
    func isDraggedInCorrectDirection(translationHeight: CGFloat) -> Bool {
        switch presentationEdge {
        case .top: translationHeight <= 0
        case .bottom: translationHeight >= 0
        }
    }

    // MARK: Offsets
    func initialOffset(height: CGFloat) -> CGFloat {
        switch presentationEdge {
        case .top: -height
        case .bottom: height
        }
    }

    func presentedOffset(
        safeAreaInsetTop: CGFloat,
        safeAreaInsetBottom: CGFloat,
        keyboardInset: CGFloat,
        marginPresentedEdge: CGFloat
    ) -> CGFloat {
        switch presentationEdge {
        case .top:
            safeAreaInsetTop + marginPresentedEdge

        case .bottom:
            -(
                safeAreaInsetBottom +
                keyboardInset +
                marginPresentedEdge
            )
        }
    }
}
