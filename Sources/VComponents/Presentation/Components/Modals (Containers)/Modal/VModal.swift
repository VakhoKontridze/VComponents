//
//  VModal.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/13/21.
//

import SwiftUI
import VCore

@available(watchOS, unavailable) // Doesn't follow HIG
struct VModal<Content>: View where Content: View {
    // MARK: Properties - Appearance
    private let appearance: VModalAppearance

    private var currentWidth: VModalAppearance.Dimension {
        appearance
            .sizeGroup
            .current(orientation: modalPresenterContext.interfaceOrientation)
            .width
    }

    private var currentHeight: VModalAppearance.Dimension {
        appearance
            .sizeGroup
            .current(orientation: modalPresenterContext.interfaceOrientation)
            .height
    }

    // MARK: Properties - Presentation
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    @Binding private var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Content
    private let content: () -> Content

    // MARK: Initializers
    init(
        appearance: VModalAppearance,
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.appearance = appearance
        self._isPresented = isPresented
        self.content = content
    }

    // MARK: Body
    var body: some View {
        modalView
            .onChange(of: modalPresenterContext.interfaceOrientation, onChangeInterfaceOrientation)

            .onReceive(modalPresenterContext.onPresentPublisher, perform: onPresent)
            .onReceive(modalPresenterContext.onDismissPublisher, perform: onDismiss)
            .onReceive(
                modalPresenterContext.onDimmingViewTapActionPublisher,
                perform: onTapDimmingView
            )
    }

    private var modalView: some View {
        VGroupBox(appearance: appearance.groupBoxAppearance) {
            contentView
                .apply {
                    switch currentWidth {
                    case .fixed(let dimension):
                        $0
                            .frame(
                                width: dimension.toAbsolute(
                                    dimension: modalPresenterContext.containerSize.width
                                )
                            )

                    case .wrapped:
                        $0

                    case .stretched:
                        $0
                            .frame(maxWidth: .infinity)
                    }
                }
                .apply {
                    switch currentHeight {
                    case .fixed(let dimension):
                        $0
                            .frame(
                                height: dimension.toAbsolute(
                                    dimension: modalPresenterContext.containerSize.height
                                )
                            )

                    case .wrapped:
                        $0

                    case .stretched:
                        $0
                            .frame(maxHeight: .infinity)
                    }
                }
        }
        .shadow(
            color: appearance.shadowColor,
            radius: appearance.shadowRadius,
            offset: appearance.shadowOffset
        )

        .padding(
            .horizontal,
            currentWidth.margin.toAbsolute(dimension: modalPresenterContext.containerSize.width)
        )
        .padding(
            .vertical,
            currentHeight.margin.toAbsolute(dimension: modalPresenterContext.containerSize.height)
        )

        .scaleEffect(isPresentedInternally ? 1 : appearance.scaleEffect)
    }

    private var contentView: some View {
        content()
            .padding(appearance.contentMargins)
    }

    // MARK: Actions
    private func onTapDimmingView() {
        guard appearance.dismissType.contains(.backTap) else { return }

        isPresented = false
    }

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
}

#if DEBUG

#if !os(watchOS) // Redundant

#Preview("Default") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vModal(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented
            ) {
                Color.blue
                    .onTapGesture { isPresented = false }
            }
    }
    .modalPresenterRoot()
}

#if !os(visionOS)

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer(layer: .checkered) {
        ModalLauncherView(isPresented: $isPresented)
            .vModal(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VModalAppearance { $0.applyGlassBackgroundStyle() },
                isPresented: $isPresented
            ) {
                Text("Lorem ipsum dolor sit amet")
                    .contentShape(.rect)
                    .onTapGesture { isPresented = false }
            }
    }
    .modalPresenterRoot()
}

#endif

#Preview("Size Types") {
    ContentView()
}

// Outside the preview, as a macro's members aren't visible inside one
private struct ContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true
    @State private var size: VModalAppearance.Size?

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vModal(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VModalAppearance { appearance in
                        size.map { appearance.sizeGroup = VModalAppearance.SizeGroup($0) }
                    },
                    isPresented: $isPresented
                ) {
                    Text("Lorem ipsum dolor sit amet")
                        .contentShape(.rect)
                        .onTapGesture { isPresented = false }
                }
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

                                size = VModalAppearance.Size(
                                    width: .fixed(dimension: .fraction(0.75)),
                                    height: .fixed(dimension: .fraction(0.75))
                                )

                                do {
                                    try await Task.sleep(for: .seconds(1))
                                    try Task.checkCancellation()
                                } catch {
                                    return
                                }

                                size = VModalAppearance.Size(
                                    width: .wrapped(margin: .absolute(15)),
                                    height: .wrapped(margin: .absolute(15))
                                )

                                do {
                                    try await Task.sleep(for: .seconds(1))
                                    try Task.checkCancellation()
                                } catch {
                                    return
                                }

                                size = VModalAppearance.Size(
                                    width: .stretched(margin: .absolute(15)),
                                    height: .stretched(margin: .absolute(15))
                                )
                            }
                        }
                    }
                }
        }
        .modalPresenterRoot()
    }
}

#endif

#endif
