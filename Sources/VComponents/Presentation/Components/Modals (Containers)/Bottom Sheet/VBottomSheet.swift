//
//  VBottomSheet.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/21/21.
//

import SwiftUI
import VCore

@available(tvOS, unavailable) // Doesn't follow HIG
@available(watchOS, unavailable) // Doesn't follow HIG
@available(visionOS, unavailable) // Doesn't follow HIG
struct VBottomSheet<Content>: View where Content: View {
    // MARK: Properties - Appearance
    private let appearance: VBottomSheetAppearance

    private var currentWidth: CGFloat {
        appearance
            .sizeGroup
            .current(orientation: modalPresenterContext.interfaceOrientation)
            .width
            .toAbsolute(dimension: modalPresenterContext.containerSize.width)
    }

    private var currentHeights: VBottomSheetAppearance.Heights {
        appearance
            .sizeGroup
            .current(orientation: modalPresenterContext.interfaceOrientation)
            .heights
            .withFixedValues(containerHeight: modalPresenterContext.containerSize.height)
    }

    // MARK: Properties - Presentation
    @Environment(ModalPresenterContext.self) private var modalPresenterContext: ModalPresenterContext

    @Binding private var isPresented: Bool
    @State private var isPresentedInternally: Bool = false

    // MARK: Properties - Content
    private let content: () -> Content

    // MARK: Properties - Layout
    @State private var dragIndicatorHeight: CGFloat = 0

    // MARK: Properties - Offset
    @State private var _offset: CGFloat? // If `nil`, will be set from body render

    private var offset: CGFloat {
        if let _offset {
            _offset
        } else {
            idealOffset(heights: currentHeights)
        }
    }

    // MARK: Properties - Drag
    private var hasUnifiedDragGesture: Bool { appearance.contentIsDraggable }

    @State private var offsetBeforeDrag: CGFloat?

    // MARK: Properties - Swipe
    @State private var isBeingDismissedFromSwipe: Bool = false

    // MARK: Initializers
    init(
        appearance: VBottomSheetAppearance,
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.appearance = appearance
        self._isPresented = isPresented
        self.content = content
    }

    // MARK: Body
    var body: some View {
        bottomSheetView
            .onChange(of: modalPresenterContext.interfaceOrientation, onChangeInterfaceOrientation)
            .onChange(of: appearance.sizeGroup) { onChangeSizeGroup($1) }

            .onReceive(modalPresenterContext.onPresentPublisher, perform: onPresent)
            .onReceive(modalPresenterContext.onDismissPublisher, perform: onDismiss)
            .onReceive(
                modalPresenterContext.onDimmingViewTapActionPublisher,
                perform: onTapDimmingView
            )
    }

    private var bottomSheetView: some View {
        let height: CGFloat = currentHeights
            .max
            .toAbsolute(dimension: modalPresenterContext.containerSize.height)

        let offset: CGFloat = {
            if isPresentedInternally {
                offset
            } else {
                currentHeights.hiddenOffset(
                    containerHeight: modalPresenterContext.containerSize.height
                )
            }
        }()

        let dragGesture: some Gesture = DragGesture(minimumDistance: 0)
            .onChanged(onChangeDrag)
            .onEnded(onEndDrag)

        return ZStack {
            VGroupBox(appearance: appearance.groupBoxAppearance)
                .frame(height: hasUnifiedDragGesture ? nil : height)
                .offset(y: hasUnifiedDragGesture ? 0 : offset)
                .gesture(dragGesture, isEnabled: !hasUnifiedDragGesture)
                .shadow(
                    color: appearance.shadowColor,
                    radius: appearance.shadowRadius,
                    offset: appearance.shadowOffset
                )

            ZStack {
                bottomSheetContentView
                    // Fixes issue of content-clipping, as it's not in `VGroupBox`.
                    //
                    // No need to reverse corners for RTL.
                    //
                    // `compositingGroup` helps fix glitches within subviews.
                    .compositingGroup()

                    .clipShape(.rect(cornerRadii: appearance.cornerRadii))
            }
            .frame(height: hasUnifiedDragGesture ? nil : height)
            .offset(y: hasUnifiedDragGesture ? 0 : offset)
        }
        .frame(width: currentWidth)
        .frame(height: hasUnifiedDragGesture ? height : nil)
        .offset(y: hasUnifiedDragGesture ? offset : 0)
        .gesture(dragGesture, isEnabled: hasUnifiedDragGesture)
    }

    private var bottomSheetContentView: some View {
        VStack(spacing: 0) {
            dragIndicatorView
            contentView
        }
    }

    private var dragIndicatorView: some View {
        ZStack {
            if appearance.dragIndicatorSize.height > 0 {
                RoundedRectangle(cornerRadius: appearance.dragIndicatorCornerRadius)
                    .frame(size: appearance.dragIndicatorSize)
                    .padding(appearance.dragIndicatorMargins)
                    .foregroundStyle(appearance.dragIndicatorColor)
            }
        }
        .onGeometryChange(of: { $0.size.height }) { dragIndicatorHeight = $0 } // If it's not rendered, `0` will be returned
    }

    private var contentView: some View {
        let autoresizesContent: Bool =
            appearance.autoresizesContent &&
            currentHeights.isResizable(containerHeight: modalPresenterContext.containerSize.height)

        return ZStack {
            ZStack {
                ZStack {
                    if !hasUnifiedDragGesture {
                        Color.clear
                            .contentShape(.rect)
                    }

                    content()
                        .padding(appearance.contentMargins)
                }
                .safeAreaPaddings(
                    edges: appearance.contentSafeAreaEdges,
                    insets: modalPresenterContext.safeAreaInsets
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity) // Height 1 - Gives max frame to content, if needed
            }
            .frame(
                height: { // Height 2 - Limits height to visible frame, if autoresizing is enabled
                    if autoresizesContent {
                        max( // Autoresized content shouldn't get smaller than the `min` height
                            modalPresenterContext.containerSize.height - offset - dragIndicatorHeight,
                            currentHeights
                                .min
                                .toAbsolute(dimension: modalPresenterContext.containerSize.height) -
                                dragIndicatorHeight
                        )

                    } else {
                        nil
                    }
                }()
            )
            .clipped() // Clips off-bound content that might clip into header
        }
        .frame(maxHeight: .infinity, alignment: .top) // Height 3 - positions content in top position, just in case autoresizing is used
    }

    // MARK: Actions
    private func onTapDimmingView() {
        guard appearance.dismissType.contains(.backTap) else { return }

        isPresented = false
    }

    private func dismissFromSwipe() {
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

        resetHeightFromEnvironmentOrAppearanceChange(heights: currentHeights)
    }

    private func onChangeSizeGroup(_ newValue: VBottomSheetAppearance.SizeGroup) {
        resetHeightFromEnvironmentOrAppearanceChange(
            heights: newValue
                .current(orientation: modalPresenterContext.interfaceOrientation)
                .heights
                .withFixedValues(containerHeight: modalPresenterContext.containerSize.height)
        )
    }

    // MARK: Gestures
    private func onChangeDrag(_ dragValue: DragGesture.Value) {
        let offsetBeforeDrag: CGFloat = {
            if let offsetBeforeDrag: CGFloat = self.offsetBeforeDrag { // swiftlint:disable:this redundant_self
                return offsetBeforeDrag

            } else {
                let newValue: CGFloat = offset
                self.offsetBeforeDrag = newValue // swiftlint:disable:this redundant_self
                return newValue
            }
        }()

        let newOffset: CGFloat = offsetBeforeDrag + dragValue.translation.height

        let containerHeight: CGFloat = modalPresenterContext.containerSize.height

        withAnimation(.linear(duration: 0.1)) { // Gets rid of stuttering
            _offset = {
                switch newOffset {
                case ...currentHeights.maxOffset(containerHeight: containerHeight):
                    return currentHeights.maxOffset(containerHeight: containerHeight)

                case currentHeights.minOffset(containerHeight: containerHeight)...:
                    if appearance.dismissType.contains(.swipe) {
                        return newOffset
                    } else {
                        return currentHeights.minOffset(containerHeight: containerHeight)
                    }

                default:
                    return newOffset
                }
            }()
        }
    }

    private func onEndDrag(_ dragValue: DragGesture.Value) {
        defer { offsetBeforeDrag = nil }

        let velocityExceedsNextAreaSnapThreshold: Bool =
            abs(dragValue.velocity.height) >=
            abs(appearance.velocityToSnapToNextHeight)

        if velocityExceedsNextAreaSnapThreshold {
            animateOffsetOrPullDismissFromDragEndAction(
                .dragEndedHighVelocityDragEndAction(
                    containerHeight: modalPresenterContext.containerSize.height,
                    heights: currentHeights,
                    offset: offset,
                    velocity: dragValue.velocity.height
                )
            )

        } else {
            guard let offsetBeforeDrag else { return }

            animateOffsetOrPullDismissFromDragEndAction(
                .dragEndedDragEndAction(
                    containerHeight: modalPresenterContext.containerSize.height,
                    heights: currentHeights,
                    canSwipeToDismiss: appearance.dismissType.contains(.swipe),
                    swipeDismissDistance: appearance.swipeDismissDistance(
                        containerHeight: modalPresenterContext.containerSize.height,
                        heights: currentHeights
                    ),
                    offset: offset,
                    offsetBeforeDrag: offsetBeforeDrag,
                    translation: dragValue.translation.height
                )
            )
        }
    }

    private func animateOffsetOrPullDismissFromDragEndAction(
        _ dragEndAction: VBottomSheetDragEndAction?
    ) {
        guard let dragEndAction else { return }

        switch dragEndAction {
        case .dismiss:
            isBeingDismissedFromSwipe = true
            dismissFromSwipe()

        case .snap(let newOffset):
            withAnimation(appearance.heightSnapAnimation) { _offset = newOffset }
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
    // Orientation
    private func resetHeightFromEnvironmentOrAppearanceChange(
        heights: VBottomSheetAppearance.Heights
    ) {
        _offset = idealOffset(heights: heights)
    }

    private func idealOffset(heights: VBottomSheetAppearance.Heights) -> CGFloat {
        heights.idealOffset(containerHeight: modalPresenterContext.containerSize.height)
    }
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vBottomSheet(
                link: ModalPresenterLink(linkID: "preview"),
                isPresented: $isPresented
            ) {
                Color.blue
            }
    }
    .modalPresenterRoot()
}

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer(layer: .checkered) {
        ModalLauncherView(isPresented: $isPresented)
            .vBottomSheet(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VBottomSheetAppearance { $0.applyGlassBackgroundStyle() },
                isPresented: $isPresented
            ) {
                Text("Lorem ipsum dolor sit amet")
            }
    }
    .modalPresenterRoot()
}

#if !os(macOS) // Doesn't follow HIG

#Preview("Min & Ideal & Max") {
    MinIdealMaxContentView()
}

// Macros aren't allowed in Preview macro
private struct MinIdealMaxContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.sizeGroup = VBottomSheetAppearance.SizeGroup(
                            portrait: VBottomSheetAppearance.Size(
                                width: .fraction(1),
                                heights: .fraction(min: 0.3, ideal: 0.6, max: 0.9)
                            ),
                            landscape: VBottomSheetAppearance.Size(
                                width: .fraction(0.7),
                                heights: .fraction(min: 0.3, ideal: 0.6, max: 0.9)
                            )
                        )
                    },
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Min & Ideal") {
    MinIdealContentView()
}

// Macros aren't allowed in Preview macro
private struct MinIdealContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.sizeGroup = VBottomSheetAppearance.SizeGroup(
                            portrait: VBottomSheetAppearance.Size(
                                width: .fraction(1),
                                heights: .fraction(min: 0.6, ideal: 0.9, max: 0.9)
                            ),
                            landscape: VBottomSheetAppearance.Size(
                                width: .fraction(0.7),
                                heights: .fraction(min: 0.6, ideal: 0.9, max: 0.9)
                            )
                        )
                    },
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Ideal & Max") {
    IdealMaxContentView()
}

// Macros aren't allowed in Preview macro
private struct IdealMaxContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.sizeGroup = VBottomSheetAppearance.SizeGroup(
                            portrait: VBottomSheetAppearance.Size(
                                width: .fraction(1),
                                heights: .fraction(min: 0.6, ideal: 0.6, max: 0.9)
                            ),
                            landscape: VBottomSheetAppearance.Size(
                                width: .fraction(0.7),
                                heights: .fraction(min: 0.6, ideal: 0.6, max: 0.9)
                            )
                        )
                    },
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Ideal (Small)") {
    IdealSmallContentView()
}

// Macros aren't allowed in Preview macro
private struct IdealSmallContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.sizeGroup = VBottomSheetAppearance.SizeGroup(
                            portrait: VBottomSheetAppearance.Size(
                                width: .fraction(1),
                                heights: .fraction(0.2)
                            ),
                            landscape: VBottomSheetAppearance.Size(
                                width: .fraction(0.7),
                                heights: .fraction(0.2)
                            )
                        )
                    },
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Ideal (Large)") {
    IdealLargeContentView()
}

// Macros aren't allowed in Preview macro
private struct IdealLargeContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.sizeGroup = VBottomSheetAppearance.SizeGroup(
                            portrait: VBottomSheetAppearance.Size(
                                width: .fraction(1),
                                heights: .fraction(0.9)
                            ),
                            landscape: VBottomSheetAppearance.Size(
                                width: .fraction(0.7),
                                heights: .fraction(0.9)
                            )
                        )
                    },
                    isPresented: $isPresented
                ) {
                    Color.blue
                }
        }
        .modalPresenterRoot()
    }
}

#endif

#Preview("Content Autoresizing") {
    ContentAutoresizingContentView()
}

// Macros aren't allowed in Preview macro
private struct ContentAutoresizingContentView: View {
    // MARK: Properties
    @State private var isPresented: Bool = true

    // MARK: Body
    var body: some View {
        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.sizeGroup = VBottomSheetAppearance.SizeGroup(
                            portrait: VBottomSheetAppearance.Size(
                                width: .fraction(1),
                                heights: .fraction(min: 0.3, ideal: 0.6, max: 0.9)
                            ),
                            landscape: VBottomSheetAppearance.Size(
                                width: .fraction(0.7),
                                heights: .fraction(min: 0.3, ideal: 0.6, max: 0.9)
                            )
                        )
                        $0.autoresizesContent = true
                    },
                    isPresented: $isPresented
                ) {
                    VStack(spacing: 0) {
                        Text("Top")
                        Spacer(minLength: 0)
                        Text("Bottom")
                    }
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Content Wrapping Height") {
    @Previewable @State var safeAreaInsets: EdgeInsets = .init()

    @Previewable @State var isPresented: Bool = true
    @Previewable @State var contentHeight: CGFloat?

    @Previewable @State var count: Int = 1

    ZStack {
        // `PreviewContainer` ignores safe areas, so insets must be read differently
        Color.clear
            .onGeometryChange(of: { $0.safeAreaInsets }) { safeAreaInsets = $0 }

        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.contentMargins = EdgeInsets(
                            leading: 15,
                            trailing: 15,
                            top: 5,
                            bottom: max(15, safeAreaInsets.bottom)
                        )

                        if let contentHeight {
                            let height: CGFloat = $0.contentWrappingHeight(
                                contentHeight: contentHeight,
                                safeAreaInsets: safeAreaInsets
                            )

                            $0.sizeGroup.portrait.heights = .absolute(height)
                            $0.sizeGroup.landscape.heights = .absolute(height)
                        }
                    },
                    isPresented: $isPresented
                ) {
                    VStack(spacing: 20) {
                        ForEach(0..<count, id: \.self) { _ in
                            Text(
                                "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Fusce posuere sem consequat felis imperdiet, eu ornare velit tincidunt. Praesent viverra sem lacus, sed gravida dui cursus sit amet."
                            )
                        }

                        VPlainButton(
                            action: { count = count == 1 ? 2 : 1 },
                            title: "Toggle"
                        )
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .onGeometryChange(of: { $0.size }) { size in
                        Task {
                            contentHeight = size.height
                        }
                    }
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Scrollable Content") {
    @Previewable @State var safeAreaInsets: EdgeInsets = .init()

    @Previewable @State var isPresented: Bool = true

    ZStack {
        // `PreviewContainer` ignores safe areas, so insets must be read differently
        Color.clear
            .onGeometryChange(of: { $0.safeAreaInsets }) { newValue in
                Task {
                    safeAreaInsets = newValue
                }
            }

        PreviewContainer {
            ModalLauncherView(isPresented: $isPresented)
                .vBottomSheet(
                    link: ModalPresenterLink(linkID: "preview"),
                    appearance: VBottomSheetAppearance {
                        $0.autoresizesContent = true
                    },
                    isPresented: $isPresented
                ) {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(0..<20) { number in
                                Text(String(number))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 15)
                                    .padding(.vertical, 9)
                            }
                        }
                    }
                    .safeAreaPadding(.bottom, safeAreaInsets.bottom)
                }
        }
        .modalPresenterRoot()
    }
}

#Preview("Insetted Content") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vBottomSheet(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VBottomSheetAppearance {
                    $0.contentMargins = EdgeInsets(15)
                },
                isPresented: $isPresented
            ) {
                Color.blue
            }
    }
    .modalPresenterRoot()
}

#Preview("No Drag Indicator") {
    @Previewable @State var isPresented: Bool = true

    PreviewContainer {
        ModalLauncherView(isPresented: $isPresented)
            .vBottomSheet(
                link: ModalPresenterLink(linkID: "preview"),
                appearance: VBottomSheetAppearance {
                    $0.hideDragIndicator()
                    $0.contentIsDraggable = true
                },
                isPresented: $isPresented
            ) {
                Color.blue
            }
    }
    .modalPresenterRoot()
}

#endif

#endif
