//
//  VBouncingMarquee.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 24.02.23.
//

import OSLog
public import SwiftUI
import VCore

/// Container component that automatically scrolls and bounces its content edge-to-edge.
///
///     var body: some View {
///         VBouncingMarquee(
///             appearance: VBouncingMarqueeAppearance {
///                 $0.applyInsettedGradientMask()
///             }
///         ) {
///             HStack {
///                 Image(systemName: "swift")
///                 Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit.")
///             }
///             .drawingGroup() // For `Image`
///         }
///     }
///
public struct VBouncingMarquee<Content>: View where Content: View {
    // MARK: Properties - Appearance
    private let appearance: VBouncingMarqueeAppearance

    private var animation: Animation {
        BasicAnimation(
            curve: appearance.animationCurve,
            duration: appearance.animationDurationType.toDuration(width: animationDistance),
            delay: appearance.animationDelay
        )
        .toSwiftUIAnimation
        .repeatForever(autoreverses: true)
        .delay(appearance.animationInitialDelay)
    }

    // MARK: Properties - State
    private var isAnimatable: Bool {
        containerWidth > 0 && // Before measurement, a non-zero `inset` alone would pass the check below
        contentSize.width > 0 &&
        animationDistance > 0
    }

    // A `repeatForever(autoreverses:)` animation keeps its original bounds
    // after a re-measure or a container resize.
    // Tying the animation to the distance it was started for
    // restarts it whenever the distance changes.
    @State private var animatingDistance: CGFloat?
    private var isAnimating: Bool { animatingDistance == animationDistance }

    // MARK: Properties - Content
    private let content: () -> Content

    // MARK: Properties - Layout
    @State private var containerWidth: CGFloat = 0
    @State private var contentSize: CGSize = .zero

    // MARK: Initializers
    /// Initializes `VBouncingMarquee` content.
    public init(
        appearance: VBouncingMarqueeAppearance = .init(),
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.appearance = appearance
        self.content = content
    }

    // MARK: Body
    public var body: some View {
        Color.clear
            .frame(height: contentSize.height)
            .onGeometryChange(of: { $0.size.width }) { containerWidth = $0 }
            .overlay { marqueeContentView }
            .mask { gradientMask }
            .clipped() // Clips off-bound content. Also clips shadows. But, even without this, `mask(_:)` would clip shadows.
    }

    @ViewBuilder
    private var marqueeContentView: some View {
        if isAnimatable {
            contentView
                .offset(x: offsetDynamic)
                .animation(animation, value: isAnimating)
                .id(animationDistance) // Discards the in-flight animation
                .task { // `onAppear(perform:)` causes UI glitches
                    animatingDistance = animationDistance
                }

        } else {
            contentView
                .offset(x: offsetStatic)
                .onAppear { animatingDistance = nil }
        }
    }

    private var contentView: some View {
        content()
            .fixedSize(horizontal: true, vertical: false)
            .onGeometryChange(of: { $0.size }) { contentSize = $0 }
            .geometryGroup()
    }

    @ViewBuilder
    private var gradientMask: some View {
        let isMasked: Bool =
            containerWidth > 0 && // Precondition for the layout
            appearance.gradientMaskWidth > 0 &&
            isAnimatable

        if isMasked {
            LinearGradient(
                stops: [
                    Gradient.Stop(
                        color: .black.opacity(appearance.gradientMaskOpacityContainerEdge),
                        location: 0
                    ),
                    Gradient.Stop(
                        color: .black.opacity(appearance.gradientMaskOpacityContentEdge),
                        location: appearance.gradientMaskWidth/containerWidth
                    ),
                    Gradient.Stop(
                        color: .black.opacity(appearance.gradientMaskOpacityContentEdge),
                        location: 1 - appearance.gradientMaskWidth/containerWidth
                    ),
                    Gradient.Stop(
                        color: .black.opacity(appearance.gradientMaskOpacityContainerEdge),
                        location: 1
                    )
                ],
                startPoint: .leading,
                endPoint: .trailing
            )

        } else {
            Color.black
        }
    }

    // MARK: Helpers
    // Animation Distance
    private var animationDistance: CGFloat {
        (contentSize.width + 2*appearance.inset) - containerWidth
    }

    // Offsets
    private var offsetDynamic: CGFloat {
        let offset: CGFloat = (contentSize.width - containerWidth)/2 + appearance.inset

        switch (appearance.scrollDirection, isAnimating) {
        case (.leftToRight, false): return offset
        case (.leftToRight, true): return -offset
        case (.rightToLeft, false): return -offset
        case (.rightToLeft, true): return offset
        @unknown default:
            Logger.default.fault(
                "Unhandled 'LayoutDirection' '\(String(describing: appearance.scrollDirection))' in 'VBouncingMarquee'"
            )
            return 0
        }
    }

    private var offsetStatic: CGFloat {
        let offset: CGFloat = (contentSize.width - containerWidth)/2 + appearance.inset

        switch appearance.alignmentStationary {
        case .leading: return offset
        case .center: return 0
        case .trailing: return -offset
        default:
            Logger.default.error(
                "Unhandled 'HorizontalAlignment' '\(String(describing: appearance.alignmentStationary))' in 'VBouncingMarquee'"
            )
            return 0
        }
    }
}

#if DEBUG

#Preview("Default") {
    PreviewContainer {
        VBouncingMarquee {
            marqueeContentSmall
        }

        VBouncingMarquee {
            marqueeContent
        }

        VBouncingMarquee(
            appearance: VBouncingMarqueeAppearance { $0.applyInsettedGradientMask() }
        ) {
            marqueeContent
        }
    }
}

#Preview("Scroll Directions") {
    PreviewContainer {
        PreviewRow("Left-to-Right") {
            VBouncingMarquee(
                appearance: VBouncingMarqueeAppearance {
                    $0.scrollDirection = .leftToRight
                }
            ) {
                marqueeContent
            }
        }

        PreviewRow("Right-to-Left") {
            VBouncingMarquee(
                appearance: VBouncingMarqueeAppearance {
                    $0.scrollDirection = .rightToLeft
                }
            ) {
                marqueeContent
            }
        }
    }
}

#endif
