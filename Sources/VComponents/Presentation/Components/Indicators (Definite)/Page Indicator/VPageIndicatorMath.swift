//
//  VPageIndicatorMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import VCore

nonisolated struct VPageIndicatorMath {
    // MARK: Properties
    let total: Int

    // MARK: Initializers
    init(total: Int) {
        self.total = max(0, total) // Negative total acts as `0`
    }

    // MARK: Indices
    func indices(isReversed: Bool) -> [Int] {
        (0..<total)
            .reversedArray(isReversed)
    }
}
