//
//  MarqueeDurationTypeTests.swift
//  VComponentsTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import SwiftUI
import Testing
@testable import VComponents

nonisolated struct MarqueeDurationTypeTests {
    // MARK: Tests
    @Test
    func keepsFixedDurationRegardlessOfWidth() {
        #expect(MarqueeDurationType.duration(3).toDuration(width: 100) == 3)
        #expect(MarqueeDurationType.duration(3).toDuration(width: 0) == 3)
    }

    @Test
    func dividesWidthByVelocity() {
        #expect(MarqueeDurationType.velocity(20).toDuration(width: 100) == 5)
        #expect(MarqueeDurationType.velocity(50).toDuration(width: 25) == 0.5)
    }

    @Test
    func givesZeroDurationForZeroVelocity() {
        #expect(MarqueeDurationType.velocity(0).toDuration(width: 100) == 0)
    }
}
