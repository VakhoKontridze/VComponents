//
//  VAlertButton.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12/26/20.
//

public import SwiftUI
import VCore

/// `VAlert` button.
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
public struct VAlertButton: VAlertButtonProtocol {
    // MARK: Properties
    private var isEnabled: Bool = true
    private let action: (() -> Void)?
    private let title: String
    let role: Role

    // MARK: Initializers
    /// Initializes `VAlertButton` with action, title, and role.
    public init(
        action: (() -> Void)?,
        title: String,
        role: Role
    ) {
        self.action = action
        self.title = title
        self.role = role
    }

    // MARK: Button Protocol
    public func makeBody(
        appearance: VAlertAppearance,
        animateOut: @escaping (/*completion*/ (() -> Void)?) -> Void
    ) -> AnyView {
        VStretchedButton(
            appearance: {
                switch role {
                case .primary: appearance.primaryButtonAppearance
                case .secondary: appearance.secondaryButtonAppearance
                case .destructive: appearance.destructiveButtonAppearance
                case .cancel: appearance.secondaryButtonAppearance
                }
            }(),
            action: { animateOut(/*completion: */action) },
            title: title
        )
        .disabled(!isEnabled)
        .eraseToAnyView()
    }

    // MARK: Modifiers
    /// Adds a condition that controls whether users can interact with the button.
    public func disabled(_ disabled: Bool) -> Self {
        var button: Self = self
        button.isEnabled = !disabled
        return button
    }

    // MARK: Types
    /// Model that describes the purpose of a button.
    nonisolated public enum Role: Int, Sendable, CaseIterable { // TODO: VComponents 10.0 - Remove the unused `Int` raw value
        // MARK: Cases
        /// Primary.
        case primary

        /// Secondary.
        case secondary

        /// Destructive.
        case destructive

        /// Cancel.
        case cancel

        // MARK: Properties
        var isCancel: Bool {
            if case .cancel = self {
                true
            } else {
                false
            }
        }
    }
}
