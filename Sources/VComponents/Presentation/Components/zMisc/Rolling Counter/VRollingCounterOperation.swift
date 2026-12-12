//
//  VRollingCounterOperation.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

nonisolated enum VRollingCounterOperation {
    // MARK: Cases
    case none
    case decrement
    case increment

    // MARK: Initializers
    init(oldValue: Double, newValue: Double) {
        self = {
            if newValue > oldValue {
                .increment
            } else if newValue < oldValue {
                .decrement
            } else {
                .none
            }
        }()
    }
}
