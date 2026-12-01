//
//  CGPoint+Coordinate.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 02.04.23.
//

import SwiftUI

nonisolated extension CGPoint {
    func coordinate(
        isX: Bool
    ) -> CGFloat {
        if isX {
            x
        } else {
            y
        }
    }
}
