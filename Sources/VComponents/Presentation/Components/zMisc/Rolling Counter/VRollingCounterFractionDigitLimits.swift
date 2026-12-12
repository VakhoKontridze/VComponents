//
//  VRollingCounterFractionDigitLimits.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 13.12.26.
//

nonisolated struct VRollingCounterFractionDigitLimits {
    // MARK: Properties
    let minimum: Int
    let maximum: Int

    // MARK: Initializers
    init(minimum: Int, maximum: Int) {
        self.maximum = max(0, maximum) // Negative maximum acts as `0`
        self.minimum = min(max(0, minimum), self.maximum) // Negative minimum acts as `0`, and one over the maximum as the maximum
    }
}
