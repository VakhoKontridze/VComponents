//
//  VSlider.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 19.12.20.
//

public import SwiftUI
import VCore

/// Value picker component that selects value from a bounded linear range of values.
///
///     @State private var value: Double = 0.5
///
///     var body: some View {
///         VSlider(value: $value)
///             .padding()
///     }
///
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
public struct VSlider: View {
    // MARK: Properties - Appearance
    private let appearance: VSliderAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    @Binding private var progress: Double

    private var internalState: VSliderInternalState {
        .init(isEnabled: isEnabled)
    }

    // MARK: Properties - Parameters
    private let range: ClosedRange<Double>
    private let step: Double?
    private let onChange: ((Bool) -> Void)?

    // MARK: Properties - Layout
    @State private var sliderSize: CGSize = .zero

    // MARK: Properties - Drag
    @Environment(\.layoutDirection) private var layoutDirection: LayoutDirection

    // MARK: Initializers
    /// Initializes `VSlider` with value.
    public init<V>(
        appearance: VSliderAppearance = .init(),
        range: ClosedRange<V> = 0...1,
        step: V? = nil,
        value: Binding<V>,
        onChange: ((Bool) -> Void)? = nil
    )
        where
            V: BinaryFloatingPoint,
            V.Stride: BinaryFloatingPoint
    {
        self.appearance = appearance

        let range: ClosedRange<Double> = .init(
            lower: Double(range.lowerBound),
            upper: Double(range.upperBound)
        )
        self.range = range

        let step: Double? = step.map { Double($0) }
        self.step = step

        self._progress = Binding(
            get: {
                let value: Double = .init(value.wrappedValue)

                guard
                    value.isFinite,
                    range.lowerBound.isFinite,
                    range.upperBound.isFinite,
                    range.upperBound > range.lowerBound
                else {
                    return range.lowerBound
                }

                return value.clamped(to: range, step: step)
            },
            set: {
                value.wrappedValue = V($0)
            }
        )

        self.onChange = onChange
    }

    // MARK: Body
    public var body: some View {
        ZStack(alignment: appearance.direction.toAlignment) {
            trackView
                .overlay(alignment: appearance.direction.toAlignment) { progressView }
                .overlay { borderView }
                .compositingGroup() // Prevents `iOS` `27.0` from resolving `progressView`'s corner mask as the final clip
                .clipShape(.rect(cornerRadius: appearance.cornerRadius))
                .frame(
                    width: appearance.direction.isHorizontal ? nil : appearance.height,
                    height: appearance.direction.isHorizontal ? appearance.height : nil
                )

            thumbView
        }
        .onGeometryChange(of: { $0.size }) { sliderSize = $0 }
        .gesture(dragGesture, isEnabled: appearance.bodyIsDraggable)
        .applyIf(appearance.appliesProgressAnimation) {
            $0.animation(appearance.progressAnimation, value: progress)
        }
    }

    private var trackView: some View {
        Rectangle()
            .foregroundStyle(appearance.trackColors.value(for: internalState))
    }

    private var progressView: some View {
        UnevenRoundedRectangle(
            cornerRadii: RectangleCornerRadii(
                trailingCorners: {
                    if appearance.roundsProgressViewTrailingCorners {
                        appearance.cornerRadius
                    } else {
                        0
                    }
                }()
            )
            .cornersAdjustedForDirection(appearance.direction)
        )
        .frame(
            width: appearance.direction.isHorizontal ? progressWidth : nil,
            height: appearance.direction.isHorizontal ? nil : progressWidth
        )
        .foregroundStyle(appearance.progressColors.value(for: internalState))
    }

    @ViewBuilder
    private var borderView: some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(
                    appearance.borderColors.value(for: internalState),
                    lineWidth: borderWidth
                )
        }
    }

    @ViewBuilder
    private var thumbView: some View {
        if
            appearance.thumbSize.width > 0,
            appearance.thumbSize.height > 0
        {
            ZStack { // Used for additional frame
                ZStack {
                    thumbBackgroundView
                    thumbBorderView
                }
                .frame(size: appearance.thumbSize)
                .offset(
                    x: {
                        if appearance.direction.isHorizontal {
                            thumbOffset.withOppositeSign(appearance.direction.isReversed)
                        } else {
                            0
                        }
                    }(),
                    y: {
                        if appearance.direction.isHorizontal {
                            0
                        } else {
                            thumbOffset.withOppositeSign(appearance.direction.isReversed)
                        }
                    }()
                )
            }
            .frame( // Must be put into group, as content already has frame
                maxWidth: appearance.direction.isHorizontal ? .infinity : nil,
                maxHeight: appearance.direction.isHorizontal ? nil : .infinity,
                alignment: appearance.direction.toAlignment
            )
            .allowsHitTesting(appearance.bodyIsDraggable ? false : true) // `true` is default value
            .gesture(dragGesture, isEnabled: !appearance.bodyIsDraggable)
        }
    }

    private var thumbBackgroundView: some View {
        RoundedRectangle(cornerRadius: appearance.thumbCornerRadius)
            .foregroundStyle(appearance.thumbColors.value(for: internalState))
            .shadow(
                color: appearance.thumbShadowColors.value(for: internalState),
                radius: appearance.thumbShadowRadius,
                offset: appearance.thumbShadowOffset // No need to reverse coordinates on shadow
            )
    }

    @ViewBuilder
    private var thumbBorderView: some View {
        let borderWidth: CGFloat = appearance.thumbBorderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.thumbCornerRadius)
                .strokeBorder(
                    appearance.thumbBorderColors.value(for: internalState),
                    lineWidth: borderWidth
                )
        }
    }

    // MARK: Actions
    private func setProgress(progress: Double) {
        self.progress = progress
    }

    // MARK: Gestures
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged(onChangeDrag)
            .onEnded { _ in onEndDrag() }
    }

    private func onChangeDrag(_ dragValue: DragGesture.Value) {
        let value: Double = dragValue.location.coordinate(isX: appearance.direction.isHorizontal)

        guard
            let width: CGFloat = sliderSize
                .dimension(isWidth: appearance.direction.isHorizontal)
                .nonZero
        else {
            return
        }

        // Drag coordinates are physical, and only horizontal directions mirror in RTL
        let isReversed: Bool =
            appearance.direction.isReversed !=
            (appearance.direction.isHorizontal && layoutDirection.isRightToLeft)

        // Ratio is inverted, as inverting value breaks a non-zero `range.lowerBound`
        let ratio: Double = (value / width).invertedFromMax(1, if: isReversed)

        let progress: Double = (ratio * range.boundRange + range.lowerBound)
            .clamped(to: range, step: step)

        setProgress(progress: progress)

        onChange?(true)
    }

    private func onEndDrag() {
        onChange?(false)
    }

    // MARK: Helpers
    // Progress Width
    private var progressWidth: CGFloat {
        let progress: CGFloat = progress - range.lowerBound

        guard let boundRange: Double = range.boundRange.nonZero else {
            return 0
        }

        let width: CGFloat = sliderSize.dimension(isWidth: appearance.direction.isHorizontal)

        let value: CGFloat = (progress / boundRange) * width
        guard value.isFinite else { return 0 } // Guards against a non-finite `range`

        return value
    }

    // Thumb Offset
    private var thumbOffset: CGFloat {
        let thumbWidth: CGFloat = appearance.thumbSize.dimension(
            isWidth: appearance.direction.isHorizontal
        )

        return progressWidth - thumbWidth/2
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var value: Double = 0.5

    PreviewContainer {
        VSlider(value: $value)
            .padding(.horizontal)
    }
}

#Preview("States") {
    PreviewContainer {
        PreviewRow("Enabled") {
            VSlider(value: .constant(0.5))
                .padding(.horizontal)
        }

        PreviewRow("Disabled") {
            VSlider(value: .constant(0.5))
                .disabled(true)
                .padding(.horizontal)
        }

        PreviewHeader("Native")

        PreviewRow("Enabled") {
            Slider(value: .constant(0.5))
                .padding(.horizontal)
        }

        PreviewRow("Disabled") {
            Slider(value: .constant(0.5))
                .disabled(true)
                .padding(.horizontal)
        }
    }
}

#Preview("Layout Directions") {
    @Previewable @State var value: Double = 0.5

    let length: CGFloat = {
#if os(iOS)
        250
#elseif os(macOS)
        200
#else
        fatalError()
#endif
    }()

    PreviewContainer {
        PreviewRow("Left-to-Right") {
            VSlider(
                appearance: VSliderAppearance {
                    $0.direction = .leftToRight
                },
                value: $value
            )
            .frame(width: length)
        }

        PreviewRow("Right-to-Left") {
            VSlider(
                appearance: VSliderAppearance {
                    $0.direction = .rightToLeft
                },
                value: $value
            )
            .frame(width: length)
        }

        HStack(spacing: 20) {
            PreviewRow("Top-to-Bottom") {
                VSlider(
                    appearance: VSliderAppearance {
                        $0.direction = .topToBottom
                    },
                    value: $value
                )
                .frame(height: length)
            }

            PreviewRow("Bottom-to-Top") {
                VSlider(
                    appearance: VSliderAppearance {
                        $0.direction = .bottomToTop
                    },
                    value: $value
                )
                .frame(height: length)
            }
        }
    }
}

#Preview("Step") {
    @Previewable @State var value: Double = 0.5

    PreviewContainer {
        VSlider(step: 0.1, value: $value)
            .padding(.horizontal)
    }
}

#Preview("Custom Range") {
    @Previewable @State var value: Double = 15

    PreviewContainer {
        PreviewRow("VSlider") {
            VSlider(range: 10...20, value: $value)
                .padding(.horizontal)
        }

        PreviewRow("Native") {
            Slider(value: $value, in: 10...20)
                .padding(.horizontal)
        }
    }
}

#Preview("Draggable Body") {
    @Previewable @State var value: Double = 0.5

    PreviewContainer {
        VSlider(
            appearance: VSliderAppearance {
                $0.bodyIsDraggable = true
            },
            value: $value
        )
        .padding(.horizontal)
    }
}

#endif

#endif
