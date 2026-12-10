//
//  VNotification.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 15.07.24.
//

import SwiftUI
import VCore

@available(macOS, unavailable) // Doesn't follow HIG
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
struct VNotification<CustomContent>: View where CustomContent: View {
    // MARK: Properties - Appearance
    private let appearance: VNotificationAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    private var currentWidth: VNotificationAppearance.Width {
        appearance.widthGroup.current(orientation: modalPresenterContext.interfaceOrientation)
    }

    // MARK: Properties - Presentation
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    @Binding private var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Content
    private let content: VNotificationContent<CustomContent>

    // MARK: Properties - Layout
    @State private var height: CGFloat = 0

    // MARK: Properties - Swipe
    // Prevents `dismissFromSwipe` being called multiples times during active drag,
    // which can break the animation
    @State private var isBeingDismissedFromSwipe: Bool = false

    // MARK: Properties - Sensory Feedback
    @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()

    // MARK: Properties - Subscriptions
    @State private var dismissFromTimeoutTask: Task<Void, Never>?

    // MARK: Initializers
    init(
        appearance: VNotificationAppearance,
        isPresented: Binding<Bool>,
        content: VNotificationContent<CustomContent>
    ) {
        self.appearance = appearance
        self._isPresented = isPresented
        self.content = content
    }

    // MARK: Body
    var body: some View {
        notificationView
            .onDisappear {
                dismissFromTimeoutTask?.cancel()
                dismissFromTimeoutTask = nil
            }

            .onReceive(modalPresenterContext.onPresentPublisher, perform: onPresent)
            .onReceive(modalPresenterContext.onDismissPublisher, perform: onDismiss)
            //.onReceive(modalPresenterContext.onDimmingViewTapActionPublisher, perform: onTapDimmingView) // Not dismissible from the dimming view

            .applyIfLet(appearance.sensoryFeedback) {
                $0.sensoryFeedback($1, trigger: sensoryFeedbackTrigger)
            }
    }

    private var notificationView: some View {
        ZStack {
            contentView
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

                .overlay { borderView }
                .clipShape(.rect(cornerRadius: appearance.cornerRadius))
                .background { backgroundView } // Outside of clip, so that shadow isn't clipped

                .onGeometryChange(of: { $0.size.height }) { height = $0 }

                .padding(
                    .horizontal,
                    currentWidth.margin.toAbsolute(
                        dimension: modalPresenterContext.containerSize.width
                    )
                )
        }
        .offset(y: isPresentedInternally ? presentedOffset : initialOffset)
        .animation(modalPresenterContext.keyboardAnimation, value: keyboardInset) // Follows keyboard

        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged(onChangeDrag)
        )
    }

    private var contentView: some View {
        Group {
            switch content {
            case .imageAndTitleAndMessage(let image, let title, let message):
                HStack(spacing: appearance.imageAndTextsSpacing) {
                    imageView(image: image)
                    spaceReservingTitleAndMessageView(title: title, message: message)
                }

            case .custom(let builder):
                builder()
            }
        }
        .padding(appearance.bodyMargins)
    }

    @ViewBuilder
    private func imageView(image: Image?) -> some View {
        if let image {
            ZStack {
                Color.clear
                    .frame(size: appearance.imageBackgroundSize)
                    .surfaceStyle(
                        appearance.imageBackgroundSurfaceStyle,
                        in: .rect(cornerRadius: appearance.imageBackgroundCornerRadius)
                    )

                image
                    .imageConfiguration(appearance.imageConfiguration)
            }
        }
    }

    private func spaceReservingTitleAndMessageView(title: String?, message: String?) -> some View {
        // Space should still be reserved for both title and message, even if they are `nil`
        titleAndMessageView(title: title ?? "A", message: message ?? "A")
            .opacity(0)
            .overlay {
                titleAndMessageView(title: title, message: message)
            }
    }

    private func titleAndMessageView(title: String?, message: String?) -> some View {
        VStack(alignment: .leading, spacing: appearance.titleTextAndMessageTextSpacing) {
            titleText(title: title)
            messageText(message: message)
        }
    }

    @ViewBuilder
    private func titleText(title: String?) -> some View {
        if let title {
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
        }
    }

    @ViewBuilder
    private func messageText(message: String?) -> some View {
        if let message {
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
        }
    }

    private var backgroundView: some View {
        Color.clear
            .surfaceStyle(
                appearance.backgroundSurfaceStyle,
                in: .rect(cornerRadius: appearance.cornerRadius)
            )
            .shadow(
                color: appearance.shadowColor,
                radius: appearance.shadowRadius,
                offset: appearance.shadowOffset
            )
    }

    @ViewBuilder
    private var borderView: some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            RoundedRectangle(cornerRadius: appearance.cornerRadius)
                .strokeBorder(appearance.borderColor, lineWidth: borderWidth)
        }
    }

    // MARK: Actions
    private func dismissFromTimeout() {
        guard appearance.dismissType.contains(.timeout) else { return }

        guard dismissFromTimeoutTask == nil else { return }
        dismissFromTimeoutTask = Task {
            do {
                try await Task.sleep(for: .seconds(appearance.timeoutDuration))
                try Task.checkCancellation()
            } catch {
                return
            }

            dismissFromTimeoutTask = nil

            isPresented = false
        }
    }

    private func dismissFromSwipe() {
        isPresented = false
    }

    // MARK: Gestures
    private func onChangeDrag(_ dragValue: DragGesture.Value) {
        guard
            appearance.dismissType.contains(.swipe),
            !isBeingDismissedFromSwipe,
            isDraggedInCorrectDirection(dragValue),
            didExceedSwipeDismissDistance(dragValue)
        else {
            return
        }

        isBeingDismissedFromSwipe = true

        dismissFromSwipe()
    }

    // Presentation Edge Dismiss
    private func isDraggedInCorrectDirection(_ dragValue: DragGesture.Value) -> Bool {
        switch appearance.presentationEdge {
        case .top: dragValue.translation.height <= 0
        case .bottom: dragValue.translation.height >= 0
        }
    }

    private func didExceedSwipeDismissDistance(_ dragValue: DragGesture.Value) -> Bool {
        abs(dragValue.translation.height) >=
        appearance.swipeDismissDistance(containerDimension: height)
    }

    // MARK: Presentation
    // Lifecycle Animations
    private func onPresent() {
        withAnimation(
            appearance.appearAnimation,
            { isPresentedInternally = true },
            completion: dismissFromTimeout
        )

        Task {
            sensoryFeedbackTrigger()
        }
    }

    private func onDismiss(
        _ completion: @escaping () -> Void
    ) {
        dismissFromTimeoutTask?.cancel()
        dismissFromTimeoutTask = nil

        withAnimation(
            {
                if isBeingDismissedFromSwipe {
                    appearance.swipeDismissAnimation
                } else {
                    appearance.disappearAnimation
                }
            }(),
            { isPresentedInternally = false },
            completion: completion
        )
    }

    // MARK: Helpers
    // Offsets
    private var initialOffset: CGFloat {
        switch appearance.presentationEdge {
        case .top: -height
        case .bottom: height
        }
    }

    private var presentedOffset: CGFloat {
        switch appearance.presentationEdge {
        case .top:
            modalPresenterContext.safeAreaInsets.top + appearance.marginPresentedEdge

        case .bottom:
            -(
                modalPresenterContext.safeAreaInsets.bottom +
                keyboardInset +
                appearance.marginPresentedEdge
            )
        }
    }

    private var keyboardInset: CGFloat {
        switch appearance.presentationEdge {
        case .top: 0
        case .bottom: appearance.avoidsKeyboard ? modalPresenterContext.keyboardInset : 0
        }
    }
}

#if DEBUG

#if !(os(macOS) || os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Image & Title & Message") {
    ContentView(
        image: Image(systemName: "swift"),
        title: "Lorem Ipsum Dolor Sit Amet",
        message: "Lorem ipsum dolor sit amet"
    )
}

#Preview("Title & Message") {
    ContentView(
        image: nil,
        title: "Lorem Ipsum Dolor Sit Amet",
        message: "Lorem ipsum dolor sit amet"
    )
}

#Preview("Image & Title") {
    ContentView(
        image: Image(systemName: "swift"),
        title: "Lorem Ipsum Dolor Sit Amet",
        message: nil
    )
}

#Preview("Image & Message") {
    ContentView(
        image: Image(systemName: "swift"),
        title: nil,
        message: "Lorem ipsum dolor sit amet"
    )
}

#Preview("No Content") {
    ContentView(
        image: nil,
        title: nil,
        message: nil
    )
}

#Preview("Bottom") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vNotification(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VNotificationAppearance {
                    $0.presentationEdge = .bottom
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                image: Image(systemName: "swift"),
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet"
            )
    }
    .modalPresenterRoot(
        appearance: ModalPresenterRootAppearance {
            $0.dimmingViewColor = .clear
            $0.dimmingViewTapAction = .passTapsThrough
        }
    )
}

#Preview("Width Types") {
    @Previewable @State var isPresented: Bool = true
    @Previewable @State var width: VNotificationAppearance.Width?

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vNotification(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VNotificationAppearance { appearance in
                    width.map { appearance.widthGroup = VNotificationAppearance.WidthGroup($0) }

                    appearance.timeoutDuration = 60
                },
                isPresented: $isPresented,
                image: Image(systemName: "swift"),
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet"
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
    .modalPresenterRoot(
        appearance: ModalPresenterRootAppearance {
            $0.dimmingViewColor = .clear
            $0.dimmingViewTapAction = .passTapsThrough
        }
    )
}

#Preview("Highlights") {
    @Previewable @State var isPresented: Bool = true
    @Previewable @State var appearance: VNotificationAppearance = .init()

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vNotification(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VNotificationAppearance(appearance) {
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                image: Image(systemName: "swift"),
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet"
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

                            appearance = VNotificationAppearance { $0.applyInfoStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applySuccessStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applyWarningStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applyErrorStyle() }
                        }
                    }
                }
            }
    }
    .modalPresenterRoot(
        appearance: ModalPresenterRootAppearance {
            $0.dimmingViewColor = .clear
            $0.dimmingViewTapAction = .passTapsThrough
        }
    )
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var isPresented: Bool = true
    @Previewable @State var appearance: VNotificationAppearance = .init {
        $0.applyGlassBackgroundStyle()
    }

    PreviewContainer(layer: .checkered) {
        ModalLauncherView(isPresented: $isPresented)
            .vNotification(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VNotificationAppearance(appearance) {
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                image: Image(systemName: "swift"),
                title: "Lorem Ipsum Dolor Sit Amet",
                message: "Lorem ipsum dolor sit amet"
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

                            appearance = VNotificationAppearance { $0.applyInfoGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applySuccessGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applyWarningGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applyErrorGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VNotificationAppearance { $0.applyGlassBackgroundStyle() }
                        }
                    }
                }
            }
    }
    .modalPresenterRoot(
        appearance: ModalPresenterRootAppearance {
            $0.dimmingViewColor = .clear
            $0.dimmingViewTapAction = .passTapsThrough
        }
    )
}

private struct ContentView: View {
    // MARK: Properties - Parameters
    private let image: Image?
    private let title: String?
    private let message: String?

    // MARK: Properties - State
    @State private var isPresented: Bool = true

    // MARK: Initializers
    init(
        image: Image?,
        title: String?,
        message: String?
    ) {
        self.image = image
        self.title = title
        self.message = message
    }

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vNotification(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VNotificationAppearance {
                        $0.timeoutDuration = 60
                    },
                    isPresented: $isPresented,
                    image: image,
                    title: title,
                    message: message
                )
        }
        .modalPresenterRoot(
            appearance: ModalPresenterRootAppearance {
                $0.dimmingViewColor = .clear
                $0.dimmingViewTapAction = .passTapsThrough
            }
        )
    }
}

#endif

#endif
