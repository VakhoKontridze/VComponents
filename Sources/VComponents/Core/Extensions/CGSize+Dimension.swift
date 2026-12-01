//
//  CGSize+Dimension.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 02.04.23.
//

import SwiftUI

nonisolated extension CGSize {
    func dimension(
        isWidth: Bool
    ) -> CGFloat {
        if isWidth {
            width
        } else {
            height
        }
    }
}
