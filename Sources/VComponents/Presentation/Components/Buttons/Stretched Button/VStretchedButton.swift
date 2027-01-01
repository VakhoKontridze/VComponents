//
//  VStretchedButton.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 03.04.23.
//

public import SwiftUI
public import VCore

/// Stretched button component that performs action when triggered.
///
///     var body: some View {
///         VStretchedButton(
///             action: { print("Clicked") },
///             title: "Lorem Ipsum"
///         )
///         .padding(.horizontal)
///     }
///
/// On macOS and watchOS, an explicit width should be provided.
@available(tvOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable)
public struct VStretchedButton<CustomLabel>: View where CustomLabel: View {
    // MARK: Properties - Appearance
    private let appearance: VStretchedButtonAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    private func internalState(
        _ baseButtonState: SwiftUIBaseButtonState
    ) -> VStretchedButtonInternalState {
        .init(
            isEnabled: isEnabled,
            isPressed: baseButtonState == .pressed
        )
    }

    // MARK: Properties - Action
    private let action: () -> Void

    // MARK: Properties - Label
    private let label: VStretchedButtonLabel<CustomLabel>

    // MARK: Properties - Sensory Feedback
    @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()

    // MARK: Initializers
    /// Initializes `VStretchedButton` with action and title.
    public init(
        appearance: VStretchedButtonAppearance = .init(),
        action: @escaping () -> Void,
        title: String
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self.action = action
        self.label = .title(title: title)
    }

    /// Initializes `VStretchedButton` with action and image.
    public init(
        appearance: VStretchedButtonAppearance = .init(),
        action: @escaping () -> Void,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self.action = action
        self.label = .image(image: image)
    }

    /// Initializes `VStretchedButton` with action, title, and image.
    public init(
        appearance: VStretchedButtonAppearance = .init(),
        action: @escaping () -> Void,
        title: String,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self.action = action
        self.label = .titleAndImage(title: title, image: image)
    }

    /// Initializes `VStretchedButton` with action and custom label.
    public init(
        appearance: VStretchedButtonAppearance = .init(),
        action: @escaping () -> Void,
        @ViewBuilder label customLabel: @escaping (VStretchedButtonInternalState) -> CustomLabel
    ) {
        self.appearance = appearance
        self.action = action
        self.label = .custom(builder: customLabel)
    }

    // MARK: Body
    public var body: some View {
        SwiftUIBaseButton(
            appearance: appearance.baseButtonAppearance,
            action: {
                action()
                sensoryFeedbackTrigger()
            },
            label: { baseButtonState in
                let internalState: VStretchedButtonInternalState = internalState(baseButtonState)

                labelView(internalState: internalState)
                    .frame(height: appearance.height)

                    .contentShape(.rect) // Registers gestures even when clear

                    // On the content rather than a background sibling, so the whole button scales and casts shadow as one layer,
                    // and interactive Liquid Glass reacts to touches
                    .surfaceStyle(
                        appearance.backgroundSurfaceStyle,
                        state: internalState,
                        in: .rect(cornerRadius: appearance.cornerRadius)
                    )

                    .overlay { borderView(internalState: internalState) }

                    .scaleEffect(internalState == .pressed ? appearance.pressedScale : 1)

                    // One shadow rather than one per label child, and skipped for Liquid Glass, which renders the content behind it
                    .applyIf(!appearance.backgroundSurfaceStyle.isGlass) { $0.compositingGroup() }

                    .shadow(
                        color: appearance.shadowColors.value(for: internalState),
                        radius: appearance.shadowRadius,
                        offset: appearance.shadowOffset
                    )
            }
        )
        .applyIfLet(appearance.sensoryFeedback) { $0.sensoryFeedback($1, trigger: sensoryFeedbackTrigger) }
    }

    private func labelView(internalState: VStretchedButtonInternalState) -> some View {
        Group {
            switch label {
            case .title(let title):
                labelTextElement(internalState: internalState, title: title)

            case .image(let image):
                labelImageElement(internalState: internalState, image: image)

            case .titleAndImage(let title, let image):
                StretchedComponentTextAndImageContent(
                    textAndImagePlacement: appearance.labelTextAndLabelImagePlacement,
                    spacingType: appearance.labelSpacingType,
                    text: { labelTextElement(internalState: internalState, title: title) },
                    image: { labelImageElement(internalState: internalState, image: image) }
                )

            case .custom(let builder):
                builder(internalState)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(appearance.labelMargins)
    }

    private func labelTextElement(
        internalState: VStretchedButtonInternalState,
        title: String
    ) -> some View {
        Text(title)
            .textConfiguration(appearance.labelTextConfiguration, state: internalState)
    }

    private func labelImageElement(
        internalState: VStretchedButtonInternalState,
        image: Image
    ) -> some View {
        image
            .imageConfiguration(appearance.labelImageConfiguration, state: internalState)
    }

    @ViewBuilder
    private func borderView(internalState: VStretchedButtonInternalState) -> some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(appearance.borderColors.value(for: internalState), lineWidth: borderWidth)
        }
    }
}

#if DEBUG

#if !(os(tvOS) || os(visionOS)) // Redundant

#Preview("Default") {
    PreviewContainer {
        VStretchedButton(
            action: {},
            title: "Lorem Ipsum"
        )
        .stretchedButtonFrame()
    }
}

#Preview("States") {
    PreviewContainer {
        PreviewRow("Enabled") {
            VStretchedButton(
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Pressed") {
            VStretchedButton(
                appearance: VStretchedButtonAppearance {
                    $0.backgroundSurfaceStyle = .color(
                        VStretchedButtonAppearance.StateColors(
                            $0.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                        )
                    )
                    $0.labelTextConfiguration.colors!.enabled = $0.labelTextConfiguration.colors!.pressed // Unsafe (DEBUG)
                },
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Disabled") {
            VStretchedButton(
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
            .disabled(true)
        }
    }
}

#Preview("Long Title") {
    PreviewContainer {
        VStretchedButton(
            action: {},
            title: "Lorem ipsum dolor sit amet, consectetur adipiscing elit"
        )
        .stretchedButtonFrame()
    }
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    PreviewContainer(layer: .checkered) {
        VStretchedButton(
            appearance: VStretchedButtonAppearance { $0.applyGlassBackgroundStyle() },
            action: {},
            title: "Lorem Ipsum"
        )
        .stretchedButtonFrame()
    }
}

#Preview("Label Configurations") {
    @Previewable @State var labelSpacingType: TextAndImageSpacingType = .stretched(spacing: 20)
    @Previewable @State var placement: TextAndImagePlacement = .imageAndText

    PreviewContainer {
        VStretchedButton(
            appearance: VStretchedButtonAppearance {
                $0.labelSpacingType = labelSpacingType
                $0.labelTextAndLabelImagePlacement = placement
            },
            action: {},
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
