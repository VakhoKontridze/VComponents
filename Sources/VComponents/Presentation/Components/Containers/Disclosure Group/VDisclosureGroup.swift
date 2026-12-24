//
//  VDisclosureGroup.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 1/11/21.
//

public import SwiftUI
public import VCore

/// Expandable container component that hosts content.
///
///     @State private var state: VDisclosureGroupState = .expanded
///
///     var body: some View {
///         ZStack(alignment: .top) {
///             Color(uiColor: UIColor.secondarySystemBackground)
///                 .ignoresSafeArea()
///
///             VDisclosureGroup(
///                 appearance: VDisclosureGroupAppearance {
///                     $0.applySystemBackgroundStyle()
///                 },
///                 state: $state,
///                 headerTitle: "Lorem Ipsum"
///             ) {
///                 Color.blue
///                     .frame(height: 150)
///             }
///             .padding()
///         }
///     }
///
/// Component can be also initialized with `Bool`.
///
///     @State private var isExpanded: Bool = true
///
///     var body: some View {
///         VDisclosureGroup(
///             ...
///             state: Binding(isExpanded: $isExpanded),
///             ...
///         )
///     }
///
@available(tvOS, unavailable) // No `PlainDisclosureGroup`
@available(watchOS, unavailable) // No `PlainDisclosureGroup`
@available(visionOS, unavailable) // No `PlainDisclosureGroup`
public struct VDisclosureGroup<CustomHeaderLabel, Content>: View
    where
        CustomHeaderLabel: View,
        Content: View
{
    // MARK: Properties - Appearance
    private let appearance: VDisclosureGroupAppearance

    @Environment(\.displayScale) private var displayScale: CGFloat

    // MARK: Properties - State
    @Environment(\.isEnabled) private var isEnabled: Bool

    @Binding private var state: VDisclosureGroupState

    private var internalState: VDisclosureGroupInternalState {
        .init(
            isEnabled: isEnabled,
            isExpanded: state == .expanded
        )
    }

    // MARK: Properties - Header
    private let headerLabel: VDisclosureGroupHeaderLabel<CustomHeaderLabel>

    // MARK: Properties - Content
    private let content: () -> Content

    // MARK: Initializers
    /// Initializes `VDisclosureGroup` with header title and content.
    public init(
        appearance: VDisclosureGroupAppearance = .init(),
        state: Binding<VDisclosureGroupState>,
        headerTitle: String,
        @ViewBuilder content: @escaping () -> Content
    )
        where CustomHeaderLabel == Never
    {
        self.appearance = appearance
        self._state = state
        self.headerLabel = .title(title: headerTitle)
        self.content = content
    }

    /// Initializes `VDisclosureGroup` with custom header label and content.
    public init(
        appearance: VDisclosureGroupAppearance = .init(),
        state: Binding<VDisclosureGroupState>,
        @ViewBuilder headerLabel customHeaderLabel: @escaping (VDisclosureGroupInternalState) -> CustomHeaderLabel,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.appearance = appearance
        self._state = state
        self.headerLabel = .custom(builder: customHeaderLabel)
        self.content = content
    }

    // MARK: Body
    public var body: some View {
        VGroupBox(appearance: appearance.groupBoxAppearance(internalState: internalState)) {
            PlainDisclosureGroup(
                appearance: appearance.plainDisclosureGroupAppearance,
                isExpanded: Binding(
                    get: { internalState == .expanded },
                    set: { onTapHeader($0) }
                ),
                label: { headerView },
                content: {
                    VStack(spacing: 0) {
                        dividerView
                        contentView
                    }
                }
            )
        }
        .applyIf(appearance.appliesExpandCollapseAnimation) {
            $0
                .animation(appearance.expandCollapseAnimation, value: isEnabled)
                .animation(appearance.expandCollapseAnimation, value: state) // +withAnimation
        }
    }

    private var headerView: some View {
        HStack(spacing: 0) {
            Group {
                switch headerLabel {
                case .title(let title):
                    Text(title)
                        .textConfiguration(appearance.headerTextConfiguration, state: internalState)

                case .custom(let builder):
                    builder(internalState)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .allowsHitTesting(false)

            Spacer(minLength: 0)

            VRectangularButton(
                appearance: appearance.disclosureButtonAppearance,
                action: onTapDisclosureButton,
                image: appearance.disclosureButtonImage
            )
            .rotationEffect(Angle(radians: appearance.disclosureButtonAngles.value(for: internalState)))
        }
        .padding(appearance.headerMargins)
    }

    @ViewBuilder
    private var dividerView: some View {
        let dividerHeight: CGFloat = appearance.dividerHeight.toPoints(scale: displayScale)

        if dividerHeight > 0 {
            Rectangle()
                .frame(height: dividerHeight)
                .padding(appearance.dividerMargins)
                .foregroundStyle(appearance.dividerColor)
        }
    }

    private var contentView: some View {
        content()
            .frame(maxWidth: .infinity)
            .padding(appearance.contentMargins)
    }

    // MARK: Actions
    private func onTapDisclosureButton() {
        expandCollapse()
    }

    private func onTapHeader(_ isExpanded: Bool) {
        guard
            appearance.expandsAndCollapsesOnHeaderTap,
            exclusiveOr(isExpanded, internalState == .expanded)
        else {
            return
        }

        expandCollapse()
    }

    private func expandCollapse() {
        // Not affected by animation flag
        withAnimation(appearance.expandCollapseAnimation) {
            state.setNextState()
        }
    }
}

nonisolated private func exclusiveOr(_ lhs: Bool, _ rhs: Bool) -> Bool {
    lhs != rhs
}

#if DEBUG

#if !(os(tvOS) || os(watchOS) || os(visionOS)) // Redundant

#Preview("Default") {
    @Previewable @State var state: VDisclosureGroupState = .expanded

    PreviewContainer {
        VDisclosureGroup(state: $state, headerTitle: "Lorem Ipsum") {
            Color.blue
                .frame(height: 100)
        }
        .padding(.horizontal)
    }
}

#Preview("States") {
    StatesContentView()
}

#if !os(macOS) // Redundant

#Preview("States (System Background Color)") {
    StatesContentView(
        appearance: VDisclosureGroupAppearance { $0.applySystemBackgroundStyle() },
        layer: .secondary
    )
}

#endif

@available(anyAppleOS 26.0, *)
#Preview("Glass") {
    PreviewContainer(layer: .checkered) {
        PreviewRow("Collapsed") {
            VDisclosureGroup(
                appearance: VDisclosureGroupAppearance { $0.applyGlassBackgroundStyle() },
                state: .constant(.collapsed),
                headerTitle: "Lorem Ipsum"
            ) {
                Color.blue
                    .frame(height: 100)
            }
            .padding(.horizontal)
        }

        PreviewRow("Expanded") {
            VDisclosureGroup(
                appearance: VDisclosureGroupAppearance { $0.applyGlassBackgroundStyle() },
                state: .constant(.expanded),
                headerTitle: "Lorem Ipsum"
            ) {
                Color.blue
                    .frame(height: 100)
            }
            .padding(.horizontal)
        }
    }
}

private struct StatesContentView: View {
    // MARK: Properties - Appearance
    private let appearance: VDisclosureGroupAppearance

    // MARK: Properties - Parameters
    private let layer: PreviewContainerLayer

    // MARK: Initializers
    init(
        appearance: VDisclosureGroupAppearance = .init(),
        layer: PreviewContainerLayer = .primary
    ) {
        self.appearance = appearance
        self.layer = layer
    }

    // MARK: Body
    var body: some View {
        PreviewContainer(layer: layer) {
            PreviewRow("Collapsed") {
                VDisclosureGroup(
                    appearance: appearance,
                    state: .constant(.collapsed),
                    headerTitle: "Lorem Ipsum"
                ) {
                    Color.blue
                        .frame(height: 100)
                }
                .padding(.horizontal)
            }

            PreviewRow("Expanded") {
                VDisclosureGroup(
                    appearance: appearance,
                    state: .constant(.expanded),
                    headerTitle: "Lorem Ipsum"
                ) {
                    Color.blue
                        .frame(height: 100)
                }
                .padding(.horizontal)
            }

            PreviewRow("Pressed (Button)") {
                VDisclosureGroup(
                    appearance: VDisclosureGroupAppearance(appearance) {
                        $0.disclosureButtonAppearance.backgroundSurfaceStyle = .color(
                            VRectangularButtonAppearance.StateColors(
                                $0.disclosureButtonAppearance.backgroundSurfaceStyle.colors!.pressed // Unsafe (DEBUG)
                            )
                        )

                        $0.disclosureButtonAppearance.labelImageConfiguration.colors!.enabled = // Unsafe (DEBUG)
                            $0.disclosureButtonAppearance.labelImageConfiguration.colors!.pressed // Unsafe (DEBUG)
                    },
                    state: .constant(.collapsed),
                    headerTitle: "Lorem Ipsum"
                ) {
                    Color.blue
                        .frame(height: 100)
                }
                .padding(.horizontal)
            }

            PreviewRow("Disabled") {
                VDisclosureGroup(
                    appearance: VDisclosureGroupAppearance(appearance) {
                        $0.disclosureButtonAppearance.backgroundSurfaceStyle = .color(
                            VRectangularButtonAppearance.StateColors(
                                $0.disclosureButtonAppearance.backgroundSurfaceStyle.colors!.disabled // Unsafe (DEBUG)
                            )
                        )

                        $0.disclosureButtonAppearance.labelImageConfiguration.colors!.enabled = // Unsafe (DEBUG)
                            $0.disclosureButtonAppearance.labelImageConfiguration.colors!.disabled // Unsafe (DEBUG)
                    },
                    state: .constant(.expanded),
                    headerTitle: "Lorem Ipsum"
                ) {
                    Color.blue
                        .frame(height: 100)
                }
                .disabled(true)
                .padding(.horizontal)
            }
        }
    }
}

#endif

#endif
