//
//  VToast.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 2/7/21.
//

import SwiftUI
import VCore

@available(macOS, unavailable) // Doesn't follow HIG
@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
struct VToast: View {
    // MARK: Properties - Appearance
    private let appearance: VToastAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    private var currentWidth: VToastAppearance.Width {
        appearance.widthGroup.current(orientation: modalPresenterContext.interfaceOrientation)
    }

    // MARK: Properties - Presentation
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    @Binding private var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Text
    private let text: String

    // MARK: Properties - Layout
    @State private var height: CGFloat = 0

    // MARK: Properties - Swipe
    // Prevents `dismissFromSwipe` being called multiples times during active drag,
    // which can break the animation
    @State private var isBeingDismissedFromSwipe: Bool = false

    // MARK: Properties - Timeout Dismiss
    @State private var dismissFromTimeoutTask: Task<Void, Never>?

    // MARK: Properties - Sensory Feedback
    @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()

    // MARK: Initializers
    init(
        appearance: VToastAppearance,
        isPresented: Binding<Bool>,
        text: String
    ) {
        self.appearance = appearance
        self._isPresented = isPresented
        self.text = text
    }

    // MARK: Body
    var body: some View {
        toastView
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

    private var toastView: some View {
        ZStack {
            contentView
                .apply {
                    switch currentWidth.storage {
                    case .fixed(let width):
                        $0
                            .frame(
                                width: width.toAbsolute(
                                    dimension: modalPresenterContext.containerSize.width
                                ),
                                alignment: Alignment(
                                    horizontal: appearance.bodyHorizontalAlignment,
                                    vertical: .center
                                )
                            )

                    case .wrapped:
                        $0

                    case .wrappedMaxWidth:
                        $0

                    case .stretched:
                        $0
                            .frame(
                                maxWidth: .infinity,
                                alignment: Alignment(
                                    horizontal: appearance.bodyHorizontalAlignment,
                                    vertical: .center
                                )
                            )
                    }
                }

                .apply {
                    switch appearance.cornerRadiusType {
                    case .capsule:
                        shapedView(
                            content: $0,
                            shape: Capsule()
                        )

                    case .rounded(let cornerRadius):
                        shapedView(
                            content: $0,
                            shape: RoundedRectangle(cornerRadius: cornerRadius)
                        )
                    }
                }

                .apply {
                    switch currentWidth.storage {
                    case .fixed:
                        $0

                    case .wrapped:
                        $0

                    case .wrappedMaxWidth(let maxWidth, _):
                        $0
                            .frame(
                                maxWidth: maxWidth.toAbsolute(
                                    dimension: modalPresenterContext.containerSize.width
                                )
                            )

                    case .stretched:
                        $0
                    }
                }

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
        Text(text)
            .textConfiguration(appearance.textConfiguration)
            .padding(appearance.bodyMargins)
    }

    private func shapedView(content: some View, shape: some InsettableShape) -> some View {
        content
            .overlay { borderView(shape: shape) }
            .clipShape(shape)
            .background { backgroundView(shape: shape) } // Outside of clip, so that shadow isn't clipped
    }

    private func backgroundView(shape: some Shape) -> some View {
        Color.clear
            .surfaceStyle(appearance.backgroundSurfaceStyle, in: shape)
            .shadow(
                color: appearance.shadowColor,
                radius: appearance.shadowRadius,
                offset: appearance.shadowOffset
            )
    }

    @ViewBuilder
    private func borderView(shape: some InsettableShape) -> some View {
        let borderWidth: CGFloat = appearance.borderWidth.toPoints(scale: displayScale)

        if borderWidth > 0 {
            shape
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

#Preview("Singleline") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vToast(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VToastAppearance {
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                text: "Lorem ipsum dolor sit amet"
            )
    }
    .modalPresenterRoot(
        appearance: ModalPresenterRootAppearance {
            $0.dimmingViewColor = .clear
            $0.dimmingViewTapAction = .passTapsThrough
        }
    )
}

#Preview("Multiline") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vToast(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VToastAppearance {
                    $0.textConfiguration.lineType = .multiLine(alignment: .leading, lineLimit: 10)
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit"
            )
    }
    .modalPresenterRoot(
        appearance: ModalPresenterRootAppearance {
            $0.dimmingViewColor = .clear
            $0.dimmingViewTapAction = .passTapsThrough
        }
    )
}

#Preview("Top") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vToast(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VToastAppearance {
                    $0.presentationEdge = .top
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                text: "Lorem ipsum dolor sit amet"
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

    @Previewable @State var width: VToastAppearance.Width?
    @Previewable @State var alignment: HorizontalAlignment?

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vToast(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VToastAppearance { appearance in
                    width.map { appearance.widthGroup = VToastAppearance.WidthGroup($0) }

                    alignment.map { appearance.bodyHorizontalAlignment = $0 }

                    appearance.timeoutDuration = 60
                },
                isPresented: $isPresented,
                text: "Lorem ipsum dolor sit amet"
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
                            alignment = .leading

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .fixed(width: .fraction(0.75))
                            alignment = .center

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .fixed(width: .fraction(0.75))
                            alignment = .trailing

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .wrapped(margin: .absolute(15))
                            alignment = .center

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .wrapped(
                                maxWidth: .fraction(0.75),
                                margin: .absolute(15)
                            )

                            alignment = .center

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .stretched(margin: .absolute(15))
                            alignment = .leading

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .stretched(margin: .absolute(15))
                            alignment = .center

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            width = .stretched(margin: .absolute(15))
                            alignment = .trailing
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
    @Previewable @State var appearance: VToastAppearance = .init()

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vToast(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VToastAppearance(appearance) {
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                text: "Lorem ipsum dolor sit amet"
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

                            appearance = VToastAppearance { $0.applyInfoStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applySuccessStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applyWarningStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applyErrorStyle() }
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
    @Previewable @State var appearance: VToastAppearance = .init { $0.applyGlassBackgroundStyle() }

    PreviewContainer(layer: .checkered) {
        ModalLauncherView(isPresented: $isPresented)
            .vToast(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VToastAppearance(appearance) {
                    $0.timeoutDuration = 60
                },
                isPresented: $isPresented,
                text: "Lorem ipsum dolor sit amet"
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

                            appearance = VToastAppearance { $0.applyInfoGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applySuccessGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applyWarningGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applyErrorGlassStyle() }

                            do {
                                try await Task.sleep(for: .seconds(1))
                                try Task.checkCancellation()
                            } catch {
                                return
                            }

                            appearance = VToastAppearance { $0.applyGlassBackgroundStyle() }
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

#endif

#endif
