//
//  VRangeSlider.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/12/21.
//

import OSLog
public import SwiftUI
import VCore

/// Value picker component that selects values from a bounded linear range of values to represent a range.
///
///     @State private var value: ClosedRange<Double> = 0.3...0.8
///
///     var body: some View {
///         VRangeSlider(
///             difference: 0.1,
///             value: $value
///         )
///     }
///
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
public struct VRangeSlider: View {
    // MARK: Properties - Appearance
    private let appearance: VRangeSliderAppearance

    @Environment(\.layoutDirection) private var layoutDirection: LayoutDirection
    @Environment(\.displayScale) private var displayScale: CGFloat

    @State private var sliderSize: CGSize = .zero

    // MARK: State
    @Environment(\.isEnabled) private var isEnabled: Bool
    private var internalState: VRangeSliderInternalState {
        .init(isEnabled: isEnabled)
    }

    // MARK: Properties - Values
    private let range: ClosedRange<Double>
    private let difference: Double
    private let step: Double?
    @Binding private var progress: ClosedRange<Double>

    // MARK: Properties - Actions
    private let onChange: ((Bool) -> Void)?

    // MARK: Initializers
    /// Initializes `VRangeSlider` with difference, and low and high values.
    public init<V>(
        appearance: VRangeSliderAppearance = .init(),
        range: ClosedRange<V> = 0...1,
        difference: V,
        step: V? = nil,
        value: Binding<ClosedRange<V>>,
        onChange: ((Bool) -> Void)? = nil
    )
        where
            V: BinaryFloatingPoint,
            V.Stride: BinaryFloatingPoint
    {
        Self.validate(value: value.wrappedValue, difference: difference, step: step)

        self.appearance = appearance

        let range: ClosedRange = .init(
            lower: Double(range.lowerBound),
            upper: Double(range.upperBound)
        )
        self.range = range

        self.difference = Double(difference)

        let step: Double? = step.map { Double($0) }
        self.step = step

        self._progress = Binding(
            get: {
                let valueLower: Double = .init(value.wrappedValue.lowerBound)
                let valueUpper: Double = .init(value.wrappedValue.upperBound)

                guard
                    valueLower.isFinite,
                    valueUpper.isFinite,
                    range.lowerBound.isFinite,
                    range.upperBound.isFinite,
                    range.upperBound > range.lowerBound
                else {
                    return range
                }

                return ClosedRange( // Step rounding is left to dragging, as rounding both bounds here can collapse their difference
                    lower: valueLower.clamped(to: range),
                    upper: valueUpper.clamped(to: range)
                )
            },
            set: {
                var lower: V = .init($0.lowerBound)
                if Double(lower) > $0.lowerBound { lower = lower.nextDown } // Rounds outward, as conversion to a narrower type can reduce the difference

                var upper: V = .init($0.upperBound)
                if Double(upper) < $0.upperBound { upper = upper.nextUp }

                value.wrappedValue = lower...upper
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

            thumbView(.low)

            thumbView(.high)
        }
        .onGeometryChange(of: { $0.size }) { sliderSize = $0 }
        .applyIf(appearance.appliesProgressAnimation) { $0.animation(appearance.progressAnimation, value: progress) }
    }

    private var trackView: some View {
        Rectangle()
            .foregroundStyle( appearance.trackColors.value(for: internalState))
    }

    private var progressView: some View {
        Rectangle()
            .padding(appearance.direction.toEdgeSet, progressWidth(.low))
            .padding(appearance.direction.reversed().toEdgeSet, progressWidth(.high))
            .foregroundStyle(appearance.progressColors.value(for: internalState))
    }

    @ViewBuilder
    private var borderView: some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(appearance.borderColors.value(for: internalState), lineWidth: borderWidth)
        }
    }

    @ViewBuilder
    private func thumbView(
        _ thumb: VRangeSliderThumb
    ) -> some View {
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
                            thumbOffset(thumb).withOppositeSign(appearance.direction.isReversed)
                        } else {
                            0
                        }
                    }(),
                    y: {
                        if appearance.direction.isHorizontal {
                            0
                        } else {
                            thumbOffset(thumb).withOppositeSign(appearance.direction.isReversed)
                        }
                    }()
                )
            }
            .frame( // Must be put into group, as content already has frame
                maxWidth: appearance.direction.isHorizontal ? .infinity : nil,
                maxHeight: appearance.direction.isHorizontal ? nil : .infinity,
                alignment: appearance.direction.toAlignment
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { dragChanged(dragValue: $0, thumb: thumb) }
                    .onEnded { _ in dragEnded() }
            )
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
                .strokeBorder(appearance.thumbBorderColors.value(for: internalState), lineWidth: borderWidth)
        }
    }

    // MARK: Drag
    private func dragChanged(
        dragValue: DragGesture.Value,
        thumb: VRangeSliderThumb
    ) {
        let dragValue: Double = dragValue.location.coordinate(isX: appearance.direction.isHorizontal)

        guard
            let width: CGFloat = sliderSize.dimension(isWidth: appearance.direction.isHorizontal).nonZero
        else {
            return
        }

        let isReversed: Bool = appearance.direction.isReversed != (appearance.direction.isHorizontal && layoutDirection.isRightToLeft) // Drag coordinates are physical, and only horizontal directions mirror in RTL

        let ratio: Double = (dragValue / width).invertedFromMax(1, if: isReversed) // Ratio is inverted, as inverting value breaks a non-zero `range.lowerBound`

        var progress: Double = range.lowerBound + ratio * range.boundRange

        switch thumb {
        case .low:
            let maxProgress: Double = Swift::min(
                (self.progress.upperBound - difference).roundedDownWithStep(step, from: range.lowerBound),
                range.upperBound
            )

            progress.clamp(
                min: range.lowerBound,
                max: Swift::max(maxProgress, range.lowerBound), // Guards against an inverted clamping range
                step: step
            )

        case .high:
            let minProgress: Double = Swift::max(
                (self.progress.lowerBound + difference).roundedUpWithStep(step, from: range.lowerBound),
                range.lowerBound
            )

            progress.clamp(
                min: Swift::min(minProgress, range.upperBound), // Guards against an inverted clamping range
                max: range.upperBound,
                step: step
            )
        }

        switch thumb {
        case .low: setProgressLow(to: progress)
        case .high: setProgressHigh(to: progress)
        }

        onChange?(true)
    }

    private func dragEnded() {
        onChange?(false)
    }

    // MARK: Actions
    private func setProgressLow(
        to progress: Double
    ) {
        self.progress = progress...self.progress.upperBound
    }

    private func setProgressHigh(
        to progress: Double
    ) {
        self.progress = self.progress.lowerBound...progress
    }

    // MARK: Progress Width
    private func progressWidth(
        _ thumb: VRangeSliderThumb
    ) -> CGFloat {
        let value: CGFloat = {
            // swiftlint:disable redundant_self
            switch thumb {
            case .low: self.progress.lowerBound - self.range.lowerBound
            case .high: self.progress.upperBound - self.range.lowerBound
            }
            // swiftlint:enable redundant_self
        }()

        guard
            let boundRange: Double = range.boundRange.nonZero
        else {
            return 0
        }

        let width: CGFloat = sliderSize.dimension(isWidth: appearance.direction.isHorizontal)

        let progressWidth: CGFloat = {
            switch thumb {
            case .low: (value / boundRange) * width
            case .high: ((boundRange - value) / boundRange) * width
            }
        }()

        guard progressWidth.isFinite else { return 0 } // Guards against a non-finite `range`

        return progressWidth
    }

    // MARK: Thumb Offset
    private func thumbOffset(
        _ thumb: VRangeSliderThumb
    ) -> CGFloat {
        let progressWidth: CGFloat = progressWidth(thumb)

        guard
            let thumbWidth: CGFloat = appearance.thumbSize.dimension(isWidth: appearance.direction.isHorizontal).nonZero
        else {
            return 0
        }

        let width: CGFloat = sliderSize.dimension(isWidth: appearance.direction.isHorizontal)

        switch thumb {
        case .low: return progressWidth - thumbWidth / 2
        case .high: return width - progressWidth - thumbWidth / 2
        }
    }

    // MARK: Validation
    private static func validate<V>(
        value: ClosedRange<V>,
        difference: V,
        step: V?
    )
        where
            V: BinaryFloatingPoint,
            V.Stride: BinaryFloatingPoint
    {
        guard value.boundRange >= difference - V.ulpOfOne else {
            Logger.default.critical("Difference between 'value.upperBound' and 'value.lowerBound' must be greater than or equal to 'difference' in 'VRangeSlider'")
            fatalError()
        }

        guard step != 0 else {
            Logger.default.critical("'step' cannot be '0' in 'VRangeSlider'")
            fatalError()
        }
    }
}

nonisolated extension Double {
    // `base` anchors the step grid to `range.lowerBound`, matching `clamped(to:step:)`
    fileprivate func roundedUpWithStep(
        _ step: Double?,
        from base: Double
    ) -> Double {
        guard let step else { return self }
        return base + ceil((self - base) / step) * step
    }

    fileprivate func roundedDownWithStep(
        _ step: Double?,
        from base: Double
    ) -> Double {
        guard let step else { return self }
        return base + floor((self - base) / step) * step
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var value: ClosedRange<Double> = 0.1...0.8

    PreviewContainer {
        VRangeSlider(
            difference: 0.1,
            value: $value
        )
        .padding(.horizontal)
    }
}

#Preview("States") {
    PreviewContainer {
        PreviewRow("Enabled") {
            VRangeSlider(
                difference: 0.1,
                value: .constant(0.1...0.8)
            )
            .padding(.horizontal)
        }

        PreviewRow("Disabled") {
            VRangeSlider(
                difference: 0.1,
                value: .constant(0.1...0.8)
            )
            .disabled(true)
            .padding(.horizontal)
        }
    }
}

#Preview("Layout Directions") {
    @Previewable @State var value: ClosedRange<Double> = 0.1...0.8

    let difference: Double = 0.1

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
            VRangeSlider(
                appearance: VRangeSliderAppearance {
                    $0.direction = .leftToRight
                },
                difference: difference,
                value: $value
            )
            .frame(width: length)
        }

        PreviewRow("Right-to-Left") {
            VRangeSlider(
                appearance: VRangeSliderAppearance {
                    $0.direction = .rightToLeft
                },
                difference: difference,
                value: $value
            )
            .frame(width: length)
        }

        HStack(spacing: 20) {
            PreviewRow("Top-to-Bottom") {
                VRangeSlider(
                    appearance: VRangeSliderAppearance {
                        $0.direction = .topToBottom
                    },
                    difference: difference,
                    value: $value
                )
                .frame(height: length)
            }

            PreviewRow("Bottom-to-Top") {
                VRangeSlider(
                    appearance: VRangeSliderAppearance {
                        $0.direction = .bottomToTop
                    },
                    difference: difference,
                    value: $value
                )
                .frame(height: length)
            }
        }
    }
}

#Preview("Step") {
    @Previewable @State var value: ClosedRange<Double> = 0.1...0.8

    PreviewContainer {
        VRangeSlider(
            difference: 0.1,
            step: 0.1,
            value: $value
        )
        .padding(.horizontal)
    }
}

#Preview("Custom Range") {
    @Previewable @State var value: ClosedRange<Double> = 12...18

    PreviewContainer {
        PreviewRow("Left-to-Right") {
            VRangeSlider(
                range: 10...20,
                difference: 1,
                value: $value
            )
            .padding(.horizontal)
        }

        PreviewRow("Right-to-Left") {
            VRangeSlider(
                appearance: VRangeSliderAppearance {
                    $0.direction = .rightToLeft
                },
                range: 10...20,
                difference: 1,
                value: $value
            )
            .padding(.horizontal)
        }
    }
}

#endif

#endif
