//
//  VComponentsLocalizationManager.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 23.05.22.
//

import Foundation
import os

/// Object that manages localization in the package.
///
/// `localizationProvider` in `shared` instance can be set to override the localized values.
///
///     nonisolated struct VComponentsLocalizationProviderImplementation: VComponentsLocalizationProvider { ... }
///
///     VComponentsLocalizationManager.shared.localizationProvider = VComponentsLocalizationProviderImplementation()
///
nonisolated public final class VComponentsLocalizationManager: @unchecked Sendable {
    // MARK: Properties - Singleton
    /// Shared instance of `VComponentsLocalizationManager`.
    public static let shared: VComponentsLocalizationManager = .init()

    // MARK: Properties - Localization
    /// Localization provider.
    public var localizationProvider: any VComponentsLocalizationProvider {
        get { lock.withLockUnchecked { $0.localizationProvider } }
        set { lock.withLockUnchecked { $0.localizationProvider = newValue } }
    }

    // MARK: Properties - Lock
    private let lock: OSAllocatedUnfairLock<State> = .init(uncheckedState: State()) // Unchecked, as `VComponentsLocalizationProvider` isn't `Sendable`

    // MARK: Initializers
    private init() {}

    // MARK: Types
    nonisolated private struct State {
        var localizationProvider: any VComponentsLocalizationProvider = DefaultVComponentsLocalizationProvider()
    }
}

/// Localization provider in package.
nonisolated public protocol VComponentsLocalizationProvider {
    /// Localized value for error title in alert.
    var vAlertErrorTitle: String { get }

    /// Localized value for `VAlertOKButton`.
    var vAlertOKButtonTitle: String { get }

    /// Localized value for `cancel` `VAlertButton`.
    var vAlertCancelButtonTitle: String { get }
}

/// Defaults VComponents localization provider.
nonisolated public struct DefaultVComponentsLocalizationProvider: VComponentsLocalizationProvider, Sendable {
    // MARK: Initializers
    /// Initializes `VComponentsLocalizationProvider`.
    public init() {}

    // MARK: VComponents Localization Provider
    public var vAlertErrorTitle: String { "Something Went Wrong" }
    public var vAlertOKButtonTitle: String { "OK" }
    public var vAlertCancelButtonTitle: String { "Cancel" }
}
