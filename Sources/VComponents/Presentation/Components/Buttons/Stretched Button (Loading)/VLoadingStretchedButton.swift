//
//  VLoadingStretchedButton.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 19.12.20.
//

public import SwiftUI
public import VCore

/// Stretched button component that indicates loading activity, and performs action when triggered.
///
///     var body: some View {
///         VLoadingStretchedButton(
///             isLoading: false,
///             action: { print("Clicked") },
///             title: "Lorem Ipsum"
///         )
///         .padding(.horizontal)
///     }
///
/// On macOS, an explicit width should be provided.
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
public struct VLoadingStretchedButton<CustomLabel>: View where CustomLabel: View {
    // MARK: Properties - Appearance
    private let appearance: VLoadingStretchedButtonAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    private let isLoading: Bool

    private func internalState(
        _ baseButtonState: SwiftUIBaseButtonState
    ) -> VLoadingStretchedButtonInternalState {
        .init(
            isEnabled: isEnabled,
            isPressed: baseButtonState == .pressed,
            isLoading: isLoading
        )
    }

    // MARK: Properties - Action
    private let action: () -> Void

    // MARK: Properties - Label
    private let label: VLoadingStretchedButtonLabel<CustomLabel>

    // MARK: Properties - Sensory Feedback
    @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()

    // MARK: Initializers
    /// Initializes `VLoadingStretchedButton` with loading state, action, and title.
    public init(
        appearance: VLoadingStretchedButtonAppearance = .init(),
        isLoading: Bool,
        action: @escaping () -> Void,
        title: String
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self.isLoading = isLoading
        self.action = action
        self.label = .title(title: title)
    }

    /// Initializes `VLoadingStretchedButton` with loading state, action, and image.
    public init(
        appearance: VLoadingStretchedButtonAppearance = .init(),
        isLoading: Bool,
        action: @escaping () -> Void,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self.isLoading = isLoading
        self.action = action
        self.label = .image(image: image)
    }

    /// Initializes `VLoadingStretchedButton` with loading state, action, title, and image.
    public init(
        appearance: VLoadingStretchedButtonAppearance = .init(),
        isLoading: Bool,
        action: @escaping () -> Void,
        title: String,
        image: Image
    )
        where CustomLabel == Never
    {
        self.appearance = appearance
        self.isLoading = isLoading
        self.action = action
        self.label = .titleAndImage(title: title, image: image)
    }

    /// Initializes `VLoadingStretchedButton` with loading state, action, and custom label.
    public init(
        appearance: VLoadingStretchedButtonAppearance = .init(),
        isLoading: Bool,
        action: @escaping () -> Void,
        @ViewBuilder label customLabel: @escaping (VLoadingStretchedButtonInternalState) -> CustomLabel
    ) {
        self.appearance = appearance
        self.isLoading = isLoading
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
                let internalState: VLoadingStretchedButtonInternalState = internalState(baseButtonState)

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
        .disabled(isLoading)
    }

    private func labelView(internalState: VLoadingStretchedButtonInternalState) -> some View {
        HStack(spacing: 0) {
            if !appearance.labelAndSpinnerSpacingType.hasFlexibleSpacing {
                Spacer()
            }

            if internalState == .loading {
                switch appearance.spinnerPlacement {
                case .leading:
                    spinnerView
                    Spacer().frame(width: appearance.labelAndSpinnerSpacingType.spacing)

                case .center:
                    EmptyView()

                case .trailing:
                    spinnerCompensatorView
                    Spacer().frame(width: appearance.labelAndSpinnerSpacingType.spacing)
                }
            }

            ZStack {
                if
                    internalState == .loading,
                    appearance.spinnerPlacement == .center
                {
                    spinnerView

                } else {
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
            }
            .frame(maxWidth: appearance.labelAndSpinnerSpacingType.centeredElementMaxWidth)

            if internalState == .loading {
                switch appearance.spinnerPlacement {
                case .leading:
                    Spacer().frame(width: appearance.labelAndSpinnerSpacingType.spacing)
                    spinnerCompensatorView

                case .center:
                    EmptyView()

                case .trailing:
                    Spacer().frame(width: appearance.labelAndSpinnerSpacingType.spacing)
                    spinnerView
                }
            }

            if !appearance.labelAndSpinnerSpacingType.hasFlexibleSpacing {
                Spacer()
            }
        }
        .padding(appearance.labelMargins)
    }

    private func labelTextElement(
        internalState: VLoadingStretchedButtonInternalState,
        title: String
    ) -> some View {
        Text(title)
            .textConfiguration(appearance.labelTextConfiguration, state: internalState)
    }

    private func labelImageElement(
        internalState: VLoadingStretchedButtonInternalState,
        image: Image
    ) -> some View {
        image
            .imageConfiguration(appearance.labelImageConfiguration, state: internalState)
    }

    private var spinnerView: some View {
        VContinuousSpinner(appearance: appearance.spinnerAppearance)
    }

    private var spinnerCompensatorView: some View {
        Spacer()
            .frame(width: appearance.spinnerAppearance.dimension)
    }

    @ViewBuilder
    private func borderView(internalState: VLoadingStretchedButtonInternalState) -> some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(appearance.borderColors.value(for: internalState), lineWidth: borderWidth)
        }
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    PreviewContainer {
        VLoadingStretchedButton(
            isLoading: false,
            action: {},
            title: "Lorem Ipsum"
        )
        .stretchedButtonFrame()
    }
}

#Preview("States") {
    PreviewContainer {
        PreviewRow("Enabled") {
            VLoadingStretchedButton(
                isLoading: false,
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Pressed") {
            VLoadingStretchedButton(
                appearance: VLoadingStretchedButtonAppearance {
                    $0.backgroundSurfaceStyle = .color(
                        VLoadingStretchedButtonAppearance.StateColors(
                            $0.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                        )
                    )
                    $0.labelTextConfiguration.colors!.enabled = $0.labelTextConfiguration.colors!.pressed // Unsafe (DEBUG)
                },
                isLoading: false,
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Loading") {
            VLoadingStretchedButton(
                isLoading: true,
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Disabled") {
            VLoadingStretchedButton(
                isLoading: false,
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
        VLoadingStretchedButton(
            isLoading: false,
            action: {},
            title: "Lorem ipsum dolor sit amet, consectetur adipiscing elit"
        )
        .stretchedButtonFrame()
    }
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    PreviewContainer(layer: .checkered) {
        PreviewRow("Enabled") {
            VLoadingStretchedButton(
                appearance: VLoadingStretchedButtonAppearance { $0.applyGlassBackgroundStyle() },
                isLoading: false,
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }

        PreviewRow("Loading") {
            VLoadingStretchedButton(
                appearance: VLoadingStretchedButtonAppearance { $0.applyGlassBackgroundStyle() },
                isLoading: true,
                action: {},
                title: "Lorem Ipsum"
            )
            .stretchedButtonFrame()
        }
    }
}

#Preview("Label Configurations") {
    @Previewable @State var labelSpacingType: TextAndImageSpacingType = .stretched(spacing: 20)
    @Previewable @State var placement: TextAndImagePlacement = .imageAndText

    PreviewContainer {
        VLoadingStretchedButton(
            appearance: VLoadingStretchedButtonAppearance {
                $0.labelSpacingType = labelSpacingType
                $0.labelTextAndLabelImagePlacement = placement
            },
            isLoading: false,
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

#Preview("Spinner Configurations") {
    @Previewable @State var labelAndSpinnerSpacingType: VLoadingStretchedButtonAppearance.LabelAndSpinnerSpacingType = .stretched(spacing: 20)
    @Previewable @State var placement: VLoadingStretchedButtonAppearance.SpinnerPlacement = .leading

    PreviewContainer {
        VLoadingStretchedButton(
            appearance: VLoadingStretchedButtonAppearance {
                $0.labelAndSpinnerSpacingType = labelAndSpinnerSpacingType
                $0.spinnerPlacement = placement
            },
            isLoading: true,
            action: {},
            title: "Lorem Ipsum"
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

                        labelAndSpinnerSpacingType = .stretched(spacing: 20)
                        placement = .leading

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelAndSpinnerSpacingType = .fixed(spacing: 20)
                        placement = .leading

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        placement = .center

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelAndSpinnerSpacingType = .fixed(spacing: 20)
                        placement = .trailing

                        do {
                            try await Task.sleep(for: .seconds(1))
                            try Task.checkCancellation()
                        } catch {
                            return
                        }

                        labelAndSpinnerSpacingType = .stretched(spacing: 20)
                        placement = .trailing
                    }
                }
            }
        }
    }
}

#endif

#endif
