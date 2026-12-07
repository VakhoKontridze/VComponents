//
//  VWrappedIndicatorStaticPagerTabViewSelectedTabIndicator.swift
//  VComponents
//
//  Created by Vakhtang Kontridze on 02.12.26.
//

import SwiftUI

@available(macOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
struct VWrappedIndicatorStaticPagerTabViewSelectedTabIndicator: View {
    // MARK: Properties - Appearance
    private let appearance: VWrappedIndicatorStaticPagerTabViewAppearance

    // MARK: Properties - Parameters
    private let geometry: VWrappedIndicatorStaticPagerTabViewSelectedTabIndicatorGeometry
    private let isAnimationEnabled: Bool

    // MARK: Initializers
    init(
        appearance: VWrappedIndicatorStaticPagerTabViewAppearance,
        geometry: VWrappedIndicatorStaticPagerTabViewSelectedTabIndicatorGeometry,
        isAnimationEnabled: Bool
    ) {
        self.appearance = appearance
        self.geometry = geometry
        self.isAnimationEnabled = isAnimationEnabled
    }

    // MARK: Body
    var body: some View {
        RoundedRectangle(cornerRadius: appearance.selectedTabIndicatorCornerRadius)
            .frame(width: geometry.width)
            .frame(height: appearance.selectedTabIndicatorHeight)

            .offset(x: geometry.offset)

            .foregroundStyle(appearance.selectedTabIndicatorColor)

            .animation(
                isAnimationEnabled ? appearance.selectedTabIndicatorAnimation : nil,
                value: geometry.width
            )
            .animation(
                isAnimationEnabled ? appearance.selectedTabIndicatorAnimation : nil,
                value: geometry.offset
            )
    }
}
