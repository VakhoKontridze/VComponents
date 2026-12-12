//
//  VCompactPageIndicatorDotCounts.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 13.12.26.
//

nonisolated struct VCompactPageIndicatorDotCounts {
    // MARK: Properties
    let visible: Int
    let center: Int
    var side: Int { (visible - center) / 2 }
    var middle: Int { visible / 2 }

    // MARK: Initializers
    init(visible: Int, center: Int) {
        // Zero isn't odd, and draws nothing, so a negative count acts as the smallest one that draws
        self.center = center < 0 ? 1 : center
        self.visible = visible < 0 ? self.center + 2 : visible
    }
}
