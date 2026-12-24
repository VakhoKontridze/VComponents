//
//  VTextField.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/19/21.
//

public import SwiftUI
import VCore

/// Input component that displays an editable text interface.
///
///     @State private var text: String = ""
///
///     var body: some View {
///         VTextField(
///             placeholder: "Lorem ipsum",
///             text: $text
///         )
///         .padding()
///     }
///
/// `VTextField` can be focused externally by applying the `focused(_:)` modifier.
///
///     @FocusState private var isFocused: Bool
///     @State private var text: String = ""
///
///     var body: some View {
///         VTextField(text: $text)
///             .padding()
///
///             .focused($isFocused)
///             .onAppear { isFirst in
///                 if isFirst {
///                     Task {
///                         do {
///                             try await Task.sleep(for: .seconds(1))
///                             try Task.checkCancellation()
///                         } catch {
///                             return
///                         }
///
///                         isFocused = true
///                     }
///                 }
///             }
///     }
///
/// Editing states can be observed by using `onChange(of:initial:_:)` modifiers.
///
///     @FocusState private var isFocused: Bool
///     @State private var text: String = "Lorem ipsum"
///
///     var body: some View {
///         VTextField(text: $text)
///             .padding()
///
///             .focused($isFocused)
///             .onChange(of: text) { print("Editing Changed") }
///             .onChange(of: isFocused) { (_, newValue) in
///                 if newValue {
///                     print("Editing Began")
///                 } else {
///                     print("Editing Ended")
///                 }
///             }
///             .onSubmit { print("Submitted") }
///     }
///
/// `VTextField` can be configured as secure by passing Appearance.
///
///     @State private var text: String = ""
///
///     var body: some View {
///         VTextField(
///             appearance: VTextFieldAppearance {
///                 $0.style = .secure
///             },
///             text: $text
///         )
///         .padding()
///     }
///
/// `VTextField` can be configured as search by passing Appearance.
///
///     @State private var text: String = ""
///
///     var body: some View {
///         VTextField(
///             appearance: VTextFieldAppearance {
///                 $0.style = .search
///             },
///             text: $text
///         )
///         .padding()
///     }
///
/// Highlights can be applied with `applySuccessColorScheme()`, `applyWarningColorScheme()`, and `applyErrorColorScheme()` on `VTextFieldAppearance`. A Liquid Glass background can be tinted with `applySuccessGlassStyle()`, `applyWarningGlassStyle()`, and `applyErrorGlassStyle()`.
@available(macOS, unavailable) // Doesn't follow HIG
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
public struct VTextField: View {
    // MARK: Properties - Appearance
    private let appearance: VTextFieldAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    private var visibilityImage: Image {
        if isSecureTextFieldContentRevealed {
            appearance.visibilityOnButtonImage
        } else {
            appearance.visibilityOffButtonImage
        }
    }

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    @FocusState private var isFocused: Bool

    private var internalState: VTextFieldInternalState {
        .init(isEnabled: isEnabled, isFocused: isFocused)
    }

    // MARK: Properties - Texts
    private let placeholder: String?
    @Binding private var text: String

    // MARK: Properties - Clear Button
    @State private var _isClearButtonVisible: Bool = false

    private var isClearButtonVisible: Bool {
        appearance.hasClearButton &&
        internalState == .focused &&
        _isClearButtonVisible
    }

    // MARK: Properties - Secure Field
    @State private var isSecureTextFieldContentRevealed: Bool = false

    private var isTextFieldSecure: Bool {
        appearance.style == .secure &&
        !isSecureTextFieldContentRevealed
    }

    // MARK: Initializers
    /// Initializes `VTextField` with text.
    public init(
        appearance: VTextFieldAppearance = .init(),
        placeholder: String? = nil,
        text: Binding<String>
    ) {
        self.appearance = appearance
        self.placeholder = placeholder
        self._text = text
    }

    // MARK: Body
    public var body: some View {
        HStack(spacing: appearance.contentSpacingHorizontal) {
            searchImage
            textField
            clearButton
            visibilityButton
        }
        .frame(height: appearance.height)
        .padding(.horizontal, appearance.contentMarginHorizontal)
        .clipShape(.rect(cornerRadius: appearance.cornerRadius))
        .background { borderView }
        .background { backgroundView }

        .onChange(of: appearance.style) { (_, newValue) in // No need for initial checks, as secure field is always hidden by default
            if newValue != .secure {
                isSecureTextFieldContentRevealed = false
            }
        }

        .onChange(of: text, initial: true) { onChangeText($1) }
    }

    private var textField: some View {
        SecurableTextField(
            isSecure: isTextFieldSecure,
            placeholder: placeholder.map {
                Text($0)
                    .textConfiguration(appearance.placeholderTextConfiguration, state: internalState)
            },
            text: $text
        )
        .focused($isFocused)

        .textFieldStyle(.plain)
        .textConfiguration(appearance.textConfiguration, state: internalState)
#if !(os(macOS) || os(watchOS))
        .keyboardType(appearance.keyboardType)
        .textContentType(appearance.textContentType)
#endif
        .disableAutocorrection(appearance.isAutocorrectionEnabled?.toggled())
#if !(os(macOS) || os(watchOS))
        .textInputAutocapitalization(appearance.autocapitalization)
#endif
        .submitLabel(appearance.submitButton)
    }

    @ViewBuilder
    private var searchImage: some View {
        if appearance.style.hasSearchImage {
            appearance.searchImage
                .imageConfiguration(appearance.searchImageConfiguration, state: internalState)
        }
    }

    @ViewBuilder
    private var clearButton: some View {
        if appearance.style.hasClearButton {
            ZStack {
                VRectangularButton(
                    appearance: appearance.clearButtonAppearance,
                    action: onClear,
                    image: appearance.clearButtonImage
                )
                .opacity(isClearButtonVisible ? 1 : 0)
            }
            // Occupies full height to prevent touches from accidentally focusing the `TextField`
            .frame(maxHeight: .infinity)
            .background {
                Color.clear
                    .contentShape(.rect)
            }
        }
    }

    @ViewBuilder
    private var visibilityButton: some View {
        if appearance.style.hasVisibilityButton {
            ZStack {
                VPlainButton(
                    appearance: appearance.visibilityButtonAppearance,
                    action: { isSecureTextFieldContentRevealed.toggle() },
                    image: visibilityImage
                )
            }
            // Occupies full height to prevent touches from accidentally focusing the `TextField`
            .frame(maxHeight: .infinity)
            .background {
                Color.clear
                    .contentShape(.rect)
            }
        }
    }

    private var backgroundView: some View {
        Color.clear
            .surfaceStyle(
                appearance.backgroundSurfaceStyle,
                state: internalState,
                in: .rect(cornerRadius: appearance.cornerRadius)
            )
            .contentShape(.rect)
            .onTapGesture { isFocused = true } // Detects gestures even on background
    }

    @ViewBuilder
    private var borderView: some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(appearance.borderColors.value(for: internalState), lineWidth: borderWidth)
        }
    }

    // MARK: Actions
    private func onClear() {
        text = ""
    }

    private func onChangeText(_ newValue: String) {
        withAnimation(appearance.clearButtonAppearDisappearAnimation) {
            _isClearButtonVisible = !newValue.isEmpty
        }
    }
}

#if DEBUG

#if !(os(macOS) || os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var text: String = "Lorem ipsum"

    PreviewContainer {
        VTextField(placeholder: "Lorem ipsum", text: $text)
            .padding(.horizontal)
    }
}

#Preview("Styles") {
    @Previewable @State var text: String = "Lorem ipsum"

    PreviewContainer {
        ForEach(VTextFieldAppearance.Style.allCases, id: \.self) { style in
            PreviewRow(String(describing: style).capitalized) {
                VTextField(
                    appearance: VTextFieldAppearance {
                        $0.style = style
                    },
                    placeholder: "Lorem ipsum",
                    text: $text
                )
                .padding(.horizontal)
            }
        }
    }
}

#Preview("States") {
    StatesContentView()
}

#Preview("Success") {
    StatesContentView(
        appearance: VTextFieldAppearance { $0.applySuccessColorScheme() },
        showsNative: false
    )
}

#Preview("Warning") {
    StatesContentView(
        appearance: VTextFieldAppearance { $0.applyWarningColorScheme() },
        showsNative: false
    )
}

#Preview("Error") {
    StatesContentView(
        appearance: VTextFieldAppearance { $0.applyErrorColorScheme() },
        showsNative: false
    )
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    PreviewContainer(layer: .checkered) {
        PreviewRow("Enabled") {
            VTextField(
                appearance: VTextFieldAppearance { $0.applyGlassBackgroundStyle() },
                placeholder: "Lorem ipsum",
                text: .constant("Lorem ipsum")
            )
            .padding(.horizontal)
        }

        PreviewRow("Success") {
            VTextField(
                appearance: VTextFieldAppearance { $0.applySuccessGlassStyle() },
                placeholder: "Lorem ipsum",
                text: .constant("Lorem ipsum")
            )
            .padding(.horizontal)
        }

        PreviewRow("Warning") {
            VTextField(
                appearance: VTextFieldAppearance { $0.applyWarningGlassStyle() },
                placeholder: "Lorem ipsum",
                text: .constant("Lorem ipsum")
            )
            .padding(.horizontal)
        }

        PreviewRow("Error") {
            VTextField(
                appearance: VTextFieldAppearance { $0.applyErrorGlassStyle() },
                placeholder: "Lorem ipsum",
                text: .constant("Lorem ipsum")
            )
            .padding(.horizontal)
        }
    }
}

private struct StatesContentView: View {
    // MARK: Properties - Appearance
    private let appearance: VTextFieldAppearance

    // MARK: Properties - Parameters
    private let showsNative: Bool

    // MARK: Initializers
    init(
        appearance: VTextFieldAppearance = .init(),
        showsNative: Bool = true
    ) {
        self.appearance = appearance
        self.showsNative = showsNative
    }

    // MARK: Body
    var body: some View {
        PreviewContainer {
            PreviewRow("Enabled") {
                VTextField(
                    appearance: appearance,
                    placeholder: "Lorem ipsum",
                    text: .constant("Lorem ipsum")
                )
                .padding(.horizontal)
            }

            PreviewRow("Focused") {
                VTextField(
                    appearance: VTextFieldAppearance(appearance) {
                        $0.backgroundSurfaceStyle = .color(
                            VTextFieldAppearance.StateColors(
                                appearance.backgroundSurfaceStyle.colors!.focused // Unsafe (DEBUG)
                            )
                        )
                        $0.borderColors.enabled = appearance.borderColors.focused
                        $0.textConfiguration.colors!.enabled = appearance.textConfiguration.colors!.focused // Unsafe (DEBUG)
                    },
                    placeholder: "Lorem ipsum",
                    text: .constant("Lorem ipsum")
                )
                .padding(.horizontal)
            }

            PreviewRow("Pressed (Button) (*)") {
                VTextField(
                    appearance: VTextFieldAppearance(appearance) {
                        $0.clearButtonAppearance.backgroundSurfaceStyle = .color(
                            VRectangularButtonAppearance.StateColors(
                                appearance.clearButtonAppearance.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                            )
                        )

                        $0.clearButtonAppearance.labelImageConfiguration.colors!.enabled = // Unsafe (DEBUG)
                            appearance.clearButtonAppearance.labelImageConfiguration.colors!.pressed // Unsafe (DEBUG)

                        $0.visibilityButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                            appearance.visibilityButtonAppearance.labelTextConfiguration.colors!.pressed // Unsafe (DEBUG)
                    },
                    placeholder: "Lorem ipsum",
                    text: .constant("Lorem ipsum")
                )
                .padding(.horizontal)
            }

            PreviewRow("Disabled") {
                VTextField(
                    appearance: appearance,
                    placeholder: "Lorem ipsum",
                    text: .constant("Lorem ipsum")
                )
                .disabled(true)
                .padding(.horizontal)
            }

            if showsNative {
                PreviewHeader("Native")

                PreviewRow("Enabled") {
                    TextField(
                        "Lorem ipsum",
                        text: .constant("Lorem ipsum")
                    )
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                }

                PreviewRow("Disabled") {
                    TextField(
                        "Lorem ipsum",
                        text: .constant("Lorem ipsum")
                    )
                    .textFieldStyle(.roundedBorder)
                    .disabled(true)
                    .padding(.horizontal)
                }
            }
        }
    }
}

#endif

#endif
