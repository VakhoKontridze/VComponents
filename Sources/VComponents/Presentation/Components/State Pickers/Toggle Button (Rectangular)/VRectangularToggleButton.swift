//
//  VRectangularToggleButton.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 25.08.23.
//

public import SwiftUI
public import VCore

/// Rectangular state picker component that toggles between `off` and `on` states, and displays label.
///
///     @State private var state: VRectangularToggleButtonState = .on
///
///     var body: some View {
///         VRectangularToggleButton(
///             state: $state,
///             image: Image(systemName: "swift")
///         )
///     }
///
/// Component can be also initialized with `Bool`.
///
///     @State private var isOn: Bool = true
///
///     var body: some View {
///         VRectangularToggleButton(
///             state: Binding(isOn: $isOn),
///             image: Image(systemName: "swift")
///         )
///     }
///
/// Component can be radio-ed by ignoring select values in state's `Binding`'s setters.
///
///     @State private var state: VRectangularToggleButtonState = .on
///
///     var body: some View {
///         VRectangularToggleButton(
///             state: Binding(
///                 get: { state },
///                 set: { if $0 == .on { state = $0 } }
///             ),
///             image: Image(systemName: "swift")
///         )
///     }
///
@available(tvOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
public struct VRectangularToggleButton<CustomLabel>: View where CustomLabel: View {
    // MARK: Properties - Appearance
    private let appearance: VRectangularToggleButtonAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    @Binding private var state: VRectangularToggleButtonState

    private func internalState(
        _ baseButtonState: SwiftUIBaseButtonState
    ) -> VRectangularToggleButtonInternalState {
        .init(
            isEnabled: isEnabled,
            isOn: state == .on,
            isPressed: baseButtonState == .pressed
        )
    }

    // MARK: Properties - Label
    private let label: VRectangularToggleButtonLabel<CustomLabel>

    // MARK: Properties - Sensory Feedback
    @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()

    // MARK: Initializers
    /// Initializes `VRectangularToggleButton` with state and title.
    public init(
        appearance: VRectangularToggleButtonAppearance = .init(),
        state: Binding<VRectangularToggleButtonState>,
        title: String
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self._state = state
        self.label = .title(title: title)
    }

    /// Initializes `VRectangularToggleButton` with state and image.
    public init(
        appearance: VRectangularToggleButtonAppearance = .init(),
        state: Binding<VRectangularToggleButtonState>,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self._state = state
        self.label = .image(image: image)
    }

    /// Initializes `VRectangularToggleButton` with state and custom label.
    public init(
        appearance: VRectangularToggleButtonAppearance = .init(),
        state: Binding<VRectangularToggleButtonState>,
        @ViewBuilder label customLabel: @escaping (VRectangularToggleButtonInternalState) -> CustomLabel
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
                let internalState: VRectangularToggleButtonInternalState =
                    internalState(baseButtonState)

                labelView(internalState: internalState)
                    .frame(size: appearance.size)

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

                    .scaleEffect(internalState.isPressedOffPressedOn ? appearance.pressedScale : 1)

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

    private func labelView(internalState: VRectangularToggleButtonInternalState) -> some View {
        Group {
            switch label {
            case .title(let title):
                labelTextElement(title: title, internalState: internalState)

            case .image(let image):
                labelImageElement(image: image, internalState: internalState)

            case .custom(let builder):
                builder(internalState)
            }
        }
        .padding(appearance.labelMargins)
    }

    private func labelTextElement(
        title: String,
        internalState: VRectangularToggleButtonInternalState
    ) -> some View {
        Text(title)
            .textConfiguration(appearance.labelTextConfiguration, state: internalState)
    }

    private func labelImageElement(
        image: Image,
        internalState: VRectangularToggleButtonInternalState
    ) -> some View {
        image
            .imageConfiguration(appearance.labelImageConfiguration, state: internalState)
    }

    @ViewBuilder
    private func borderView(internalState: VRectangularToggleButtonInternalState) -> some View {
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
@available(visionOS, unavailable)
nonisolated extension VRectangularToggleButtonInternalState {
    fileprivate var isPressedOffPressedOn: Bool {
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

#if !(os(tvOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var state: VRectangularToggleButtonState = .on

    PreviewContainer {
        VRectangularToggleButton(state: $state, title: "ABC")

        VRectangularToggleButton(
            state: $state,
            image: Image(systemName: "swift")
        )
    }
}

#Preview("States") {
    PreviewContainer {
        PreviewRow("Off") {
            VRectangularToggleButton(
                state: .constant(.off),
                image: Image(systemName: "swift")
            )
        }

        PreviewRow("Pressed Off") {
            VRectangularToggleButton(
                appearance: VRectangularToggleButtonAppearance {
                    $0.backgroundSurfaceStyle = .color(
                        VRectangularToggleButtonAppearance.StateColors(
                            $0.backgroundSurfaceStyle.colors!.pressedOff // Unsafe (DEBUG)
                        )
                    )

                    $0.labelImageConfiguration.colors!.off = // Unsafe (DEBUG)
                        $0.labelImageConfiguration.colors!.pressedOff // Unsafe (DEBUG)
                },
                state: .constant(.off),
                image: Image(systemName: "swift")
            )
        }

        PreviewRow("On") {
            VRectangularToggleButton(
                state: .constant(.on),
                image: Image(systemName: "swift")
            )
        }

        PreviewRow("Pressed On") {
            VRectangularToggleButton(
                appearance: VRectangularToggleButtonAppearance {
                    $0.backgroundSurfaceStyle = .color(
                        VRectangularToggleButtonAppearance.StateColors(
                            $0.backgroundSurfaceStyle.colors!.pressedOn // Unsafe (DEBUG)
                        )
                    )

                    $0.labelImageConfiguration.colors!.on = // Unsafe (DEBUG)
                        $0.labelImageConfiguration.colors!.pressedOn // Unsafe (DEBUG)
                },
                state: .constant(.on),
                image: Image(systemName: "swift")
            )
        }

        PreviewRow("Disabled") {
            VRectangularToggleButton(
                state: .constant(.off),
                image: Image(systemName: "swift")
            )
            .disabled(true)
        }
    }
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var state: VRectangularToggleButtonState = .off

    PreviewContainer(layer: .checkered) {
        VRectangularToggleButton(
            appearance: VRectangularToggleButtonAppearance { $0.applyGlassBackgroundStyle() },
            state: $state,
            image: Image(systemName: "swift")
        )
    }
}

#endif

#endif
