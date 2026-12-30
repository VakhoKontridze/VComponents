//
//  VPageIndicator.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 2/6/21.
//

public import SwiftUI
public import VCore

/// Indicator component that represents selection in page control.
///
///     @State private var current: Int = 4
///     private let total: Int = 10
///
///     var body: some View {
///         VPageIndicator(
///             current: current,
///             total: total
///         )
///     }
///
/// Direction can be changed via `direction` in Appearance.
///
///     var body: some View {
///         VPageIndicator(
///             appearance: VPageIndicatorAppearance {
///                 $0.direction = .topToBottom
///             },
///             current: current,
///             total: total
///         )
///     }
///
/// Component can dynamically switch to `VCompactPageIndicator` using `ViewThatFits`.
///
///     var body: some View {
///         ViewThatFits(in: .horizontal) {
///             VPageIndicator(
///                 current: current,
///                 total: total
///             )
///
///             VCompactPageIndicator(
///                 current: current,
///                 total: total
///             )
///         }
///     }
///
/// Dots can be fully customized. For instance, we can get a "bullet" shape.
/// `frame()` modifier shouldn't be applied to the dot itself.
///
///     private let pageIndicatorAppearance: VPageIndicatorAppearance = .init {
///         $0.dotWidths = VPageIndicatorAppearance.DotStateOptionalDimensions(16)
///         $0.dotHeights = VPageIndicatorAppearance.DotStateDimensions(16)
///     }
///
///     var body: some View {
///         VPageIndicator(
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
///     }
///
/// Component can be stretched on its primary axis by removing primary dimension.
/// Standard circular shape doesn't support stretching.
///
///     private let pageIndicatorAppearance: VPageIndicatorAppearance = .init {
///         $0.dotWidths = VPageIndicatorAppearance.DotStateOptionalDimensions(nil)
///         $0.dotHeights = VPageIndicatorAppearance.DotStateDimensions(4)
///     }
///
///     var body: some View {
///         VPageIndicator(
///             appearance: pageIndicatorAppearance,
///             current: current,
///             total: total
///         ) { (internalState, _) in
///             RoundedRectangle(cornerRadius: 2)
///                 .foregroundStyle(pageIndicatorAppearance.dotColors.value(for: internalState))
///         }
///         .padding()
///     }
///
public struct VPageIndicator<CustomDotContent>: View where CustomDotContent: View {
    // MARK: Properties - Appearance
    private let appearance: VPageIndicatorAppearance

    // MARK: Properties - State
    private func dotInternalState(_ index: Int) -> VPageIndicatorDotInternalState {
        .init(isSelected: index == math.current)
    }

    // MARK: Properties - Parameters
    private let current: Int
    private let total: Int

    // MARK: Properties - Dot Content
    private let dotContent: VPageIndicatorDotContent<CustomDotContent>

    // MARK: Initializers - Internal
    init(
        appearance: VPageIndicatorAppearance,
        current: Int,
        total: Int,
        dotContent: VPageIndicatorDotContent<CustomDotContent>
    ) {
        self.appearance = appearance
        self.current = current
        self.total = total
        self.dotContent = dotContent
    }

    // MARK: Initializers - Public
    /// Initializes `VPageIndicator` with total and current index.
    ///
    /// Negative `total` is treated as `0`.
    /// Negative `current` is treated as the first index, and one past the last as the last.
    public init(
        appearance: VPageIndicatorAppearance = .init(),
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

    /// Initializes `VPageIndicator` with current index, total number, and custom dot content.
    ///
    /// Negative `total` is treated as `0`.
    /// Negative `current` is treated as the first index, and one past the last as the last.
    public init(
        appearance: VPageIndicatorAppearance = .init(),
        current: Int,
        total: Int,
        @ViewBuilder dotContent customDotContent: @escaping (_ internalState: VPageIndicatorDotInternalState, _ index: Int) -> CustomDotContent
    ) {
        self.appearance = appearance
        self.current = current
        self.total = total
        self.dotContent = .custom(builder: customDotContent)
    }

    // MARK: Body
    public var body: some View {
        let range: [Int] = math.indices(isReversed: appearance.direction.isReversed)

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
        .applyIf(appearance.appliesTransitionAnimation) { $0.animation(appearance.transitionAnimation, value: math.current) }
    }

    private func dotContentView(index: Int) -> some View {
        let internalState: VPageIndicatorDotInternalState = dotInternalState(index)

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
            width: {
                if appearance.direction.isHorizontal {
                    appearance.dotWidths.value(for: internalState)
                } else {
                    appearance.dotHeights.value(for: internalState)
                }
            }(),
            height: {
                if appearance.direction.isHorizontal {
                    appearance.dotHeights.value(for: internalState)
                } else {
                    appearance.dotWidths.value(for: internalState)
                }
            }()
        )
    }

    // MARK: Helpers
    private var math: VPageIndicatorMath {
        .init(
            current: current,
            total: total
        )
    }
}

#if DEBUG

#Preview("Default") {
    @Previewable @State var current: Int = 0
    let total: Int = 10

    PreviewContainer {
        VPageIndicator(current: current, total: total)
    }
    .onReceiveOfTimerIncrement($current, total: total-1)
}

#Preview("Layout Directions") {
    @Previewable @State var current: Int = 0
    let total: Int = 10

    PreviewContainer {
        PreviewRow("Left-to-Right") {
            VPageIndicator(
                appearance: VPageIndicatorAppearance {
                    $0.direction = .leftToRight
                },
                current: current,
                total: total
            )
        }

        PreviewRow("Right-to-Left") {
            VPageIndicator(
                appearance: VPageIndicatorAppearance {
                    $0.direction = .rightToLeft
                },
                current: current,
                total: total
            )
        }

        HStack(spacing: 20) {
            PreviewRow("Top-to-Bottom") {
                VPageIndicator(
                    appearance: VPageIndicatorAppearance {
                        $0.direction = .topToBottom
                    },
                    current: current,
                    total: total
                )
            }

            PreviewRow("Bottom-to-Top") {
                VPageIndicator(
                    appearance: VPageIndicatorAppearance {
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

#Preview("Different Sizes") {
    @Previewable @State var current: Int = 0
    let total: Int = 10

    PreviewContainer {
        VPageIndicator(
            appearance: VPageIndicatorAppearance {
                $0.dotWidths.selected? *= 3
            },
            current: current,
            total: total
        )
    }
    .onReceiveOfTimerIncrement($current, total: total-1)
}

#Preview("Stretched") {
    @Previewable @State var current: Int = 0
    let total: Int = 10

    let appearance: VPageIndicatorAppearance = .init {
        $0.direction = .leftToRight
        $0.dotWidths = VPageIndicatorAppearance.DotStateOptionalDimensions(nil)
        $0.dotHeights = VPageIndicatorAppearance.DotStateDimensions(4)
    }

    PreviewContainer {
        VPageIndicator(
            appearance: appearance,
            current: current,
            total: total
        ) { (internalState, _) in
            RoundedRectangle(cornerRadius: 2)
                .foregroundStyle(appearance.dotColors.value(for: internalState))
        }
        .padding(.horizontal)
    }
    .onReceiveOfTimerIncrement($current, total: total-1)
}

#Preview("Zero") {
    PreviewContainer {
        VPageIndicator(current: 0, total: 0)
    }
}

#endif
