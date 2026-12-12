//
//  VCompactPageIndicatorAppearance.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 25.02.23.
//

public import SwiftUI
public import VCore

/// Model that describes appearance.
public struct VCompactPageIndicatorAppearance {
    // MARK: Properties - Global
    var standardPageIndicatorAppearance: VPageIndicatorAppearance {
        .init(
            direction: direction,
            spacing: spacing,
            dotWidths: VPageIndicatorAppearance.DotStateOptionalDimensions(dotWidth),
            dotHeights: VPageIndicatorAppearance.DotStateDimensions(dotHeight),
            dotCornerRadii: dotCornerRadii,
            dotColors: dotColors,
            dotBorderWidths: dotBorderWidths,
            dotBorderColors: dotBorderColors,
            appliesTransitionAnimation: appliesTransitionAnimation,
            transitionAnimation: transitionAnimation
        )
    }

    /// Direction.
    ///
    /// Changing this property conditionally will cause view state to be reset.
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

    /// Number of visible dots.
    ///
    /// Must be odd and greater than `centerDots`.
    /// Negative value is treated as the smallest valid one, which is `centerDots + 2`.
    public var visibleDots: Int = 7

    /// Number of center dots.
    ///
    /// Must be odd and less than `visibleDots`.
    /// Negative value is treated as the smallest valid one, which is `1`.
    public var centerDots: Int = 3

    /// Number of side dots.
    public var sideDots: Int { dotCounts.side }

    /// Number of middle dots.
    public var middleDots: Int { dotCounts.middle }

    private var dotCounts: VCompactPageIndicatorDotCounts {
        .init(visible: visibleDots, center: centerDots)
    }

    // MARK: Properties - Dot
    /// Dot width, but height for vertical layout.
    public var dotWidth: CGFloat = {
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

    /// Dot height, but width for vertical layout.
    public var dotHeight: CGFloat = {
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

    /// Scale of dot at the edge.
    ///
    /// Dots scale evenly from this value at the outermost dot to `1` at the first full-size one.
    /// If there are `7` visible dots, and `3` center dots, resulting dot scales would be `[0.5, 0.75, 1, 1, 1, 0.75, 0.5]`.
    public var edgeDotScale: CGFloat = 0.5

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

    /// State-bound colors.
    public typealias DotStateColors = GenericStateModel_DeselectedSelected<Color>
}
