//
//  VProgressBarValueMath.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import VCore

@Uninitializable
nonisolated struct VProgressBarValueMath {
    // MARK: Progress
    static func progress<V>(
        value: V,
        total: V
    ) -> Double
        where V: BinaryFloatingPoint
    {
        let ratio: Double = {
            guard
                total > 0,
                total.isFinite,
                value.isFinite
            else {
                return 0
            }

            return Double(value) / Double(total)
        }()

        return ratio.clamped(to: 0...1)
    }
}
