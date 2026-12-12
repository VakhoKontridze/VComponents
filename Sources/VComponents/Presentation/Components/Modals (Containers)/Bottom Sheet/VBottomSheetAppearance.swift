//
//  VBottomSheetAppearance.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/21/21.
//

public import SwiftUI
public import VCore

/// Model that describes appearance.
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
public struct VBottomSheetAppearance {
    // MARK: Properties - Global
    var modalPresenterLinkAppearance: ModalPresenterLinkAppearance {
        .init {
            $0.alignment = .top
            $0.preferredDimmingViewColor = preferredDimmingViewColor
        }
    }

    /// Preferred dimming color, that overrides a shared color from `ModalPresenterRootAppearance`, when only this modal is presented.
    public var preferredDimmingViewColor: Color?

    /// Size group.
    public var sizeGroup: SizeGroup = {
#if os(iOS)
        SizeGroup(
            portrait: Size(
                width: .fraction(1),
                heights: .fraction(min: 0.6, ideal: 0.6, max: 0.9)
            ),
            landscape: Size(
                width: .fraction(0.7),
                heights: .fraction(0.9)
            )
        )
#elseif os(macOS)
        SizeGroup(
            portrait: Size(
                width: .fraction(0.8),
                heights: .fraction(0.8)
            ),
            landscape: Size(
                width: .zero,
                heights: .zero
            )
        )
#else
        fatalError()
#endif
    }()

    /// Calculates bottom sheet height that wraps content.
    ///
    /// It's important to ensure that large content doesn't overflow beyond the container edges.
    /// Use `ScrollView` or `List` whenever appropriate.
    public func contentWrappingHeight(
        contentHeight: CGFloat,
        safeAreaInsets: EdgeInsets
    ) -> CGFloat {
        let dragIndicatorHeight: CGFloat = {
            if dragIndicatorSize.height > 0 {
                dragIndicatorSize.height + dragIndicatorMargins.verticalSum
            } else {
                0
            }
        }()

        let contentSafeAreaEdgesVerticalSum: CGFloat = {
            var result: CGFloat = 0
            if contentSafeAreaEdges.contains(.top) { result += safeAreaInsets.top }
            if contentSafeAreaEdges.contains(.bottom) { result += safeAreaInsets.bottom }
            return result
        }()

        return
            dragIndicatorHeight +
            contentMargins.verticalSum +
            contentSafeAreaEdgesVerticalSum +
            contentHeight
    }

    // MARK: Properties - Corners
    /// Corner radius.
    public var cornerRadius: CGFloat = 15

    var cornerRadii: RectangleCornerRadii {
        .init(topCorners: cornerRadius)
    }

    // MARK: Properties - Background
    /// Background surface style.
    ///
    /// To draw background with Liquid Glass, call `applyGlassBackgroundStyle()`.
    public var backgroundSurfaceStyle: SurfaceStyle = {
#if os(iOS)
        .color(Color(uiColor: .systemBackground))
#elseif os(macOS)
        .color(Color(nsColor: .windowBackgroundColor))
#else
        fatalError()
#endif
    }()

    var groupBoxAppearance: VGroupBoxAppearance {
        .init {
            $0.cornerRadii = cornerRadii
            $0.reversesHorizontalCornersForRTLLanguages = false // No need

            $0.backgroundSurfaceStyle = backgroundSurfaceStyle

            $0.contentMargins = EdgeInsets()
        }
    }

    // MARK: Properties - Drag Indicator
    /// Drag indicator size.
    ///
    /// To hide drag indicator, set to `zero`.
    public var dragIndicatorSize: CGSize = .init(width: 50, height: 4)

    /// Drag indicator corner radius.
    public var dragIndicatorCornerRadius: CGFloat = 2

    /// Drag indicator color.
    public var dragIndicatorColor: Color = .dynamic(Color(200, 200, 200), Color(100, 100, 100))

    /// Drag indicator margins.
    public var dragIndicatorMargins: EdgeInsetsVertical = .init(15)

    // MARK: Properties - Content
    /// Content margins.
    public var contentMargins: EdgeInsets = .init()

    /// Edges on which content has safe area margins.
    public var contentSafeAreaEdges: Edge.Set = []

    /// Indicates if sheet resizes content based on its visible frame.
    ///
    /// Can be used for scrollable content.
    /// Optionally, add `bottom` to `contentSafeAreaEdges` to ensure that scrollable content always has bottom safe area inset.
    public var autoresizesContent: Bool = false

    /// Indicates if bottom sheet can be resized by dragging outside the header.
    ///
    /// Setting to `true` may cause issues with scrollable views.
    ///
    /// Has no effect on fixed bottom sheet.
    public var contentIsDraggable: Bool = false

    // MARK: Properties - Dismiss Type
    /// Method of dismissing modal.
    public var dismissType: DismissType = .default

    // MARK: Properties - Transition - Appear
    /// Appear animation.
    public var appearAnimation: Animation? = .easeInOut(duration: 0.3)

    // MARK: Properties - Transition - Disappear
    /// Disappear animation.
    ///
    /// This is a standard disappear animation. Other dismiss methods, such as swipe, are handled elsewhere.
    public var disappearAnimation: Animation? = .easeInOut(duration: 0.3)

    // MARK: Properties - Transition - Swipe Dismiss
    /// Ratio of distance to drag bottom sheet by, past the min height, relative to it, to initiate dismiss.
    ///
    /// Has no effect unless `dismissType` includes `swipe`.
    public var swipeDismissDistanceMinHeightRatio: CGFloat = 0.1

    func swipeDismissDistance(containerHeight: CGFloat, heights: Heights) -> CGFloat {
        swipeDismissDistanceMinHeightRatio * heights.min.toAbsolute(dimension: containerHeight)
    }

    /// Swipe dismiss animation.
    ///
    /// Has no effect unless `dismissType` includes `swipe`.
    public var swipeDismissAnimation: Animation? = .easeInOut(duration: 0.15)

    // MARK: Properties - Transition - Snap
    /// Velocity at which sheet snaps to next height, regardless of sufficient distance traveled.
    public var velocityToSnapToNextHeight: CGFloat = 600

    /// Height snapping animation between `min`, `ideal`, and `max` states.
    public var heightSnapAnimation: Animation = .interpolatingSpring(
        mass: 1,
        stiffness: 300,
        damping: 30,
        initialVelocity: 1
    )

    // MARK: Properties - Keyboard Responsiveness
    /// Indicates if keyboard is dismissed when interface orientation changes.
    public var dismissesKeyboardWhenInterfaceOrientationChanges: Bool = true

    // MARK: Properties - Shadow
    /// Shadow color.
    public var shadowColor: Color = .black.opacity(0.15)

    /// Shadow radius.
    public var shadowRadius: CGFloat = 10

    /// Shadow offset.
    public var shadowOffset: CGPoint = .zero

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
    /// Size group.
    public typealias SizeGroup = ModalComponentSizeGroup<Size>

    /// Size.
    @MemberwiseInitializable(
        comment: "/// Initializes `Size`."
    )
    nonisolated public struct Size: Equatable, Sendable {
        /// Width.
        public var width: AbsoluteFractionMeasurement

        /// Heights.
        public var heights: Heights
    }

    /// Heights.
    ///
    /// Values used here may not represent actual values used in Bottom Sheet.
    /// If `ideal` is greater than `max`, it will be clamped to `max`.
    /// If `min` is greater than `ideal`, it will be clamped to `ideal`.
    nonisolated public struct Heights: Equatable, Sendable {
        // MARK: Properties - Values
        /// Minimum height.
        public var min: AbsoluteFractionMeasurement

        /// Ideal height.
        public var ideal: AbsoluteFractionMeasurement

        /// Maximum height.
        public var max: AbsoluteFractionMeasurement

        // MARK: Initializers
        /// Initializes `Heights` with values.
        public init(
            min: AbsoluteFractionMeasurement,
            ideal: AbsoluteFractionMeasurement,
            max: AbsoluteFractionMeasurement
        ) {
            self.min = min
            self.ideal = ideal
            self.max = max
        }

        /// Initializes `Heights` with absolute values.
        public static func absolute(
            min: CGFloat,
            ideal: CGFloat,
            max: CGFloat
        ) -> Self {
            self.init(
                min: .absolute(min),
                ideal: .absolute(ideal),
                max: .absolute(max)
            )
        }

        /// Initializes `Heights` with absolute values.
        public static func absolute(_ value: CGFloat) -> Self {
            self.init(
                min: .absolute(value),
                ideal: .absolute(value),
                max: .absolute(value)
            )
        }

        /// Initializes `Heights` with fractional values, relative to container.
        public static func fraction(
            min: CGFloat,
            ideal: CGFloat,
            max: CGFloat
        ) -> Self {
            self.init(
                min: .fraction(min),
                ideal: .fraction(ideal),
                max: .fraction(max)
            )
        }

        /// Initializes `Heights` with fractional values, relative to container.
        public static func fraction(_ value: CGFloat) -> Self {
            self.init(
                min: .fraction(value),
                ideal: .fraction(value),
                max: .fraction(value)
            )
        }

        static var zero: Self {
            .absolute(0)
        }

        // MARK: Flags
        func isResizable(containerHeight: CGFloat) -> Bool {
            min.toAbsolute(dimension: containerHeight) !=
                ideal.toAbsolute(dimension: containerHeight) ||
            ideal.toAbsolute(dimension: containerHeight) !=
                max.toAbsolute(dimension: containerHeight)
        }

        func isFixed(containerHeight: CGFloat) -> Bool {
            min.toAbsolute(dimension: containerHeight) ==
                ideal.toAbsolute(dimension: containerHeight) &&
            ideal.toAbsolute(dimension: containerHeight) ==
                max.toAbsolute(dimension: containerHeight)
        }

        // MARK: Offsets
        func minOffset(containerHeight: CGFloat) -> CGFloat {
            containerHeight - min.toAbsolute(dimension: containerHeight)
        }

        func idealOffset(containerHeight: CGFloat) -> CGFloat {
            containerHeight - ideal.toAbsolute(dimension: containerHeight)
        }

        func maxOffset(containerHeight: CGFloat) -> CGFloat {
            containerHeight - max.toAbsolute(dimension: containerHeight)
        }

        func hiddenOffset(containerHeight: CGFloat) -> CGFloat {
            containerHeight
        }

        func draggedOffset(
            _ newOffset: CGFloat,
            containerHeight: CGFloat,
            canSwipeToDismiss: Bool
        ) -> CGFloat {
            switch newOffset {
            case ...maxOffset(containerHeight: containerHeight):
                return maxOffset(containerHeight: containerHeight)

            case minOffset(containerHeight: containerHeight)...:
                if canSwipeToDismiss {
                    return newOffset
                } else {
                    return minOffset(containerHeight: containerHeight)
                }

            default:
                return newOffset
            }
        }

        // MARK: Value Fixing
        func withFixedValues(containerHeight: CGFloat) -> Self {
            let maxFixed: AbsoluteFractionMeasurement = max

            let idealFixed: AbsoluteFractionMeasurement = {
                if
                    ideal.toAbsolute(dimension: containerHeight) <=
                    maxFixed.toAbsolute(dimension: containerHeight)
                {
                    ideal
                } else {
                    maxFixed
                }
            }()

            let minFixed: AbsoluteFractionMeasurement = {
                if
                    min.toAbsolute(dimension: containerHeight) <=
                    idealFixed.toAbsolute(dimension: containerHeight)
                {
                    min
                } else {
                    idealFixed
                }
            }()

            return Self(
                min: minFixed,
                ideal: idealFixed,
                max: maxFixed
            )
        }
    }

    /// State-bound colors.
    public typealias StateColors = GenericStateModel_EnabledPressedDisabled<Color>

    /// Dismiss type.
    @OptionSetRepresentation
    nonisolated public struct DismissType: Sendable {
        // MARK: Initializers
        /// Default value.
        public static var `default`: Self {
            .swipe
        }

        // MARK: Types
        nonisolated private enum Options: Int {
            case backTap
            case swipe
        }
    }
}

@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension VBottomSheetAppearance {
    /// Hides drag indicator.
    ///
    /// It's worth considering setting `contentIsDraggable` to `true`.
    public mutating func hideDragIndicator() {
        dragIndicatorSize.height = 0
    }

    /// Draws background with untinted Liquid Glass, and removes shadow.
    @available(anyAppleOS 26.0, *)
    public mutating func applyGlassBackgroundStyle() {
        backgroundSurfaceStyle = .glass(.regular) // Untinted, as opaque background color would turn glass into a solid slab

        shadowColor = .clear
    }
}
