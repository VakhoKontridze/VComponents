//
//  VPageIndicatorMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import VCore

nonisolated struct VPageIndicatorMath {
    // MARK: Properties
    let current: Int
    let total: Int

    // MARK: Initializers
    init(current: Int, total: Int) {
        self.total = max(0, total) // Negative total acts as `0`
        self.current = current.clamped(to: 0...max(0, self.total-1)) // Index out of bounds acts as the nearest one
    }

    // MARK: Indices
    func indices(isReversed: Bool) -> [Int] {
        (0..<total)
            .reversedArray(isReversed)
    }
}
