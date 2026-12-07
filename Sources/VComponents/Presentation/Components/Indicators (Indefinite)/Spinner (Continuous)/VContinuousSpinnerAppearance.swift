//
//  VContinuousSpinnerAppearance.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12/21/20.
//

public import SwiftUI

/// Model that describes appearance.
public struct VContinuousSpinnerAppearance {
    // MARK: Properties
    /// Dimension.
    public var dimension: CGFloat = {
#if os(iOS)
        15
#elseif os(macOS)
        25
#elseif os(tvOS)
        30
#elseif os(watchOS)
        15
#elseif os(visionOS)
        30
#else
        fatalError()
#endif
    }()

    /// Length of the colored part.
    public var length: CGFloat = 0.75

    /// Thickness.
    public var thickness: CGFloat = {
#if os(iOS)
        2
#elseif os(macOS)
        3
#elseif os(tvOS)
        4
#elseif os(watchOS)
        2
#elseif os(visionOS)
        4
#else
        fatalError()
#endif
    }()

    /// Color.
    public var color: Color = {
#if os(iOS)
        .blue
#elseif os(macOS)
        .gray
#elseif os(tvOS)
        .gray
#elseif os(watchOS)
        .gray
#elseif os(visionOS)
        .gray
#else
        fatalError()
#endif
    }()

    /// Animation.
    public var animation: Animation = .linear(duration: 0.75)

    // MARK: Initializers
    /// Initializes appearance with default values.
    public init() {}

    /// Initializes appearance from the given base instance and applies the given configuration.
    public init(
        _ base: Self = .init(),
        _ configure: (inout Self) -> Void
    ) {
        self = base
        configure(&self)
    }
}
