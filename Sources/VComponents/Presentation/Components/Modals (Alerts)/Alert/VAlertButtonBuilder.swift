//
//  VAlertButtonBuilder.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 16.07.22.
//

import Foundation
import VCore

/// Custom parameter attribute that constructs views from closures.
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
@resultBuilder
public struct VAlertButtonBuilder {
    // MARK: Build Blocks
    public static func buildBlock() -> Result {
        []
    }

    public static func buildBlock(_ components: Component...) -> Result {
        components.flatMap { $0.toButtons() }
    }

    public static func buildOptional(_ component: Component?) -> Result {
        component?.toButtons() ?? []
    }

    public static func buildEither(first component: Component) -> Result {
        component.toButtons()
    }

    public static func buildEither(second component: Component) -> Result {
        component.toButtons()
    }

    public static func buildArray(_ components: [Component]) -> Result {
        components.flatMap { $0.toButtons() }
    }

    public static func buildLimitedAvailability(_ component: Component) -> Result {
        component.toButtons()
    }

    public static func buildFinalResult(_ component: Component) -> Result {
        component.toButtons()
    }

    // MARK: Processing
    // If there are multiple `cancel` `VAlertButton`s, only the last one will be kept.
    // `cancel` `VAlertButton` will be moved to the end of the stack.
    // If there are no buttons, a `secondary` `VAlertButton` with the localized OK title will be added.
    static func process(_ buttons: [any VAlertButtonProtocol]) -> [any VAlertButtonProtocol] {
        var result: [any VAlertButtonProtocol] = []

        for button in buttons {
            if (button as? VAlertButton)?.role.isCancel == true {
                result.removeAll { ($0 as? VAlertButton)?.role.isCancel == true }
            }

            result.append(button)
        }

        if
            let cancelButtonIndex: Int = result.firstIndex(
                where: { ($0 as? VAlertButton)?.role.isCancel == true }
            )
        {
            result.append(result.remove(at: cancelButtonIndex))
        }

        if result.isEmpty {
            result.append(
                VAlertButton(
                    action: nil,
                    title: VComponentsLocalizationManager.shared
                        .localizationProvider
                        .vAlertOKButtonTitle,
                    role: .secondary
                )
            )
        }

        return result
    }

    // MARK: Types
    public typealias Component = any VAlertButtonConvertible

    public typealias Result = [any VAlertButtonProtocol]
}
