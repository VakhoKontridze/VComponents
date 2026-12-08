//
//  VAlert.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12/26/20.
//

import OSLog
import SwiftUI
import VCore

@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
struct VAlert<Content>: View where Content: View {
    // MARK: Properties - Appearance
    private let appearance: VAlertAppearance

    private var currentWidth: VAlertAppearance.Width {
        appearance.widthGroup.current(orientation: modalPresenterContext.interfaceOrientation)
    }

    // MARK: Properties - Presentation
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    @Binding private var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Parameters
    private let title: String?
    private let message: String?
    private let content: VAlertContent<Content>
    private let buttons: [any VAlertButtonProtocol]

    // MARK: Properties - Layout
    @State private var titleMessageContentHeight: CGFloat = 0
    @State private var buttonsStackHeight: CGFloat = 0

    // MARK: Initializers
    init(
        appearance: VAlertAppearance,
        isPresented: Binding<Bool>,
        title: String?,
        message: String?,
        content: VAlertContent<Content>,
        buttons: [any VAlertButtonProtocol]
    ) {
        self.appearance = appearance
        self._isPresented = isPresented
        self.title = title
        self.message = message
        self.content = content
        self.buttons = VAlertButtonBuilder.process(buttons)
    }

    // MARK: Body
    var body: some View {
        alertView
            .onChange(of: modalPresenterContext.interfaceOrientation, onChangeInterfaceOrientation)

            .onReceive(modalPresenterContext.onPresentPublisher, perform: onPresent)
            .onReceive(modalPresenterContext.onDismissPublisher, perform: onDismiss)
            //.onReceive(modalPresenterContext.onDimmingViewTapActionPublisher, perform: onTapDimmingView) // Not dismissible from the dimming view
    }

    private var alertView: some View {
        VGroupBox(appearance: appearance.groupBoxAppearance) {
            ZStack {
                alertContentView
            }
            .apply {
                switch currentWidth {
                case .fixed(let width):
                    $0
                        .frame(
                            width: width.toAbsolute(
                                dimension: modalPresenterContext.containerSize.width
                            )
                        )

                case .stretched:
                    $0
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(maxHeight: .infinity)

        .shadow(
            color: appearance.shadowColor,
            radius: appearance.shadowRadius,
            offset: appearance.shadowOffset
        )

        .padding(
            .horizontal,
            currentWidth.margin.toAbsolute(dimension: modalPresenterContext.containerSize.width)
        )
        .padding(.vertical, appearance.marginVertical)

        // Since alert doesn't have an explicit height, prevents clipping into safe areas
        .safeAreaPaddings(edges: .vertical, insets: modalPresenterContext.safeAreaInsets)

        .scaleEffect(isPresentedInternally ? 1 : appearance.scaleEffect)
    }

    private var alertContentView: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                titleText
                messageText
                contentView
            }
            .padding(appearance.titleTextAndMessageTextAndContentMargins)
            .onGeometryChange(of: { $0.size.height }) { titleMessageContentHeight = $0 }

            buttonsScrollView
        }
    }

    @ViewBuilder
    private var titleText: some View {
        if let title: String = title?.nonEmpty {
            Text(title)
                .textConfiguration(appearance.titleTextConfiguration)

                .frame(
                    maxWidth: .infinity,
                    alignment: Alignment(
                        horizontal: appearance.titleTextFrameAlignment,
                        vertical: .center
                    )
                )
                .fixedSize(horizontal: false, vertical: true)

                .padding(appearance.titleTextMargins)
        }
    }

    @ViewBuilder
    private var messageText: some View {
        if let message: String = message?.nonEmpty {
            Text(message)
                .textConfiguration(appearance.messageTextConfiguration)

                .frame(
                    maxWidth: .infinity,
                    alignment: Alignment(
                        horizontal: appearance.messageTextFrameAlignment,
                        vertical: .center
                    )
                )
                .fixedSize(horizontal: false, vertical: true)

                .padding(appearance.messageTextMargins)
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch content {
        case .empty:
            EmptyView()

        case .content(let content):
            content()
                .padding(appearance.contentMargins)
        }
    }

    @ViewBuilder
    private var buttonsScrollView: some View {
        if isButtonContentLargerThanContainer {
            ScrollView { buttonStackView }
                .clipped()

        } else {
            buttonStackView
        }
    }

    private var buttonStackView: some View {
        ZStack {
            switch buttons.count {
            case 1:
                buttonContentView()

            case 2:
                HStack(spacing: appearance.horizontalButtonSpacing) {
                    buttonContentView(reversesOrder: true) // Cancel button is last
                }

            case 3...:
                VStack(spacing: appearance.verticalButtonSpacing) {
                    buttonContentView()
                }

            default:
                EmptyView()
                    .onAppear { isFirst in
                        if isFirst {
                            Logger.default.fault(
                                "Invalid number of buttons '\(buttons.count)' in 'VAlert'"
                            )
                        }
                    }
            }
        }
        .padding(appearance.buttonMargins)
        .onGeometryChange(of: { $0.size.height }) { buttonsStackHeight = $0 }
    }

    private func buttonContentView(
        reversesOrder: Bool = false
    ) -> some View {
        // Native `View.alert(...)` doesn't react to changes, so using `offset` as ID is okay
        ForEach(buttons.reversed(reversesOrder).enumeratedArray(), id: \.offset) { (_, button) in
            button.makeBody(
                appearance: appearance,
                animateOut: { completion in
                    isPresented = false
                    completion?()
                }
            )
        }
    }

    // MARK: Actions
    private func onChangeInterfaceOrientation(
        _ oldValue: PlatformInterfaceOrientation,
        _ newValue: PlatformInterfaceOrientation
    ) {
        if
            appearance.dismissesKeyboardWhenInterfaceOrientationChanges,
            oldValue != newValue
        {
#if canImport(UIKit) && !os(watchOS)
            UIApplication.shared.sendResignFirstResponderAction()
#endif
        }
    }

    // MARK: Presentation
    private func onPresent() {
        withAnimation(appearance.appearAnimation) { isPresentedInternally = true }
    }

    private func onDismiss(
        _ completion: @escaping () -> Void
    ) {
        withAnimation(
            appearance.disappearAnimation,
            { isPresentedInternally = false },
            completion: completion
        )
    }

    // MARK: Helpers
    // Size that Fits
    private var isButtonContentLargerThanContainer: Bool {
        let safeAreaHeight: CGFloat =
            modalPresenterContext.containerSize.height -
            modalPresenterContext.safeAreaInsets.top -
            modalPresenterContext.safeAreaInsets.bottom

        let alertHeight: CGFloat =
            titleMessageContentHeight +
            buttonsStackHeight

        return alertHeight > safeAreaHeight
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Title, Message, Content") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                content: { content },
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Title, Message") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Title, Content") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: nil,
                content: { content },
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Message, Content") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: nil,
                message: "Lorem ipsum dolor sit amet",
                content: { content },
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Title") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: nil,
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Message") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: nil,
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Content") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: nil,
                message: nil,
                content: { content },
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("No Declared Buttons") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {}
            )
    }
    .modalPresenterRoot()
}

#Preview("One Button") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(
                        action: nil,
                        title: "OK",
                        role: .secondary
                    )
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Many Buttons") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Option A", role: .primary)
                    VAlertButton(action: nil, title: "Option B", role: .secondary)
                    VAlertButton(action: nil, title: "Delete", role: .destructive)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer(layer: .checkered) {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VAlertAppearance { $0.applyGlassBackgroundStyle() },
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Option A", role: .primary)
                    VAlertButton(action: nil, title: "Option B", role: .secondary)
                    VAlertButton(action: nil, title: "Delete", role: .destructive)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Width Types") {
    @Previewable @State var isPresented: Bool = true
    @Previewable @State var width: VAlertAppearance.Width?

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VAlertAppearance { appearance in
                    width.map { appearance.widthGroup = VAlertAppearance.WidthGroup($0) }
                },
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Confirm", role: .primary)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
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

                            width = .fixed(width: .fraction(0.75))

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .stretched(margin: .absolute(15))
                        }
                    }
                }
            }
    }
    .modalPresenterRoot()
}

#Preview("Max Height") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    for i in 0..<20 {
                        VAlertButton(
                            action: nil,
                            title: "Confirm \(i+1)",
                            role: .primary
                        )
                    }

                    VAlertButton(
                        action: nil,
                        title: "Cancel",
                        role: .cancel
                    )
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Button States (Pressed)") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VAlertAppearance {
                    $0.primaryButtonAppearance.backgroundSurfaceStyle = .color(
                        VAlertAppearance.ButtonStateColors(
                            $0.primaryButtonAppearance.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                        )
                    )

                    $0.primaryButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                        $0.primaryButtonAppearance.labelTextConfiguration.colors!.pressed // Unsafe (DEBUG)

                    $0.secondaryButtonAppearance.backgroundSurfaceStyle = .color(
                        VAlertAppearance.ButtonStateColors(
                            $0.secondaryButtonAppearance.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                        )
                    )

                    $0.secondaryButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                        $0.secondaryButtonAppearance.labelTextConfiguration.colors!.pressed // Unsafe (DEBUG)

                    $0.destructiveButtonAppearance.backgroundSurfaceStyle = .color(
                        VAlertAppearance.ButtonStateColors(
                            $0.destructiveButtonAppearance.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                        )
                    )

                    $0.destructiveButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                        $0.destructiveButtonAppearance.labelTextConfiguration.colors!.pressed // Unsafe (DEBUG)
                },
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Option A", role: .primary)
                    VAlertButton(action: nil, title: "Delete", role: .destructive)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

#Preview("Button States (Disabled)") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vAlert(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VAlertAppearance {
                    $0.primaryButtonAppearance.backgroundSurfaceStyle = .color(
                        VAlertAppearance.ButtonStateColors(
                            $0.primaryButtonAppearance.backgroundSurfaceStyle.colors!.disabled // Unsafe (DEBUG)
                        )
                    )

                    $0.primaryButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                        $0.primaryButtonAppearance.labelTextConfiguration.colors!.disabled // Unsafe (DEBUG)

                    $0.secondaryButtonAppearance.backgroundSurfaceStyle = .color(
                        VAlertAppearance.ButtonStateColors(
                            $0.secondaryButtonAppearance.backgroundSurfaceStyle.colors!.disabled // Unsafe (DEBUG)
                        )
                    )

                    $0.secondaryButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                        $0.secondaryButtonAppearance.labelTextConfiguration.colors!.disabled // Unsafe (DEBUG)

                    $0.destructiveButtonAppearance.backgroundSurfaceStyle = .color(
                        VAlertAppearance.ButtonStateColors(
                            $0.destructiveButtonAppearance.backgroundSurfaceStyle.colors!.disabled // Unsafe (DEBUG)
                        )
                    )

                    $0.destructiveButtonAppearance.labelTextConfiguration.colors!.enabled = // Unsafe (DEBUG)
                        $0.destructiveButtonAppearance.labelTextConfiguration.colors!.disabled // Unsafe (DEBUG)
                },
                isPresented: $isPresented,
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet",
                actions: {
                    VAlertButton(action: nil, title: "Option A", role: .primary)
                    VAlertButton(action: nil, title: "Delete", role: .destructive)
                    VAlertButton(action: nil, title: "Cancel", role: .cancel)
                }
            )
    }
    .modalPresenterRoot()
}

@ViewBuilder
private var content: some View {
    TextField( // `VTextField` causes preview crash
        "",
        text: .constant("Lorem ipsum dolor sit amet")
    )
    .textFieldStyle(.roundedBorder)
}

#endif

#endif
