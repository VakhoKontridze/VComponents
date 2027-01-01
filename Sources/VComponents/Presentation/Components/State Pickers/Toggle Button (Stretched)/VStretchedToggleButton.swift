//
//  VStretchedToggleButton.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 25.08.23.
//

public import SwiftUI
public import VCore

/// Stretched state picker component that toggles between `off` and `on` states, and displays label.
///
///     @State private var state: VStretchedToggleButtonState = .on
///
///     var body: some View {
///         VStretchedToggleButton(
///             state: $state,
///             title: "Lorem Ipsum"
///         )
///         .padding()
///     }
///
/// Component can be also initialized with `Bool`.
///
///     @State private var isOn: Bool = true
///
///     var body: some View {
///         VStretchedToggleButton(
///             state: Binding(isOn: $isOn),
///             title: "Lorem Ipsum"
///         )
///         .padding()
///     }
///
/// Component can be radio-ed by ignoring select values in state's `Binding`'s setters.
///
///     @State private var state: VStretchedToggleButtonState = .on
///
///     var body: some View {
///         VStretchedToggleButton(
///             state: Binding(
///                 get: { state },
///                 set: { if $0 == .on { state = $0 } }
///             ),
///             image: Image(systemName: "swift")
///         )
///     }
///
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
public struct VStretchedToggleButton<CustomLabel>: View where CustomLabel: View {
    // MARK: Properties - Appearance
    private let appearance: VStretchedToggleButtonAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    @Binding private var state: VStretchedToggleButtonState

    private func internalState(
        _ baseButtonState: SwiftUIBaseButtonState
    ) -> VStretchedToggleButtonInternalState {
        .init(
            isEnabled: isEnabled,
            isOn: state == .on,
            isPressed: baseButtonState == .pressed
        )
    }

    // MARK: Properties - Label
    private let label: VStretchedToggleButtonLabel<CustomLabel>

    // MARK: Properties - Sensory Feedback
    @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()

    // MARK: Initializers
    /// Initializes `VStretchedToggleButton` with state and title.
    public init(
        appearance: VStretchedToggleButtonAppearance = .init(),
        state: Binding<VStretchedToggleButtonState>,
        title: String
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self._state = state
        self.label = .title(title: title)
    }

    /// Initializes `VStretchedToggleButton` with state and image.
    public init(
        appearance: VStretchedToggleButtonAppearance = .init(),
        state: Binding<VStretchedToggleButtonState>,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self._state = state
        self.label = .image(image: image)
    }

    /// Initializes `VStretchedToggleButton` with state, title, and image.
    public init(
        appearance: VStretchedToggleButtonAppearance = .init(),
        state: Binding<VStretchedToggleButtonState>,
        title: String,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self._state = state
        self.label = .titleAndImage(title: title, image: image)
    }

    /// Initializes `VStretchedToggleButton` with state and custom label.
    public init(
        appearance: VStretchedToggleButtonAppearance = .init(),
        state: Binding<VStretchedToggleButtonState>,
        @ViewBuilder label customLabel: @escaping (VStretchedToggleButtonInternalState) -> CustomLabel
    ) {
        self.appearance = appearance
        self._state = state
        self.label = .custom(builder: customLabel)
    }

    // MARK: Body
    public var body: some View {
        SwiftUIBaseButton(
            appearance: appearance.baseButtonAppearance,
            action: {
                state.setNextState()
                sensoryFeedbackTrigger()
            },
            label: { baseButtonState in
                let internalState: VStretchedToggleButtonInternalState =
                    internalState(baseButtonState)

                labelView(internalState: internalState)
                    .frame(height: appearance.height)

                    .contentShape(.rect) // Registers gestures even when clear

                    // On the content rather than a background sibling,
                    // so the whole button scales and casts shadow as one layer,
                    // and interactive Liquid Glass reacts to touches
                    .surfaceStyle(
                        appearance.backgroundSurfaceStyle,
                        state: internalState,
                        in: .rect(cornerRadius: appearance.cornerRadius)
                    )

                    .overlay { borderView(internalState: internalState) }

                    .scaleEffect(internalState.isPressed ? appearance.pressedScale : 1)

                    // One shadow rather than one per label child,
                    // and skipped for Liquid Glass, which renders the content behind it
                    .applyIf(!appearance.backgroundSurfaceStyle.isGlass) { $0.compositingGroup() }

                    .shadow(
                        color: appearance.shadowColors.value(for: internalState),
                        radius: appearance.shadowRadius,
                        offset: appearance.shadowOffset
                    )

                    .applyIf(appearance.appliesStateChangeAnimation) {
                        $0
                            .animation(appearance.stateChangeAnimation, value: state)
                            .animation(nil, value: baseButtonState == .pressed)
                    }
            }
        )
        .applyIfLet(appearance.sensoryFeedback) {
            $0.sensoryFeedback($1, trigger: sensoryFeedbackTrigger)
        }
    }

    private func labelView(internalState: VStretchedToggleButtonInternalState) -> some View {
        Group {
            switch label {
            case .title(let title):
                labelTextElement(title: title, internalState: internalState)

            case .image(let image):
                labelImageElement(image: image, internalState: internalState)

            case .titleAndImage(let title, let image):
                StretchedComponentTextAndImageContent(
                    textAndImagePlacement: appearance.labelTextAndLabelImagePlacement,
                    spacingType: appearance.labelSpacingType,
                    text: { labelTextElement(title: title, internalState: internalState) },
                    image: { labelImageElement(image: image, internalState: internalState) }
                )

            case .custom(let builder):
                builder(internalState)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(appearance.labelMargins)
    }

    private func labelTextElement(
        title: String,
        internalState: VStretchedToggleButtonInternalState
    ) -> some View {
        Text(title)
            .textConfiguration(appearance.labelTextConfiguration, state: internalState)
    }

    private func labelImageElement(
        image: Image,
        internalState: VStretchedToggleButtonInternalState
    ) -> some View {
        image
            .imageConfiguration(appearance.labelImageConfiguration, state: internalState)
    }

    @ViewBuilder
    private func borderView(internalState: VStretchedToggleButtonInternalState) -> some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(
                    appearance.borderColors.value(for: internalState),
                    lineWidth: borderWidth
                )
        }
    }
}

@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
nonisolated extension VStretchedToggleButtonInternalState {
    fileprivate var isPressed: Bool {
        switch self {
        case .off: false
        case .on: false
        case .pressedOff: true
        case .pressedOn: true
        case .disabled: false
        }
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var state: VStretchedToggleButtonState = .on

    PreviewContainer {
        VStretchedToggleButton(state: $state, title: "Lorem Ipsum")
            .stretchedButtonFrame()
    }
}

#Preview("States") {
    PreviewContainer {
        PreviewRow("Off") {
            VStretchedToggleButton(
                state: .constant(.off),
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Pressed Off") {
            VStretchedToggleButton(
                appearance: VStretchedToggleButtonAppearance {
                    $0.backgroundSurfaceStyle = .color(
                        VStretchedToggleButtonAppearance.StateColors(
                            $0.backgroundSurfaceStyle.colors!.pressedOff // Unsafe (DEBUG)
                        )
                    )

                    $0.labelTextConfiguration.colors!.off = // Unsafe (DEBUG)
                        $0.labelTextConfiguration.colors!.pressedOff // Unsafe (DEBUG)
                },
                state: .constant(.off),
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("On") {
            VStretchedToggleButton(
                state: .constant(.on),
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Pressed On") {
            VStretchedToggleButton(
                appearance: VStretchedToggleButtonAppearance {
                    $0.backgroundSurfaceStyle = .color(
                        VStretchedToggleButtonAppearance.StateColors(
                            $0.backgroundSurfaceStyle.colors!.pressedOn // Unsafe (DEBUG)
                        )
                    )

                    $0.labelTextConfiguration.colors!.on = // Unsafe (DEBUG)
                        $0.labelTextConfiguration.colors!.pressedOn // Unsafe (DEBUG)
                },
                state: .constant(.on),
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Disabled") {
            VStretchedToggleButton(
                state: .constant(.off),
                title: "Lorem Ipsum"
            )
            .disabled(true)
            .stretchedButtonFrame()
        }
    }
}

#Preview("Long Title") {
    PreviewContainer {
        VStretchedToggleButton(
            state: .constant(.on),
            title: "Lorem ipsum dolor sit amet, consectetur adipiscing elit"
        )
        .stretchedButtonFrame()
    }
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var state: VStretchedToggleButtonState = .off

    PreviewContainer(layer: .checkered) {
        VStretchedToggleButton(
            appearance: VStretchedToggleButtonAppearance { $0.applyGlassBackgroundStyle() },
            state: $state,
            title: "Lorem Ipsum"
        )
        .stretchedButtonFrame()
    }
}

#Preview("Label Configurations") {
    @Previewable @State var labelSpacingType: TextAndImageSpacingType = .stretched(spacing: 20)
    @Previewable @State var placement: TextAndImagePlacement = .imageAndText

    PreviewContainer {
        VStretchedToggleButton(
            appearance: VStretchedToggleButtonAppearance {
                $0.labelSpacingType = labelSpacingType
                $0.labelTextAndLabelImagePlacement = placement
            },
            state: .constant(.on),
            title: "Lorem Ipsum",
            image: Image(systemName: "swift")
        )
        .stretchedButtonFrame()
        .onAppear { isFirst in
            if isFirst {
                Task {
                    while true {
                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelSpacingType = .stretched(spacing: 20)
                        placement = .imageAndText

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelSpacingType = .fixed(spacing: 20)
                        placement = .imageAndText

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelSpacingType = .grouped(spacing: 20)
                        placement = .imageAndText

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelSpacingType = .grouped(spacing: 20)
                        placement = .textAndImage

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelSpacingType = .fixed(spacing: 20)
                        placement = .textAndImage

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelSpacingType = .stretched(spacing: 20)
                        placement = .textAndImage
                    }
                }
            }
        }
    }
}

#endif

#endif
