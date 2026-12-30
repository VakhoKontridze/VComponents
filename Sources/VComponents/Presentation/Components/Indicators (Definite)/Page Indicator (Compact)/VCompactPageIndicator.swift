//
//  VCompactPageIndicator.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 2/6/21.
//

import OSLog
public import SwiftUI
public import VCore

/// Indicator component that represents selection in page control in compact fashion.
///
///     @State private var current: Int = 4
///     private let total: Int = 10
///
///     var body: some View {
///         VCompactPageIndicator(
///             current: current,
///             total: total
///         )
///     }
///
/// Direction can be changed via `direction` in Appearance.
///
///     var body: some View {
///         VCompactPageIndicator(
///             appearance: VCompactPageIndicatorAppearance {
///                 $0.direction = .topToBottom
///             },
///             current: current,
///             total: total
///         )
///     }
///
/// Dots can be fully customized. For instance, we can get a "bullet" shape.
/// `frame()` modifier shouldn't be applied to the dot itself.
///
///     private let pageIndicatorAppearance: VCompactPageIndicatorAppearance = .init {
///         $0.dotWidth *= 2
///         $0.dotHeight *= 2
///     }
///
///     var body: some View {
///         VCompactPageIndicator(
///             appearance: pageIndicatorAppearance,
///             current: current,
///             total: total
///         ) { (internalState, _) in
///             ZStack {
///                 Circle()
///                     .stroke(lineWidth: 1)
///                     .padding(1)
///
///                 Circle()
///                     .padding(3)
///             }
///             .foregroundStyle(pageIndicatorAppearance.dotColors.value(for: internalState))
///         }
///         .padding()
///     }
///
public struct VCompactPageIndicator<CustomDotContent>: View where CustomDotContent: View {
    // MARK: Properties - Appearance
    private let appearance: VCompactPageIndicatorAppearance

    // MARK: Properties - State
    private func dotInternalState(_ index: Int) -> VCompactPageIndicatorDotInternalState {
        .init(isSelected: index == geometry.current)
    }

    // MARK: Properties - Parameters
    private let current: Int
    private let total: Int

    // MARK: Properties - Dot Content
    private let dotContent: VCompactPageIndicatorDotContent<CustomDotContent>

    // MARK: Initializers
    /// Initializes `VCompactPageIndicator` with total and current index.
    ///
    /// Negative `total` is treated as `0`.
    /// Negative `current` is treated as the first index, and one past the last as the last.
    public init(
        appearance: VCompactPageIndicatorAppearance = .init(),
        current: Int,
        total: Int
    )
        where CustomDotContent == Never
    {
        self.appearance = appearance
        self.current = current
        self.total = total
        self.dotContent = .standard
    }

    /// Initializes `VCompactPageIndicator` with current index, total number, and custom dot content.
    ///
    /// Negative `total` is treated as `0`.
    /// Negative `current` is treated as the first index, and one past the last as the last.
    public init(
        appearance: VCompactPageIndicatorAppearance = .init(),
        current: Int,
        total: Int,
        @ViewBuilder dotContent customDotContent: @escaping (_ internalState: VCompactPageIndicatorDotInternalState, _ index: Int) -> CustomDotContent
    ) {
        self.appearance = appearance
        self.current = current
        self.total = total
        self.dotContent = .custom(builder: customDotContent)
    }

    // MARK: Body
    public var body: some View {
        if isValid {
            // `VPageIndicator` is needed, because if total number of dots are not more that visible,
            // `0`-sized dots would offset the page indicator
            if geometry.total > geometry.visible {
                compactBody

            } else {
                VPageIndicator<CustomDotContent>(
                    appearance: appearance.standardPageIndicatorAppearance,
                    current: geometry.current,
                    total: geometry.total,
                    dotContent: {
                        switch dotContent {
                        case .standard: .standard
                        case .custom(let builder): .custom(builder: builder)
                        }
                    }()
                )
            }
        }
    }

    private var compactBody: some View {
        let size: CGSize = .init(width: geometry.visibleWidth, height: appearance.dotHeight)
            .withReversedDimensions(appearance.direction.isVertical)

        let range: [Int] = (0..<geometry.total)
            .reversedArray(appearance.direction.isReversed)

        let layout: AnyLayout = appearance
            .direction
            .stackLayout(spacing: appearance.spacing)

        return layout {
            ForEach(
                range,
                id: \.self,
                content: dotContentView
            )
        }
        .frame(size: size)
        .offset(
            x: appearance.direction.isHorizontal ? geometry.offset : 0,
            y: appearance.direction.isHorizontal ? 0 : geometry.offset
        )
        .clipped() // Clips off-bound dots
        .applyIf(appearance.appliesTransitionAnimation) { $0.animation(appearance.transitionAnimation, value: geometry.current) }
    }

    private func dotContentView(index: Int) -> some View {
        let internalState: VCompactPageIndicatorDotInternalState = dotInternalState(index)

        return Group {
            switch dotContent {
            case .standard:
                ZStack {
                    RoundedRectangle(cornerRadius: appearance.dotCornerRadii.value(for: internalState))
                        .foregroundStyle(appearance.dotColors.value(for: internalState))

                    let borderWidth: CGFloat = appearance.dotBorderWidths.value(for: internalState)
                    if borderWidth > 0 {
                        RoundedRectangle(cornerRadius: appearance.dotCornerRadii.value(for: internalState))
                            .strokeBorder(appearance.dotBorderColors.value(for: internalState), lineWidth: borderWidth)
                    }
                }

            case .custom(let builder):
                builder(internalState, index)
            }
        }
        .frame(
            width: appearance.direction.isHorizontal ? appearance.dotWidth : appearance.dotHeight,
            height: appearance.direction.isHorizontal ? appearance.dotHeight : appearance.dotWidth
        )
        .scaleEffect(geometry.scale(index: index))
    }

    // MARK: Helpers
    private var geometry: VCompactPageIndicatorGeometry {
        .init(
            current: current,
            total: total,
            visible: appearance.visibleDots,
            center: appearance.centerDots,
            dotWidth: appearance.dotWidth,
            spacing: appearance.spacing,
            edgeDotScale: appearance.edgeDotScale,
            direction: appearance.direction
        )
    }

    private var isValid: Bool {
        switch geometry.validationFailure {
        case nil:
            return true

        case .visibleIsEven:
            Logger.default.error("'visible' count must be odd in 'VCompactPageIndicator'")
            return false

        case .centerIsEven:
            Logger.default.error("'center' count must be odd in 'VCompactPageIndicator'")
            return false

        case .visibleIsNotGreaterThanCenter:
            Logger.default.error("'visible' must be greater than 'center' in 'VCompactPageIndicator'")
            return false
        }
    }
}

#if DEBUG

#Preview("Default") {
    @Previewable @State var current: Int = 0
    let total: Int = 10

    PreviewContainer {
        VCompactPageIndicator(current: current, total: total)
    }
    .onReceiveOfTimerIncrement($current, total: total-1)
}

#Preview("Layout Directions") {
    @Previewable @State var current: Int = 0
    let total: Int = 10

    PreviewContainer {
        PreviewRow("Left-to-Right") {
            VCompactPageIndicator(
                appearance: VCompactPageIndicatorAppearance {
                    $0.direction = .leftToRight
                },
                current: current,
                total: total
            )
        }

        PreviewRow("Right-to-Left") {
            VCompactPageIndicator(
                appearance: VCompactPageIndicatorAppearance {
                    $0.direction = .rightToLeft
                },
                current: current,
                total: total
            )
        }

        HStack(spacing: 20) {
            PreviewRow("Top-to-Bottom") {
                VCompactPageIndicator(
                    appearance: VCompactPageIndicatorAppearance {
                        $0.direction = .topToBottom
                    },
                    current: current,
                    total: total
                )
            }

            PreviewRow("Bottom-to-Top") {
                VCompactPageIndicator(
                    appearance: VCompactPageIndicatorAppearance {
                        $0.direction = .bottomToTop
                    },
                    current: current,
                    total: total
                )
            }
        }
    }
    .onReceiveOfTimerIncrement($current, total: total-1)
}

#Preview("Zero") {
    PreviewContainer {
        VCompactPageIndicator(current: 0, total: 0)
    }
}

#endif
