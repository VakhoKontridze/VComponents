//
//  VSideBar.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 12/24/20.
//

import OSLog
import SwiftUI
import VCore

@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
struct VSideBar<Content>: View where Content: View {
    // MARK: Properties - Appearance
    private let appearance: VSideBarAppearance

    private var currentWidth: CGFloat {
        appearance
            .sizeGroup
            .current(orientation: modalPresenterContext.interfaceOrientation)
            .width
            .toAbsolute(dimension: modalPresenterContext.containerSize.width)
    }

    private var currentHeight: CGFloat {
        appearance
            .sizeGroup
            .current(orientation: modalPresenterContext.interfaceOrientation)
            .height
            .toAbsolute(dimension: modalPresenterContext.containerSize.height)
    }

    // MARK: Properties - Presentation
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    @Binding private var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Content
    private let content: () -> Content

    // MARK: Properties - Swipe
    @Environment(\.layoutDirection) private var layoutDirection: LayoutDirection

    // Prevents `dismissFromDrag` being called multiples times during active drag,
    // which can break the animation
    @State private var isBeingDismissedFromSwipe: Bool = false

    // MARK: Initializers
    init(
        appearance: VSideBarAppearance,
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.appearance = appearance
        self._isPresented = isPresented
        self.content = content
    }

    // MARK: Body
    var body: some View {
        sideBarView
            .onChange(of: modalPresenterContext.interfaceOrientation, onChangeInterfaceOrientation)

            .onReceive(modalPresenterContext.onPresentPublisher, perform: onPresent)
            .onReceive(modalPresenterContext.onDismissPublisher, perform: onDismiss)
            .onReceive(
                modalPresenterContext.onDimmingViewTapActionPublisher,
                perform: onTapDimmingView
            )
    }

    private var sideBarView: some View {
        VGroupBox(appearance: appearance.groupBoxAppearance) {
            contentView
                .frame(width: currentWidth, height: currentHeight)
        }
        .shadow(
            color: appearance.shadowColor,
            radius: appearance.shadowRadius,
            offset: appearance.shadowOffset
        )

        .offset(isPresentedInternally ? .zero : initialOffset)

        .gesture(
            DragGesture(minimumDistance: 20) // Non-zero value prevents collision with scrolling
                .onChanged(onChangeDrag)
        )
    }

    private var contentView: some View {
        content()
            .padding(appearance.contentMargins)
            .safeAreaPaddings(
                edges: appearance.contentSafeAreaEdges,
                insets: modalPresenterContext.safeAreaInsets
            )
    }

    // MARK: Actions
    private func onTapDimmingView() {
        guard appearance.dismissType.contains(.backTap) else { return }

        isPresented = false
    }

    private func dismissFromDrag() {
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

        dismissFromDrag()
    }

    // Presentation Edge Dismiss
    private func isDraggedInCorrectDirection(_ dragValue: DragGesture.Value) -> Bool {
        switch appearance.presentationEdge {
        case .leading:
            switch layoutDirection {
            case .leftToRight:
                return dragValue.translation.width <= 0

            case .rightToLeft:
                return dragValue.translation.width >= 0

            @unknown default:
                Logger.default.fault(
                    "Unhandled 'LayoutDirection' '\(String(describing: layoutDirection))' in 'VSideBar'"
                )
                return false
            }

        case .trailing:
            switch layoutDirection {
            case .leftToRight:
                return dragValue.translation.width >= 0

            case .rightToLeft:
                return dragValue.translation.width <= 0

            @unknown default:
                Logger.default.fault(
                    "Unhandled 'LayoutDirection' '\(String(describing: layoutDirection))' in 'VSideBar'"
                )
                return false
            }

        case .top:
            return dragValue.translation.height <= 0

        case .bottom:
            return dragValue.translation.height >= 0
        }
    }

    private func didExceedSwipeDismissDistance(_ dragValue: DragGesture.Value) -> Bool {
        switch appearance.presentationEdge {
        case .leading:
            abs(dragValue.translation.width) >=
            appearance.swipeDismissDistance(containerDimension: currentWidth)

        case .trailing:
            abs(dragValue.translation.width) >=
            appearance.swipeDismissDistance(containerDimension: currentWidth)

        case .top:
            abs(dragValue.translation.height) >=
            appearance.swipeDismissDistance(containerDimension: currentHeight)

        case .bottom:
            abs(dragValue.translation.height) >=
            appearance.swipeDismissDistance(containerDimension: currentHeight)
        }
    }

    // MARK: Presentation
    // Lifecycle Animations
    private func onPresent() {
        withAnimation(appearance.appearAnimation) { isPresentedInternally = true }
    }

    private func onDismiss(
        _ completion: @escaping () -> Void
    ) {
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
    // Presentation Edge Offsets
    private var initialOffset: CGSize {
        let x: CGFloat = {
            switch appearance.presentationEdge {
            case .leading: -(currentWidth + modalPresenterContext.safeAreaInsets.leading)
            case .trailing: currentWidth + modalPresenterContext.safeAreaInsets.trailing
            case .top: 0
            case .bottom: 0
            }
        }()

        let y: CGFloat = {
            switch appearance.presentationEdge {
            case .leading: 0
            case .trailing: 0
            case .top: -(currentHeight + modalPresenterContext.safeAreaInsets.top)
            case .bottom: currentHeight + modalPresenterContext.safeAreaInsets.bottom
            }
        }()

        return CGSize(
            width: x,
            height: y
        )
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Leading") {
    ContentView()
}

#Preview("Trailing") {
    ContentView(appearance: VSideBarAppearance { $0.applyPresentationEdge(.trailing) })
}

#Preview("Top") {
    ContentView(appearance: VSideBarAppearance { $0.applyPresentationEdge(.top) })
}

#Preview("Bottom") {
    ContentView(appearance: VSideBarAppearance { $0.applyPresentationEdge(.bottom) })
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer(layer: .checkered) {
        ModalLauncherView(isPresented: $isPresented)
            .vSideBar(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VSideBarAppearance { $0.applyGlassBackgroundStyle() },
                isPresented: $isPresented
            ) {
                Text("Lorem ipsum dolor sit amet")
            }
    }
    .modalPresenterRoot()
}

#if !os(macOS) // No `UIEdgeInsets`

#Preview("Safe Area Leading") {
    SafeAreaContentView()
}

#Preview("Safe Area Trailing") {
    SafeAreaContentView(appearance: VSideBarAppearance { $0.applyPresentationEdge(.trailing) })
}

#Preview("Safe Area Top") {
    SafeAreaContentView(appearance: VSideBarAppearance { $0.applyPresentationEdge(.top) })
}

#Preview("Safe Area Bottom") {
    SafeAreaContentView(appearance: VSideBarAppearance { $0.applyPresentationEdge(.bottom) })
}

#endif

private struct ContentView: View {
    // MARK: Properties - Appearance
    private let appearance: VSideBarAppearance

    // MARK: Properties - State
    @State private var isPresented: Bool = true

    // MARK: Initializers
    init(
        appearance: VSideBarAppearance = .init()
    ) {
        self.appearance = appearance
    }

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vSideBar(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: appearance,
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot(
            appearance: ModalPresenterRootAppearance {
#if os(macOS)
                $0.dimmingViewColor = .clear
                $0.dimmingViewTapAction = .passTapsThrough
#endif
            }
        )
    }
}

#if !os(macOS) // No `UIEdgeInsets`

private struct SafeAreaContentView: View {
    // MARK: Properties - Appearance
    private let appearance: VSideBarAppearance

    // MARK: Properties - State
    @State private var isPresented: Bool = true
    @State private var interfaceOrientation: UIInterfaceOrientation = .unknown

    // MARK: Initializers
    init(
        appearance: VSideBarAppearance = .init()
    ) {
        self.appearance = appearance
    }

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .onInterfaceOrientationChange { interfaceOrientation = $0 }
                .vSideBar(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VSideBarAppearance(appearance) {
                        $0.contentSafeAreaEdges =
                            $0.defaultContentSafeAreaEdges(interfaceOrientation: interfaceOrientation)
                    },
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot(
            appearance: ModalPresenterRootAppearance {
#if os(macOS)
                $0.dimmingViewColor = .clear
                $0.dimmingViewTapAction = .passTapsThrough
#endif
            }
        )
    }
}

#endif

#endif

#endif
