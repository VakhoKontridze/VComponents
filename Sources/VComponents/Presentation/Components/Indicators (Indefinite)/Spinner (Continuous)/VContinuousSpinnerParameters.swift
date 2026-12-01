//
//  VContinuousSpinnerParameters.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 02.10.22.
//

import SwiftUI
import VCore

/// Parameters for presenting an `VContinuousSpinner`.
///
///     @State private var parameters: VContinuousSpinnerParameters = .init()
///
///     var body: some View {
///         content
///             .vContinuousSpinner(parameters: parameters)
///     }
///
@MemberwiseInitializable(
    parameterDefaultValues: [
        "appearance": .value(VContinuousSpinnerAppearance()),
        "isInteractionEnabled": .value(true),
        "attributes": .value([String: Any]())
    ],
    comment: "/// Initializes `VContinuousSpinnerParameters`."
)
public struct VContinuousSpinnerParameters {
    /// Appearance.
    public var appearance: VContinuousSpinnerAppearance

    /// Appearance delay.
    public var appearanceDelay: Duration?

    /// Indicates if interaction is enabled.
    public var isInteractionEnabled: Bool

    /// Attributes.
    public var attributes: [String: Any]
}
