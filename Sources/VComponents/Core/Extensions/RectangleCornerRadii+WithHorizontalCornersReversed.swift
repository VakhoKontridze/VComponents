//
//  RectangleCornerRadii+WithHorizontalCornersReversed.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 09.07.24.
//

import SwiftUI

nonisolated extension RectangleCornerRadii {
    func horizontalCornersReversed(
        if condition: Bool = true
    ) -> Self {
        if condition {
            RectangleCornerRadii(
                topLeading: topTrailing,
                bottomLeading: bottomTrailing,
                bottomTrailing: bottomLeading,
                topTrailing: topLeading
            )

        } else {
            self
        }
    }
}
