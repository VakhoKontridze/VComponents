//
//  Weekday.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 21.01.24.
//

#if DEBUG

import SwiftUI

nonisolated enum Weekday: Int, Hashable, Identifiable, CaseIterable {
    // MARK: Cases
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    // MARK: Properties
    var title: String { .init(describing: self).capitalized }

    var color: Color {
        switch rawValue.quotientAndRemainder(dividingBy: 3).remainder {
        case 0: Color.red
        case 1: Color.green
        case 2: Color.blue
        default: fatalError()
        }
    }

    // MARK: Identifiable
    var id: Int { rawValue }
}

#endif
