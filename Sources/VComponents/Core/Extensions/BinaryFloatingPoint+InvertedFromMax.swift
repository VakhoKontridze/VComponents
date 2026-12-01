//
//  BinaryFloatingPoint+InvertedFromMax.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 02.04.23.
//

import SwiftUI

nonisolated extension BinaryFloatingPoint {
    func invertedFromMax(
        _ max: Self,
        if condition: Bool
    ) -> Self {
        if condition {
            max - self
        } else {
            self
        }
    }

    mutating func invertFromMax(
        _ max: Self,
        if condition: Bool
    ) {
        self = self.invertedFromMax(max, if: condition)
    }
}
