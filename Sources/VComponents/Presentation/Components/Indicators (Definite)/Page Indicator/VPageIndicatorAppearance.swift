//
//  VPageIndicatorAppearance.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 2/6/21.
//

public import SwiftUI
public import VCore

/// Model that describes appearance.
@MemberwiseInitializable(
    accessLevelModifier: .internal,
    parameterDefaultValues: ["*": .omit]
)
public struct VPageIndicatorAppearance {
    // MARK: Properties - Global
    /// Direction.
    public var direction: LayoutDirectionOmni = .leftToRight

    /// Dot spacing.
    public var spacing: CGFloat = {
#if os(iOS)
        8
#elseif os(macOS)
        8
#elseif os(tvOS)
        10
#elseif os(watchOS)
        4
#elseif os(visionOS)
        10
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Dot
    /// Dot widths, but heights for vertical layout.
    ///
    /// Set to `nil`s, to make dot stretch to take available space.
    public var dotWidths: DotStateOptionalDimensions = {
#if os(iOS)
        DotStateOptionalDimensions(8)
#elseif os(macOS)
        DotStateOptionalDimensions(8)
#elseif os(tvOS)
        DotStateOptionalDimensions(10)
#elseif os(watchOS)
        DotStateOptionalDimensions(4)
#elseif os(visionOS)
        DotStateOptionalDimensions(10)
#else
        fatalError()
#endif
    }()

    /// Dot heights, but widths for vertical layout.
    public var dotHeights: DotStateDimensions = {
#if os(iOS)
        DotStateDimensions(8)
#elseif os(macOS)
        DotStateDimensions(8)
#elseif os(tvOS)
        DotStateDimensions(10)
#elseif os(watchOS)
        DotStateDimensions(4)
#elseif os(visionOS)
        DotStateDimensions(10)
#else
        fatalError()
#endif
    }()

    /// Dot corner radii.
    ///
    /// Applicable only when `init` without dot content is used.
    public var dotCornerRadii: DotStateDimensions = {
#if os(iOS)
        DotStateDimensions(4)
#elseif os(macOS)
        DotStateDimensions(4)
#elseif os(tvOS)
        DotStateDimensions(5)
#elseif os(watchOS)
        DotStateDimensions(2)
#elseif os(visionOS)
        DotStateDimensions(5)
#else
        fatalError()
#endif
    }()

    /// Dot colors.
    public var dotColors: DotStateColors = {
#if os(iOS)
        DotStateColors(
            deselected: .dynamic(Color(190, 190, 190), Color(120, 120, 120)),
            selected: .blue
        )
#elseif os(macOS)
        DotStateColors(
            deselected: .dynamic(Color(190, 190, 190), Color(120, 120, 120)),
            selected: .blue
        )
#elseif os(tvOS)
        DotStateColors(
            deselected: .dynamic(Color(190, 190, 190), Color(120, 120, 120)),
            selected: .blue
        )
#elseif os(watchOS)
        DotStateColors(
            deselected: Color(120, 120, 120),
            selected: .blue
        )
#elseif os(visionOS)
        DotStateColors(
            deselected: .white.opacity(0.5),
            selected: .white
        )
#else
        fatalError()
#endif
    }()

    // MARK: Properties - Dot Border
    /// Dot border widths.
    ///
    /// To hide border, set to `zero`.
    ///
    /// Applicable only when `init` without dot content is used.
    public var dotBorderWidths: DotStateDimensions = .zero

    /// Dot border colors.
    ///
    /// Applicable only when `init` without dot content is used.
    public var dotBorderColors: DotStateColors = .clearColors

    // MARK: Properties - Transition
    /// Indicates if `transition` animation is applied.
    ///
    /// Changing this property conditionally will cause view state to be reset.
    ///
    /// If animation is set to `nil`, a `nil` animation is still applied.
    /// If this property is set to `false`, then no animation is applied.
    ///
    /// One use-case for this property is to externally mutate state using `withAnimation(_:completionCriteria:_:completion:)` function.
    public var appliesTransitionAnimation: Bool = true

    /// Transition animation.
    public var transitionAnimation: Animation? = .linear(duration: 0.15)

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

    // MARK: Types
    /// State-bound dimensions.
    public typealias DotStateDimensions = GenericStateModel_DeselectedSelected<CGFloat>

    /// State-bound optional dimensions.
    public typealias DotStateOptionalDimensions = GenericStateModel_DeselectedSelected<CGFloat?>

    /// State-bound colors.
    public typealias DotStateColors = GenericStateModel_DeselectedSelected<Color>
}
