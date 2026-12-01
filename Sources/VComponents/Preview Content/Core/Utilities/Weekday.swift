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
        switch self {
        case .monday: .red
        case .tuesday: .green
        case .wednesday: .blue
        case .thursday: .red
        case .friday: .green
        case .saturday: .blue
        case .sunday: .red
        }
    }

    // MARK: Identifiable
    var id: Int { rawValue }
}

#endif
