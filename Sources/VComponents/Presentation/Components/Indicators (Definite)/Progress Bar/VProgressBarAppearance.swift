//
//  VProgressBarAppearance.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/12/21.
//

public import SwiftUI
public import VCore

/// Model that describes appearance.
public struct VProgressBarAppearance {
    // MARK: Properties - Global
    /// Direction.
    public var direction: LayoutDirectionOmni = .leftToRight

    /// Progress bar height, but width for vertical layout.
    public var height: CGFloat = {
#if os(iOS)
        10
#elseif os(macOS)
        10
#elseif os(tvOS)
        10
#elseif os(watchOS)
        13.5
#elseif os(visionOS)
        10
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Corners
    /// Progress bar corner radius.
    public var cornerRadius: CGFloat = {
#if os(iOS)
        5
#elseif os(macOS)
        5
#elseif os(tvOS)
        5
#elseif os(watchOS)
        6.75
#elseif os(visionOS)
        5
#else
        fatalError()
#endif
    }()

    /// Indicates if progress bar rounds progress view trailing corners.
    public var roundsProgressViewTrailingCorners: Bool = true

    // MARK: Properties - Track
    /// Track color.
    public var trackColor: Color = {
#if os(iOS)
        .dynamic(Color(230, 230, 230), Color(45, 45, 45))
#elseif os(macOS)
        .dynamic(Color.black.opacity(0.05), Color.white.opacity(0.125))
#elseif os(tvOS)
        .dynamic(Color(135, 135, 135), Color(90, 90, 90))
#elseif os(watchOS)
        Color(90, 90, 90)
#elseif os(visionOS)
        Color.white.opacity(0.2)
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Progress
    /// Progress color.
    public var progressColor: Color = {
#if os(iOS)
        .blue
#elseif os(macOS)
        .blue
#elseif os(tvOS)
        .dynamic(Color(220, 220, 220), Color(220, 220, 220))
#elseif os(watchOS)
        .white
#elseif os(visionOS)
        .blue
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Border
    /// Border width.
    ///
    /// To hide border, set to `0`.
    public var borderWidth: PointPixelMeasurement = {
#if os(iOS)
        .points(0)
#elseif os(macOS)
        .pixels(1)
#elseif os(tvOS)
        .points(0)
#elseif os(watchOS)
        .points(0)
#elseif os(visionOS)
        .points(0)
#else
        fatalError()
#endif
    }()

    /// Border color.
    public var borderColor: Color = {
#if os(iOS)
        .clear
#elseif os(macOS)
        .dynamic(Color.black.opacity(0.125), .clear)
#elseif os(tvOS)
        .clear
#elseif os(watchOS)
        .clear
#elseif os(visionOS)
        .clear
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Transition - Progress
    /// Indicates if `progress` animation is applied.
    ///
    /// Changing this property conditionally will cause view state to be reset.
    ///
    /// If  animation is set to `nil`, a `nil` animation is still applied.
    /// If this property is set to `false`, then no animation is applied.
    ///
    /// One use-case for this property is to externally mutate state using `withAnimation(_:completionCriteria:_:completion:)` function.
    public var appliesProgressAnimation: Bool = true

    /// Progress animation.
    public var progressAnimation: Animation? = .default

    /// Indicates if progress animation at `0` is skipped.
    public var skipsProgressAnimationAtZero: Bool = true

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
