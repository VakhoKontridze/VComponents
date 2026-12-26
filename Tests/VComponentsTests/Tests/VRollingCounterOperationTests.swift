//
//  VRollingCounterOperationTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Testing
@testable import VComponents

nonisolated struct VRollingCounterOperationTests {
    // MARK: Tests - Operation
    @Test(
        arguments: [
            (
                oldValue: 1.0,
                newValue: 2.0,
                expectedOperation: VRollingCounterOperation.increment
            ),
            (
                oldValue: 2.0,
                newValue: 1.0,
                expectedOperation: VRollingCounterOperation.decrement
            ),
            (
                oldValue: 1.0,
                newValue: 1.0,
                expectedOperation: VRollingCounterOperation.none
            ),
            (
                oldValue: -2.0,
                newValue: -1.0,
                expectedOperation: VRollingCounterOperation.increment
            ),
            (
                oldValue: -1.0,
                newValue: -2.0,
                expectedOperation: VRollingCounterOperation.decrement
            ),
            (
                oldValue: -1.0,
                newValue: 1.0,
                expectedOperation: VRollingCounterOperation.increment
            ),
            (
                oldValue: 1.0,
                newValue: -1.0,
                expectedOperation: VRollingCounterOperation.decrement
            )
        ]
    )
    func comparesNewValueWithOldOneAcrossZero(
        oldValue: Double,
        newValue: Double,
        expectedOperation: VRollingCounterOperation
    ) {
        let output: VRollingCounterOperation = .init(oldValue: oldValue, newValue: newValue)

        #expect(output == expectedOperation)
    }
}
